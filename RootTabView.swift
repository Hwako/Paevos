import SwiftUI

struct RootTabView: View {
    @State private var selectedTab = {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains(where: { $0.hasPrefix("--ask") }) { return 1 }
        if ProcessInfo.processInfo.arguments.contains(where: { $0.hasPrefix("--goals") }) { return 3 }
        if ProcessInfo.processInfo.arguments.contains("--home-v5") { return 0 }
        if ProcessInfo.processInfo.arguments.contains(where: { $0.hasSuffix("-v5") }) { return 2 }
        #endif
        return 0
    }()
    @State private var activityBudgets = BudgetsModel(storage: {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains(where: { $0.hasSuffix("-v5") }) { return nil }
        #endif
        return UserDefaults.standard
    }())

    @State private var goals = MintGoalsStore(defaults: {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains(where: { $0.hasPrefix("--goals") }) { return nil }
        #endif
        return .standard
    }())

    @State private var activitySegment = 0
    @State private var ask = MintAskStore(defaults: .standard)

    var body: some View {
        Group {
            switch selectedTab {
            case 0:
                FinalHomeView(tab: $selectedTab, activitySegment: $activitySegment, data: .designFixture, ask: ask)
            case 1:
                MintPremierAskView(tab: $selectedTab, store: ask)
            case 2:
                MintPremierActivityView(tab: $selectedTab, budgets: activityBudgets, data: .designFixture, segment: $activitySegment)
            case 3:
                FinalGoalsView(tab: $selectedTab, store: goals, monthlyPlan: activityBudgets.rows.first { $0.category == .goals }?.budget ?? 0)
            default:
                FinalHomeView(tab: $selectedTab, activitySegment: $activitySegment, data: .designFixture, ask: ask)
            }
        }
        .modifier(FinalAppLock())
    }
}

#Preview {
    RootTabView()
}
