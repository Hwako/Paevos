#if DEBUG
import SwiftUI

#Preview("V10 Home") {
    FinalHomeView(tab: .constant(0), activitySegment: .constant(0), data: .designFixture, ask: MintAskPreview.store())
}
#Preview("V10 Insights") {
    NavigationStack {
        PaevosPage {
            ScrollView { FinalInsightsContent(data: .designFixture, budgets: BudgetsModel()) }
        }
    }
}
#Preview("V10 Goals") {
    FinalGoalsView(tab: .constant(3), store: MintGoalsStore(), monthlyPlan: 210)
}
#Preview("V10 Ask") {
    MintPremierAskView(tab: .constant(1), store: MintAskPreview.store())
}
#Preview("V10 Settings") {
    FinalSettingsView()
}
#endif
