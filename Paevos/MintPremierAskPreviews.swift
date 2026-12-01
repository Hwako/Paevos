#if DEBUG
import SwiftUI

/// Isolated design data. Never used by the production Ask destination.
enum MintAskPreview {
    static func store(question: String? = nil, amount: Double? = nil) -> MintAskStore {
        let context = MintAskContext(
            leftThisMonth: 996, daysRemaining: 18, monthlyPlan: 1600, goalsAndBuffer: 210,
            nextPayday: Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 2)),
            source: "Design preview only • sample Checking ••2210 and cards",
            activity: .designFixture)
        let store = MintAskStore(context: context)
        if let question { store.ask(question, amount: amount) }
        return store
    }
}

#Preview("Ask landing") {
    MintPremierAskView(tab: .constant(1), store: MintAskPreview.store())
}

#Preview("Ask yes") {
    MintPremierAskView(tab: .constant(1), store: MintAskPreview.store(
        question: "Can I afford a $90 dinner on Saturday?", amount: 90))
}

#Preview("Ask not this month") {
    MintPremierAskView(tab: .constant(1), store: MintAskPreview.store(
        question: "Can I afford a $1,200 laptop?", amount: 1200))
}

#Preview("Ask insight") {
    MintPremierAskView(tab: .constant(1), store: MintAskPreview.store(question: "Why was Nov 8 so high?"))
}

#Preview("Goals and navigation") {
    MintPremierGoalsView(tab: .constant(3), store: MintGoalsStore(), monthlyPlan: 210)
}

#Preview("Goal contribution") {
    MintGoalContributionEditor(store: MintGoalsStore(), goal: MintGoal.sample[0])
}
#endif
