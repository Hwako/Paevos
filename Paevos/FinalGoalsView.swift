import SwiftUI
import Charts

struct FinalGoalsView: View {
    @Binding var tab: Int
    let store: MintGoalsStore
    let monthlyPlan: Int
    @State private var editing: MintGoal?
    @State private var newGoal = false
    @State private var contribution: MintGoal?

    var body: some View {
        NavigationStack {
            PaevosPage {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 22) {
                        FinalHeader()
                        Text("Goals").pFont(V10.title, .extraLight).padding(.horizontal, 6)
                        FinalGoalsSummary(store: store)
                        FinalSection(title: "Goals", trailing: "\(store.saving.count) active")
                        ForEach(store.saving) { goal in
                            FinalGoalCard(goal: goal, edit: { editing = goal }, contribution: { contribution = goal })
                        }
                        FinalSection(title: "Paying down", trailing: store.debts.reduce(0) { $0 + $1.remaining }.goalMoney + " owed")
                        ForEach(store.debts) { goal in
                            FinalGoalCard(goal: goal, edit: { editing = goal }, contribution: { contribution = goal })
                        }
                        Button { newGoal = true } label: { AddGoalCard() }
                        Color.clear.frame(height: 110)
                    }.padding(.horizontal, V10.inset)
                }
            }
            .modifier(FinalScrolledHeader(title: "Goals", brand: false))
            .toolbar(.hidden, for: .navigationBar)
            .fullScreenCover(item: $editing) { goal in
                MintGoalEditorScreen(store: store, goal: goal, monthlyPlan: monthlyPlan)
            }
            .fullScreenCover(isPresented: $newGoal) {
                MintGoalEditorScreen(store: store, goal: nil, monthlyPlan: monthlyPlan)
            }
            .sheet(item: $contribution) { goal in
                MintGoalContributionEditor(store: store, goal: goal)
            }
        }
        .overlay(alignment: .bottom) { PaevosTabBar(selection: $tab).padding(.bottom, MintNavToken.inset) }
        .buttonStyle(.plain)
    }
}

struct FinalGoalsSummary: View {
    let store: MintGoalsStore
    private var history: [FinalSpendPoint] {
        // The current sample pack supplies monthly contributions, not bank history.
        // Keep this projection explicitly separate from connected account history.
        let sample = [2060, 2270, 2480, 2690, 2900, 3110]
        return sample.enumerated().map { .init(id: $0.offset, spent: Double($0.element)) }
    }
    var body: some View {
        FinalCard {
            VStack(alignment: .leading, spacing: 16) {
                Text("Saved so far").pFont(V10.label, color: P.text2)
                HStack {
                    Text(store.savedTotal.goalMoney).pFont(V10.number, .extraLight, tracking: -0.045)
                    Spacer(minLength: 4)
                    FinalBadge(text: "+" + store.saving.reduce(0) { $0 + $1.monthly }.goalMoney + " planned monthly", tint: V10.lime)
                }
                Chart(history) { point in
                    AreaMark(x: .value("Month", point.id), y: .value("Saved", point.spent)).foregroundStyle(P.mintCoin.opacity(0.16))
                    LineMark(x: .value("Month", point.id), y: .value("Saved", point.spent)).foregroundStyle(V10.green)
                        .lineStyle(StrokeStyle(lineWidth: 2.5))
                }
                .chartYAxis(.hidden)
                .chartXAxis {
                    AxisMarks(values: [0, 1, 2, 3, 4, 5]) { value in
                        AxisValueLabel {
                            if let index = value.as(Int.self) { Text(["Jun", "Jul", "Aug", "Sep", "Oct", "Nov"][index]) }
                        }
                    }
                }.frame(height: 78)
                GeometryReader { geometry in
                    HStack(spacing: 3) {
                        ForEach(store.saving) { goal in
                            Capsule().fill(goal.id == "japan" ? V10.blue : P.mintCoin)
                                .frame(width: max(0, geometry.size.width - CGFloat(max(0, store.saving.count - 1)) * 3) * CGFloat(goal.saved) / CGFloat(max(1, store.savedTotal)))
                        }
                    }
                }.frame(height: 12)
                VStack(alignment: .leading, spacing: 5) {
                    ForEach(store.saving) { goal in
                        HStack(spacing: 6) {
                            Circle().fill(goal.id == "japan" ? V10.blue : P.mintCoin).frame(width: 8, height: 8)
                            Text(goal.name + " " + goal.saved.goalMoney).pFont(V10.caption, color: P.text2)
                        }
                    }
                }
                Text("Illustrative savings trend • not synced history").pFont(10, color: P.text2)
            }
        }
    }
}

struct FinalGoalCard: View {
    let goal: MintGoal
    let edit: () -> Void
    let contribution: () -> Void
    private var debt: Bool { goal.kind == .debt }
    private var tint: Color { debt ? .white : goal.id == "japan" ? V10.sky : V10.mint }
    private var ring: Color { debt ? V10.debt : goal.id == "japan" ? V10.blue : V10.green }

    var body: some View {
        FinalCard(tint: tint, padding: 20) {
            HStack(spacing: 18) {
                ZStack {
                    Circle().stroke(debt ? V10.debt.opacity(0.18) : .white.opacity(0.8), lineWidth: 7)
                    Circle().trim(from: 0, to: CGFloat(goal.percent) / 100)
                        .stroke(ring, style: StrokeStyle(lineWidth: 7, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text("\(goal.percent)%").pFont(V10.label, .medium)
                }.frame(width: 52, height: 52)
                VStack(alignment: .leading, spacing: 5) {
                    Text(goal.name).pFont(V10.body, .medium)
                    Text(debt ? goal.remaining.goalMoney + " owed" : goal.saved.goalMoney + " of " + goal.target.goalMoney)
                        .pFont(V10.label)
                    Text(debt ? goal.saved.goalMoney + " of " + goal.target.goalMoney + " paid down" :
                            goal.remaining == 0 ? "Goal reached" : goal.monthly > 0 ? "On track, done " + goal.completion : "Set a monthly amount")
                        .pFont(V10.caption, color: P.text2)
                    Button(action: contribution) {
                        Text(goal.monthly.goalMoney + (debt ? " monthly payment" : " a month") +
                             (goal.nextDateLabel.map { ", next " + $0 } ?? ""))
                            .pFont(V10.caption, color: P.text2).multilineTextAlignment(.leading)
                    }.accessibilityLabel("Edit monthly amount for " + goal.name)
                }
                Spacer(minLength: 0)
                Button("Edit", action: edit).pFont(V10.caption, .medium)
                    .padding(.horizontal, 12).padding(.vertical, 8)
                    .background(debt ? P.forest.opacity(0.06) : .white.opacity(0.85), in: Capsule())
            }
        }
    }
}
