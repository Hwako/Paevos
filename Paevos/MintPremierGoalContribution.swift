import SwiftUI

struct MintGoalContributionEditor: View {
    let store: MintGoalsStore
    let goal: MintGoal
    @Environment(\.dismiss) private var dismiss
    @State private var monthly: Int

    init(store: MintGoalsStore, goal: MintGoal) {
        self.store = store
        self.goal = goal
        _monthly = State(initialValue: goal.monthly)
    }

    private var updated: MintGoal {
        var goal = goal
        goal.monthly = monthly
        goal.referenceCompletion = nil
        return goal
    }

    var body: some View {
        NavigationStack {
            PaevosPage {
                VStack(alignment: .leading, spacing: 22) {
                    Text(goal.kind == .debt ? "Monthly payment" : "Monthly contribution")
                        .pFont(MintGoalsType.question, .light)
                    Text(goal.name).pFont(MintGoalsType.body, color: P.text2)
                    MintGoalAmountField(label: "Amount", amount: $monthly)
                    Text(monthly > 0 ? "Projected finish: " + updated.completion : "Enter a monthly amount to see your projected finish.")
                        .pFont(MintGoalsType.body, color: P.text2)
                    Text(goal.kind == .debt
                         ? "This updates your payment plan only. Pay your card through your bank. The estimate excludes interest and fees."
                         : "This updates your goal plan only. Paevos does not transfer money.")
                        .pFont(MintGoalsType.body, color: P.text2)
                    Button {
                        guard monthly >= 0 else { return }
                        store.save(updated)
                        dismiss()
                    } label: { PrimaryButton(title: "Save amount") }
                    .disabled(monthly < 0).opacity(monthly < 0 ? 0.4 : 1)
                    Spacer()
                }.padding(24)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        guard monthly >= 0 else { return }
                        store.save(updated)
                        dismiss()
                    }.disabled(monthly < 0)
                }
            }
        }.presentationDetents([.medium, .large])
    }
}

struct MintDebtPlanRow: View {
    let goal: MintGoal
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text(goal.name).pFont(MintGoalsType.field, .medium)
                Text(goal.monthly > 0 ? goal.monthly.goalMoney + " a month" : "Set a monthly payment")
                    .pFont(MintGoalsType.caption, color: P.text2)
            }
            Spacer()
            Image(systemName: "chevron.right").foregroundStyle(P.text2)
        }
        .padding(.vertical, 16)
        .overlay(alignment: .bottom) { Rectangle().fill(P.hairline).frame(height: 0.5) }
        .accessibilityElement(children: .combine)
    }
}

struct MintDebtAddButton: View {
    var body: some View {
        Label("Add a credit card debt", systemImage: "plus")
            .pFont(MintGoalsType.link, .medium, color: P.forest)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
    }
}
