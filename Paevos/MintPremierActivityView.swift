import SwiftUI

struct MintPremierActivityView: View {
    @Binding var tab: Int
    let budgets: BudgetsModel
    let data: MintActivityData
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Binding var segment: Int
    @State private var saveCount = 0
    @State private var isDaily = true
    @State private var showTransactions = false
    @State private var editing: BudgetEditTarget?
    @State private var selectedCategory: BudgetCategory?

    var body: some View {
        NavigationStack {
            PaevosPage {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        FinalHeader().padding(.horizontal, 18)
                        HStack {
                            Text("Activity").pFont(V10.title, .extraLight)
                            Spacer()
                            Button { showTransactions = true } label: {
                                FinalBadge(text: "All transactions", tint: .white)
                            }
                        }.padding(.horizontal, 24).padding(.top, 14)
                        SegmentedSwitch(options: ["Insights", "Budgets"], selection: $segment)
                        if segment == 0 {
                            FinalInsightsContent(data: data, budgets: budgets)
                        } else {
                            BudgetsHero(model: budgets) { editing = .plan }
                            if budgets.isOver {
                                MintBudgetFixCard(model: budgets)
                                    .transition(.opacity.combined(with: .move(edge: .top)))
                            }
                            SectionLabel(title: "Where it goes", trailing: budgets.isDirty ? nil : "Drag or tap + and −", top: 22)
                            ForEach(budgets.rows) { row in
                                BudgetCard(model: budgets, allocation: row, original: budgets.original(for: row.category)) {
                                    editing = .category(row.category)
                                }
                            }
                            // The handoff deliberately leaves the add-category form undesigned.
                            AddCategoryButton().disabled(true).accessibilityHint("Not available yet")
                            MintActivityFootnote(text: "The dark part of each bar is what you have spent so far. Moving money here never moves real money.")
                        }
                        Color.clear.frame(height: 140)
                    }
                }
            }
            .modifier(FinalScrolledHeader(title: segment == 0 ? "Insights" : "Budgets"))
            .toolbar(.hidden, for: .navigationBar)
            .overlay(alignment: .bottom) {
                if segment == 1 && budgets.isDirty {
                    BudgetActionBar(canSave: !budgets.isOver, onUndo: budgets.undo) {
                        guard !budgets.isOver else { return }
                        budgets.save()
                        saveCount += 1
                    }
                } else {
                    PaevosTabBar(selection: $tab).padding(.bottom, MintNavToken.inset)
                }
            }
            .animation(reduceMotion ? .easeOut(duration: 0.2) : .easeOut(duration: 0.3), value: budgets.isOver)
            .animation(.easeOut(duration: 0.25), value: budgets.isDirty)
            .sensoryFeedback(.success, trigger: saveCount)
            .navigationDestination(isPresented: $showTransactions) {
                MintTransactionsView(data: data, tab: $tab)
            }
            .navigationDestination(item: $selectedCategory) { category in
                MintCategoryDetail(category: category, data: data, budget: budgets.rows.first { $0.category == category }?.budget ?? 0)
            }
            .fullScreenCover(item: $editing) { target in
                MintBudgetEditor(model: budgets, target: target)
            }
            .task {
                #if DEBUG
                let args = ProcessInfo.processInfo.arguments
                if args.contains("--budgets-v5") || args.contains("--over-plan-v5") { segment = 1 }
                if args.contains("--over-plan-v5") { budgets.set(.dining, to: 340) }
                if args.contains("--six-months-v5") { isDaily = false }
                if args.contains("--transactions-v5") || args.contains("--filters-v5") { showTransactions = true }
                #endif
            }
        }
        .buttonStyle(.plain)
        .transaction { if reduceMotion { $0.animation = nil } }
    }
}

struct MintInsightsContent: View {
    let data: MintActivityData
    let plan: Int
    let allocations: [Allocation]
    @Binding var isDaily: Bool
    @Binding var showTransactions: Bool
    @Binding var selectedCategory: BudgetCategory?

    private var stats: [(String, String)] {
        let money = MintActivityData.money
        if isDaily {
            return [(money(data.dailyAverage), "a day so far"),
                    (money(Double(plan) / Double(data.daysInMonth)), "even pace"),
                    (money(data.projection), "on pace to finish")]
        }
        return [(data.history.isEmpty ? "N/A" : money(data.history.reduce(0, +) / Double(data.history.count)), "monthly average"),
                (data.history.last.map(money) ?? "N/A", "last month"),
                (money(data.projection), "on pace for " + String(data.month.prefix(3)))]
    }

    var body: some View {
        let difference = Double(plan) * Double(data.day) / Double(data.daysInMonth) - data.spent
        ActivityHero(isDaily: $isDaily, spent: MintActivityData.money(data.spent),
                     underPlan: "\(MintActivityData.money(abs(difference))) \(difference >= 0 ? "under" : "over") plan",
                     stats: stats, month: data.month) {
            MintActivityChart(data: data, plan: plan, isDaily: isDaily)
                .id(isDaily).transition(.opacity)
        }
        MintFindings(data: data, allocations: allocations)
        MintWhereItWent(data: data, selection: $selectedCategory)
        HStack {
            SectionLabel(title: "Recent", top: 26)
            Button("See all") { showTransactions = true }
                .pFont(MintActivityType.action, .medium, color: P.forest).padding(.trailing, 26).padding(.top, 26)
        }
        MintPremierGlassCard(padding: .init(top: 8, leading: 20, bottom: 0, trailing: 20)) {
            VStack(spacing: 0) {
                ForEach(Array(data.purchases.prefix(3))) { purchase in
                    NavigationLink {
                        MintPurchaseDetail(purchase: purchase, month: data.month)
                    } label: {
                        MintPurchaseRow(purchase: purchase, first: purchase.id == data.purchases.first?.id)
                    }
                }
                Button { showTransactions = true } label: {
                    SeeAllFooter(title: "See all transactions")
                }
            }
        }.padding(.top, 10)
    }
}

struct MintFindings: View {
    private func groceryNote(spent: Double, usual: Double) -> String {
        guard let budget = allocations.first(where: { $0.category == .groceries })?.budget else {
            return "\(MintActivityData.money(spent - usual)) more than usual by this point in the month."
        }
        let left = Double(budget) - spent
        guard left >= 0 else { return "\(MintActivityData.money(-left)) over your grocery budget." }
        let daily = left / Double(max(1, data.daysInMonth - data.day))
        return "You still have \(MintActivityData.money(left)) left, about \(MintActivityData.money(daily)) a day until \(String(data.month.prefix(3))) \(data.daysInMonth)."
    }

    let data: MintActivityData
    let allocations: [Allocation]
    var body: some View {
        if let weekday = data.weekdayAverage, let weekend = data.weekendAverage, weekend > weekday {
            SectionLabel(title: "Paevos noticed")
            InsightCard(title: weekend >= weekday * 2 ? "Weekends cost you twice as much" : "You spend more on weekends",
                        text: data.isDesignFixture ? "Nov 8 alone was $164. Your weekday spending is steady." : "Your weekend daily average is higher than your weekday average.") {
                VStack(spacing: 0) {
                    InsightBarRow(label: "Weekdays", value: MintActivityData.money(weekday) + " a day", fraction: weekday / weekend, color: P.forest)
                    InsightBarRow(label: "Weekends", value: MintActivityData.money(weekend) + " a day", fraction: 1, color: P.gold)
                }
            }
        }
        if let usual = data.usual[.groceries], let spent = data.categorySpend[.groceries], spent > usual {
            InsightCard(title: "Groceries is running ahead of usual",
                        text: groceryNote(spent: spent, usual: usual)) {
                VStack(spacing: 0) {
                    InsightBarRow(label: "This month", value: MintActivityData.money(spent), fraction: 1, color: P.forest)
                    InsightBarRow(label: "Usual by now", value: MintActivityData.money(usual), fraction: usual / spent, color: P.text.opacity(0.28))
                }
            }
        }
        if data.isDesignFixture {
            InsightCard(title: "Dining is where you are saving", text: "Two meals out this week against five last week.") {
                MintDiningProjection(budget: allocations.first { $0.category == .dining }?.budget ?? 0)
            }
        }
    }
}

struct MintWhereItWent: View {
    let data: MintActivityData
    @Binding var selection: BudgetCategory?
    private var categories: [BudgetCategory] {
        data.categorySpend.keys.sorted { (data.categorySpend[$0] ?? 0) > (data.categorySpend[$1] ?? 0) }
    }
    var body: some View {
        MintPremierGlassCard(padding: .init(top: 18, leading: 20, bottom: 6, trailing: 20)) {
            VStack(spacing: 0) {
                HStack {
                    Text("Where it went").pFont(MintActivityType.cardTitle, .medium, tracking: -0.02)
                    Spacer()
                    if !data.usual.isEmpty {
                        let delta = data.spent - data.usual.values.reduce(0, +)
                        Text("\(MintActivityData.money(abs(delta))) \(delta > 0 ? "above" : "below") your usual").pFont(MintActivityType.summary, color: P.text2)
                    }
                }
                AllocationBar(rows: categories.map { Allocation(category: $0, budget: Int(data.categorySpend[$0] ?? 0), spent: nil) }, plan: Int(data.spent))
                    .padding(.top, 14).padding(.bottom, 4)
                ForEach(categories) { category in
                    Button { selection = category } label: {
                        WentRow(category: category, spent: Int(data.categorySpend[category] ?? 0),
                                usual: data.usual[category].map(Int.init), first: category == categories.first)
                    }
                }
            }
        }.padding(.top, 14)
    }
}

struct MintBudgetFixCard: View {
    let model: BudgetsModel
    private var candidates: [Allocation] {
        model.rows.filter { $0.budget >= -model.unassigned }
            .sorted { ($0.budget - ($0.spent ?? 0)) > ($1.budget - ($1.spent ?? 0)) }
    }
    var body: some View {
        MintPremierGlassCard(padding: .init(top: 16, leading: 18, bottom: 16, trailing: 18)) {
            VStack(alignment: .leading, spacing: 10) {
                Text("Where should the $\(-model.unassigned) come from?").pFont(MintActivityType.field, .medium)
                FlowLayout(spacing: 8) {
                    ForEach(Array(candidates.prefix(3))) { row in
                        Button { model.take(-model.unassigned, from: row.category) } label: {
                            FilterChip(title: "\(row.category.rawValue) −$\(-model.unassigned)", selected: row.id == candidates.first?.id)
                        }
                    }
                    Button(action: model.raisePlan) {
                        MintRaisePlanChip(amount: model.assigned)
                    }
                }
            }.frame(maxWidth: .infinity, alignment: .leading)
        }.padding(.top, 12)
    }
}

enum BudgetEditTarget: Identifiable {
    case plan
    case category(BudgetCategory)
    var id: String { title }
    var title: String {
        switch self {
        case .plan: "Monthly plan"
        case .category(let category): category.rawValue
        }
    }
}

struct MintBudgetEditor: View {
    let model: BudgetsModel
    let target: BudgetEditTarget
    @Environment(\.dismiss) private var dismiss
    @State private var digits = ""
    var body: some View {
        PaevosPage {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    RoundButton(systemName: "xmark") { dismiss() }
                    Spacer()
                    Text(target.title).pFont(MintActivityType.field, color: P.text2)
                    Spacer()
                    Color.clear.frame(width: 40, height: 40)
                }.padding(.top, 5)
                Text(question).pFont(MintActivityType.question, .light, tracking: -0.03).padding(.top, 30)
                Text("$" + (Int(digits) ?? 0).formatted()).pFont(MintActivityType.entryAmount, .extraLight, tracking: -0.05).padding(.top, 22)
                GoldRuleNote(text: "This changes your plan only. Paevos never moves money.").padding(.top, 22)
                Spacer()
                Button {
                    let value = Int(digits) ?? 0
                    switch target {
                    case .plan: model.plan = value
                    case .category(let category): model.set(category, to: value)
                    }
                    dismiss()
                } label: { PrimaryButton(title: "Save") }
                .disabled(digits.isEmpty)
                Keypad { key in
                    if key == "del" { if !digits.isEmpty { digits.removeLast() } }
                    else if key != "." && digits.count < 7 { digits += key }
                }.padding(.top, 12)
            }.padding(.horizontal, 24).padding(.bottom, 30)
        }
        .onAppear {
            switch target {
            case .plan: digits = String(model.plan)
            case .category(let category): digits = String(model.rows.first { $0.category == category }?.budget ?? 0)
            }
        }
    }
    private var question: String {
        switch target {
        case .plan: "How much do you want to plan for each month?"
        case .category: "How much do you want to spend on \(target.title) each month?"
        }
    }
}
