import SwiftUI

struct MintPremierGoalsView: View {
    @Binding var tab: Int
    let store: MintGoalsStore
    let monthlyPlan: Int
    @State private var path: [String] = []
    @State private var showsNewGoal = false
    @State private var showsSettings = false
    @State private var newKind: MintGoal.Kind = .saving

    var body: some View {
        NavigationStack(path: $path) {
            PaevosPage {
                ScrollViewReader { proxy in
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 0) {
                            MintGoalsLogoHeader { showsSettings = true }
                            TabHeader(title: "Goals")
                            MintGoalsSummary(saved: store.savedTotal, monthly: monthlyPlan)
                            SectionHeader(title: "Saving", top: 22)
                            ForEach(store.saving) { goal in
                                NavigationLink(value: goal.id) {
                                    GoalCard(name: goal.name, amount: goal.saved.goalMoney, target: goal.target.goalMoney,
                                             percent: goal.percent, status: goal.remaining == 0 ? "Goal reached" : goal.monthly == 0 ? "Set a monthly amount" : "On track for " + goal.completion,
                                             monthly: goal.monthly.goalMoney, account: goal.account)
                                }
                                .padding(.top, 12)
                                .accessibilityIdentifier("goal-" + goal.id)
                            }
                            SectionHeader(title: "Credit card debt", top: 24)
                            MintGoalsDebtSection(goals: store.debts).padding(.top, 12)
                            ForEach(store.debts) { debt in
                                NavigationLink(value: debt.id) {
                                    MintDebtPlanRow(goal: debt)
                                }.padding(.horizontal, 24)
                            }
                            Button {
                                newKind = .debt
                                showsNewGoal = true
                            } label: {
                                MintDebtAddButton()
                            }.padding(.horizontal, 24).padding(.top, 12)
                            Button { newKind = .saving; showsNewGoal = true } label: { AddGoalCard() }
                                .padding(.top, 14).accessibilityIdentifier("new-goal")
                            Color.clear.frame(height: 140).id("bottom")
                        }
                    }
                    .task {
                        #if DEBUG
                        if ProcessInfo.processInfo.arguments.contains("--goals-bottom-v5") {
                            proxy.scrollTo("bottom", anchor: .bottom)
                        }
                        #endif
                    }
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: String.self) { id in
                MintGoalDetailScreen(store: store, goalID: id, monthlyPlan: monthlyPlan)
            }
            .fullScreenCover(isPresented: $showsNewGoal) {
                MintGoalEditorScreen(store: store, goal: nil, monthlyPlan: monthlyPlan, initialKind: newKind)
            }
            .sheet(isPresented: $showsSettings) { SettingsView() }
            .task {
                #if DEBUG
                let args = ProcessInfo.processInfo.arguments
                if args.contains("--goals-detail-v5") || args.contains("--goals-edit-v5") { path = ["emergency"] }
                if args.contains("--goals-new-v5") { showsNewGoal = true }
                #endif
            }
        }
        // Outside the stack so pushing a goal never removes the navigation islands.
        .overlay(alignment: .bottom) {
            PaevosTabBar(selection: $tab).padding(.bottom, MintNavToken.inset)
        }
        .buttonStyle(.plain)
    }
}

struct MintGoalDetailScreen: View {
    let store: MintGoalsStore
    let goalID: String
    let monthlyPlan: Int
    @Environment(\.dismiss) private var dismiss
    @State private var editing = false
    @State private var editingContribution = false

    var body: some View {
        PaevosPage {
            if let goal = store.goals.first(where: { $0.id == goalID }) {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        MintGoalBackHeader { dismiss() }
                        TabHeader(title: goal.name, sub: goal.account)
                        BigNumber(value: (goal.kind == .debt ? goal.remaining : goal.saved).goalMoney, unit: goal.kind == .debt ? "left to pay" : "of " + goal.target.goalMoney)
                            .padding(.horizontal, 24).padding(.top, 18)
                        MintGoalBodyCopy(text: goal.monthly > 0
                            ? "At \(goal.monthly.goalMoney) a month you reach it around \(goal.completion)."
                            : "Set a monthly amount to see when you could reach this goal.")
                        if goal.kind == .saving {
                            MintGoalProjectionChart(goal: goal).padding(.horizontal, 24).padding(.top, 22)
                        } else {
                            MintGoalBodyCopy(text: "\(goal.saved.goalMoney) paid down of \(goal.target.goalMoney). Payoff estimates exclude future interest and fees.")
                                .padding(.top, 16)
                        }
                        SectionHeader(title: "Details")
                        VStack(spacing: 0) {
                            Button { editingContribution = true } label: {
                                KV(label: goal.kind == .debt ? "Monthly payment" : "Set aside each month",
                                   value: goal.monthly.goalMoney + "  ›", first: true)
                            }.accessibilityIdentifier("edit-goal-contribution")
                            KV(label: "Account", value: goal.account)
                            KV(label: goal.kind == .debt ? "Starting balance" : "Target", value: goal.target.goalMoney)
                            KV(label: goal.kind == .debt ? "Estimated payoff" : "Reached", value: goal.completion)
                        }.padding(.horizontal, 24)
                        MintGoalBodyCopy(text: "Paevos tracks this goal. It does not move money. Make the transfer in your bank.")
                            .padding(.top, 16)
                        Button { editing = true } label: { PrimaryButton(title: "Edit goal") }
                            .padding(.horizontal, 24).padding(.top, 22)
                        Color.clear.frame(height: 140)
                    }
                }
                .sheet(isPresented: $editingContribution) {
                    MintGoalContributionEditor(store: store, goal: goal)
                }
                .fullScreenCover(isPresented: $editing) {
                    MintGoalEditorScreen(store: store, goal: goal, monthlyPlan: monthlyPlan)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .task {
            #if DEBUG
            if ProcessInfo.processInfo.arguments.contains("--goals-edit-v5") { editing = true }
            #endif
        }
        .onChange(of: store.goals.contains { $0.id == goalID }) { _, exists in
            if !exists { dismiss() }
        }
    }
}

struct MintGoalEditorScreen: View {
    let store: MintGoalsStore
    let original: MintGoal?
    let monthlyPlan: Int
    @Environment(\.dismiss) private var dismiss
    @State private var draft: MintGoal
    @State private var confirmDelete = false

    init(store: MintGoalsStore, goal: MintGoal?, monthlyPlan: Int, initialKind: MintGoal.Kind = .saving) {
        self.store = store
        original = goal
        self.monthlyPlan = monthlyPlan
        _draft = State(initialValue: goal ?? MintGoal(name: "", saved: 0, target: initialKind == .debt ? 1000 : 1800, monthly: 90, account: initialKind == .debt ? "Card ••4821" : "Savings ••8841", kind: initialKind))
    }

    private var valid: Bool {
        !draft.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && draft.target > 0 && draft.monthly >= 0
    }

    var body: some View {
        PaevosPage {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    MintGoalBackHeader { dismiss() }
                    TabHeader(title: original == nil ? "New goal" : "Edit goal", sub: original?.name ?? "Takes a minute")
                    if original == nil {
                        MintGoalQuestion()
                        VStack(spacing: 0) {
                            Button { draft.kind = .saving; draft.account = "Savings ••8841" } label: {
                                RadioRow(title: "Save for something", sub: "A trip, a fund, a purchase", selected: draft.kind == .saving, first: true)
                            }
                            Button { draft.kind = .debt; draft.account = "Card ••4821" } label: {
                                RadioRow(title: "Pay down what I owe", sub: "Cards and loans", selected: draft.kind == .debt)
                            }
                        }.padding(.horizontal, 24).padding(.top, 6)
                    }
                    VStack(spacing: 0) {
                        MintGoalTextField(label: "Name", placeholder: "Trip to Japan", value: $draft.name, first: true)
                        MintGoalAmountField(label: draft.kind == .debt ? "Starting balance" : "Target", amount: $draft.target)
                        MintGoalAmountField(label: draft.kind == .debt ? "Monthly payment" : "Set aside each month", amount: $draft.monthly)
                        if original != nil {
                            MintGoalAccountField(account: $draft.account, kind: draft.kind)
                        }
                    }.padding(.horizontal, 24).padding(.top, 20)
                    MintGoalBodyCopy(text: projectionNote, small: true).padding(.top, 12)
                    VStack(spacing: 12) {
                        Button {
                            var updated = draft
                            updated.name = updated.name.trimmingCharacters(in: .whitespacesAndNewlines)
                            if updated.target != original?.target || updated.monthly != original?.monthly {
                                updated.referenceCompletion = nil
                            }
                            store.save(updated)
                            dismiss()
                        } label: { PrimaryButton(title: original == nil ? "Add goal" : "Save") }
                        .disabled(!valid).opacity(valid ? 1 : 0.4)
                        if original != nil {
                            Button { dismiss() } label: { SecondaryButton(title: "Cancel") }
                            Button("Delete goal", role: .destructive) { confirmDelete = true }
                                .pFont(MintGoalsType.link, .medium, color: P.destructive).padding(.top, 2)
                        }
                    }.padding(.horizontal, 24).padding(.top, 26)
                }.padding(.bottom, 30)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .buttonStyle(.plain)
        .confirmationDialog("Delete this goal?", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Delete goal", role: .destructive) {
                store.remove(id: draft.id)
                dismiss()
            }
        } message: { Text("This removes the goal from Paevos. It does not move money or change your bank account.") }
    }

    private var projectionNote: String {
        var projected = draft
        if draft.monthly != original?.monthly || draft.target != original?.target { projected.referenceCompletion = nil }
        guard draft.monthly > 0 else { return "Choose a monthly amount to see your projected finish date." }
        return "At \(draft.monthly.goalMoney) a month you reach \(draft.target.goalMoney) around \(projected.completion)."
    }
}
