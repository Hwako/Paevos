import SwiftUI
import Charts

private enum PremiumStyle {
    static let surface = Color.primary.opacity(0.055)
    static let forest = Color(hex: 0x10251B)
    static let forestBorder = Color(hex: 0x284134)
    static let rule = Color.primary.opacity(0.10)
    static let muted = Color.secondary
    static let radius: CGFloat = 18
    static let margin = Handoff.margin
    static let title = Handoff.title
    static let section = Font.system(size: 12, weight: .semibold)
}

private struct PremiumGoal: Identifiable, Codable {
    var id = UUID()
    var name: String
    var target: Double
    var saved: Double
    var monthly: Double? = nil
    var icon: String? = nil
}
private struct PremiumBudget: Identifiable, Codable {
    var id = UUID()
    var name: String
    var amount: Double
}

struct PremiumExperience: View {
    @Environment(\.colorScheme) private var scheme
    @AppStorage("premiumGoals") private var goalsJSON = "[]"
    @AppStorage("premiumBudgets") private var budgetsJSON = "[]"
    @AppStorage("manualTransactions") private var transactionsJSON = "[]"
    @AppStorage("premiumAppearance") private var appearance = "dark"
    @StateObject private var cloud = PaevosCloudStore()
    @State private var ledger = HandoffLedger()
    @State private var restoring = true
    @State private var tab = 0
    @State private var scrollPosition = ScrollPosition(edge: .top)
    @State private var askText = ""
    @State private var activityFilter = "All"
    @State private var activitySearch = ""
    @State private var showActivitySearch = false
    @State private var askUnavailable = false
    @State private var showSettings = false
    @State private var sheet: PremiumSheet?
    @State private var selectedGoal: PremiumGoal?
    @State private var selectedTransaction: ManualTransaction?
    @State private var selectedBudget: PremiumBudget?
    private var goals: [PremiumGoal] { Handoff.fixtures ? Self.fixtureGoals : cloud.userID == nil ? decode(goalsJSON) : cloud.goals.map { PremiumGoal(id: $0.id, name: $0.name, target: Double($0.targetCents) / 100, saved: Double($0.savedCents) / 100) } }
    private static let fixtureGoals: [PremiumGoal] = {
        #if DEBUG
        [PremiumGoal(name: "Emergency fund", target: 3000, saved: 1840, monthly: 160), PremiumGoal(name: "Japan trip", target: 2400, saved: 420, monthly: 120),
         PremiumGoal(name: "New laptop", target: 1800, saved: 650, monthly: 150, icon: "laptopcomputer"), PremiumGoal(name: "Wedding gift", target: 400, saved: 300, monthly: 50, icon: "gift")]
        #else
        []
        #endif
    }()
    private static let fixtureBudgets: [PremiumBudget] = {
        #if DEBUG
        [PremiumBudget(name: "Groceries", amount: 500), PremiumBudget(name: "Dining & coffee", amount: 320), PremiumBudget(name: "Transport", amount: 200), PremiumBudget(name: "Shopping", amount: 300), PremiumBudget(name: "Entertainment", amount: 120), PremiumBudget(name: "Health", amount: 100), PremiumBudget(name: "Other", amount: 250)]
        #else
        []
        #endif
    }()
    private let defaultCategories = ["Groceries", "Dining & coffee", "Transport", "Shopping", "Entertainment", "Health", "Personal care", "Other"]
    private var transactions: [ManualTransaction] { Handoff.fixtures ? HandoffTransactionFixtures.items : cloud.userID == nil ? decode(transactionsJSON) : ledger.transactions }
    private var thisMonth: [ManualTransaction] { transactions.filter { $0.pending != true && Calendar.current.isDate($0.date, equalTo: Handoff.now, toGranularity: .month) } }
    private var budgets: [PremiumBudget] { Handoff.fixtures ? Self.fixtureBudgets : cloud.userID == nil ? decode(budgetsJSON) : cloud.budgets.map { PremiumBudget(id: $0.id, name: $0.name, amount: Double($0.monthlyLimitCents) / 100) } }
    private func decode<T: Decodable>(_ value: String) -> [T] { (try? JSONDecoder().decode([T].self, from: Data(value.utf8))) ?? [] }
    private func encode<T: Encodable>(_ value: [T]) -> String { String(data: (try? JSONEncoder().encode(value)) ?? Data("[]".utf8), encoding: .utf8) ?? "[]" }
    private var preferredScheme: ColorScheme? { appearance == "dark" ? .dark : appearance == "light" ? .light : nil }

    var body: some View {
        GeometryReader { geometry in
        ZStack(alignment: .bottom) {
            Handoff.background.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: Handoff.screenGap) {
                    if tab != 4 { header }
                    if cloud.isBusy { ProgressView("Updating your plans") }
                    if let message = cloud.message { Text(message).font(Handoff.caption).foregroundStyle(Handoff.muted) }
                    switch tab {
                    case 0: HandoffHome(ledger: ledger, reviewItems: transactions.filter { $0.needsReview == true }) { sheet = .afford }
                    case 1: activity
                    case 2: budget
                    case 3: goalsPage
                    default: HandoffAsk(spending: thisMonth.isEmpty ? nil : thisMonth.reduce(0) { $0 + Double($1.amountCents) / 100 }, bills: ledger.bills.isEmpty ? nil : ledger.bills.filter { !$0.paid }.reduce(0) { $0 + $1.amount }, progress: goals.first.map { $0.saved / max($0.target, 1) }, question: $askText)
                    }
                }.padding(.horizontal, PremiumStyle.margin).padding(.top, max(0, 66 - geometry.safeAreaInsets.top)).padding(.bottom, tab == 4 ? 180 : 120)
            }.scrollIndicators(.hidden).scrollPosition($scrollPosition)
        }
        .overlay(alignment: .bottom) {
            VStack(spacing: 14) {
                if tab == 4 {
                    HStack(spacing: 8) {
                        TextField("Ask about your money", text: $askText).font(Handoff.section).onSubmit { askUnavailable = true }
                        Spacer()
                        Button { askUnavailable = true } label: { Image(systemName: "arrow.up").font(Handoff.section).foregroundStyle(Handoff.askInk).frame(width: 38, height: 38).background(Handoff.askFill, in: Circle()) }.buttonStyle(.plain).accessibilityLabel("Send question")
                    }.padding(.leading, 16).padding(.trailing, 6).frame(height: 54).background(Handoff.navSurface, in: Capsule()).overlay(Capsule().strokeBorder(Handoff.rule)).padding(.horizontal, 12)
                }
                HandoffNavigation(selection: $tab)
            }.padding(.bottom, max(0, 28 - geometry.safeAreaInsets.bottom))
                .offset(y: max(0, geometry.safeAreaInsets.bottom - 28))
                .background(alignment: .bottom) { LinearGradient(colors: [.clear, Handoff.background, Handoff.background], startPoint: .top, endPoint: .bottom).padding(.top, -18).ignoresSafeArea(edges: .bottom).allowsHitTesting(false) }
        }
        }
        .foregroundStyle(Handoff.ink)
        .alert("Ask isn’t connected yet", isPresented: $askUnavailable) { Button("OK", role: .cancel) {} } message: { Text("Your question stays on this device. The assistant service is not available in this build.") }
        .opacity(restoring ? 0 : 1)
        .accessibilityHidden(restoring)
        .overlay { if restoring { ProgressView("Loading your records") } }
        .preferredColorScheme(preferredScheme)
        .tint(Handoff.ink)
        .task {
            ledger.load(userID: nil)
            if !Handoff.fixtures { await cloud.restore() }
            ledger.load(userID: cloud.userID)
            restoring = false
            #if DEBUG
            if let argument = ProcessInfo.processInfo.arguments.first(where: { $0.hasPrefix("--handoff-tab=") }),
               let value = Int(argument.replacingOccurrences(of: "--handoff-tab=", with: "")), (0...4).contains(value) { tab = value }
            if let argument = ProcessInfo.processInfo.arguments.first(where: { $0.hasPrefix("--handoff-scroll=") }),
               let y = Double(argument.replacingOccurrences(of: "--handoff-scroll=", with: "")) {
                try? await Task.sleep(for: .milliseconds(400)); scrollPosition.scrollTo(y: y)
            }
            // Opens one panel directly so designs can be checked without tapping through.
            if let argument = ProcessInfo.processInfo.arguments.first(where: { $0.hasPrefix("--handoff-sheet=") }) {
                switch argument.replacingOccurrences(of: "--handoff-sheet=", with: "") {
                case "settings": showSettings = true
                case "goal-detail": selectedGoal = goals.first
                case "budget-detail": selectedBudget = budgets.first
                case "transaction-detail": selectedTransaction = transactions.first
                case let name: sheet = PremiumSheet(rawValue: name)
                }
            }
            #endif
        }
        .onChange(of: cloud.userID) { ledger.load(userID: cloud.userID) }
        .fullScreenCover(isPresented: $showSettings) { HandoffSettings(cloud: cloud, ledger: ledger, appearance: $appearance).preferredColorScheme(preferredScheme) }
        .sheet(item: $sheet) { selected in
            switch selected {
            case .settings: HandoffSettings(cloud: cloud, ledger: ledger, appearance: $appearance)
            case .account: HandoffAccountEditor(ledger: ledger)
            case .afford: HandoffAfford(ledger: ledger).presentationDetents([.fraction(0.75), .large]).presentationDragIndicator(.visible)
            case .goal: goalEditor
            case .budget: budgetEditor
            case .signin: CloudSignInView(cloud: cloud)
            case .transaction:
                ManualTransactionSheet(categories: Array(Set(defaultCategories + budgets.map(\.name))).sorted()) { transaction in
                    guard !Handoff.fixtures else { return }; var items = transactions; items.append(transaction); saveTransactions(items); sheet = nil
                }
            }
        }
        .sheet(item: $selectedGoal) { goal in
            GoalDetailSheet(goal: goal, cloud: cloud, onSave: saveGoal, onDelete: deleteGoal).presentationDetents([.fraction(0.78), .large]).presentationDragIndicator(.visible)
        }
        .sheet(item: $selectedBudget) { budget in
            BudgetDetailSheet(budget: budget, spent: thisMonth.filter { $0.category == budget.name }.reduce(0) { $0 + Double($1.amountCents) / 100 }, cloud: cloud, onSave: saveBudget).presentationDetents([.fraction(0.62), .large]).presentationDragIndicator(.visible)
        }
        .sheet(item: $selectedTransaction) { transaction in
            ManualTransactionDetail(transaction: transaction) { id in guard !Handoff.fixtures else { return }; saveTransactions(transactions.filter { $0.id != id }); selectedTransaction = nil }.presentationDetents([.fraction(0.65), .large]).presentationDragIndicator(.visible)
        }
    }
    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 3) {
                if tab == 0 { Text(Handoff.now, format: .dateTime.weekday(.wide).month(.abbreviated).day()).font(Handoff.caption).foregroundStyle(Handoff.muted) }
                else if tab == 1 { Text(Handoff.now, format: .dateTime.month(.wide).year()).font(Handoff.caption).foregroundStyle(Handoff.muted) }
                else if tab == 2 { Text(Handoff.now, format: .dateTime.month(.wide)).font(Handoff.caption).foregroundStyle(Handoff.muted) }
                else if tab == 3 { Text("Saving and paying down").font(Handoff.caption).foregroundStyle(Handoff.muted) }
                Text(["Home", "Activity", "Budget", "Goals", "Ask"][tab]).font(Handoff.screenHeader)
            }
            Spacer()
            if Handoff.fixtures { Text("DEMO").font(.system(size: 8, weight: .medium)).tracking(1).foregroundStyle(Handoff.muted) }
            if tab == 0 { Button { showSettings = true } label: { Image(systemName: "gearshape").font(.system(size: 18)).foregroundStyle(Handoff.gear).frame(width: 38, height: 38).background(Handoff.surface, in: Circle()).overlay(Circle().strokeBorder(Handoff.rule)) }.accessibilityLabel("Settings") }
        }
    }
    private var activity: some View {
        let places = Dictionary(grouping: thisMonth, by: \.name).map { (name: $0.key, total: $0.value.reduce(Int64(0)) { $0 + $1.amountCents }, count: $0.value.count) }.sorted { $0.total > $1.total }
        let categories = Dictionary(grouping: thisMonth, by: \.category).map { (name: $0.key, total: $0.value.reduce(Int64(0)) { $0 + $1.amountCents }) }.sorted { $0.total > $1.total }
        let visible = transactions.filter { (activityFilter == "All" || $0.category == activityFilter) && (activitySearch.isEmpty || $0.name.localizedCaseInsensitiveContains(activitySearch)) }.sorted { $0.date > $1.date }
        return VStack(alignment: .leading, spacing: 24) {
            HandoffActivitySummary(transactions: thisMonth).padding(.horizontal, -6)
            HStack { HandoffLabel(title: "WHERE IT WENT"); Spacer(); Text("\(categories.count) categor\(categories.count == 1 ? "y" : "ies")").font(Handoff.caption).foregroundStyle(Handoff.muted) }
            HandoffBreakdown(transactions: thisMonth).padding(.horizontal, -6).padding(.top, -12)
            HStack { HandoffLabel(title: "TOP PLACES"); Spacer(); Text("by amount").font(Handoff.caption).foregroundStyle(Handoff.muted) }
            if places.isEmpty { Text("Your most visited places will appear here.").font(Handoff.body).foregroundStyle(Handoff.muted) }
            else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(Array(places.prefix(6).enumerated()), id: \.element.name) { index, place in
                            VStack(spacing: 0) {
                                merchantMark(place.name, size: 46)
                                Text((Double(place.total) / 100).formatted(.currency(code: "USD").precision(.fractionLength(0)))).font(.system(size: 16, weight: .semibold)).tracking(-0.3).padding(.top, 10)
                                Text(place.name).font(.system(size: 11.5, weight: .semibold)).lineLimit(1).padding(.top, 1)
                                Text("\(place.count) visit\(place.count == 1 ? "" : "s")").font(.system(size: 10.5, weight: .medium)).foregroundStyle(Handoff.muted)
                            }.padding(.horizontal, 6).padding(.top, 14).padding(.bottom, 12).frame(width: 96)
                                .background(Handoff.surface, in: RoundedRectangle(cornerRadius: 20))
                                .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(Handoff.rule))
                                .overlay(alignment: .topTrailing) {
                                    if index == 0 { Text("TOP").font(.system(size: 9, weight: .bold)).tracking(0.5).foregroundStyle(Handoff.accentLink).padding(8) }
                                }
                        }
                    }.padding(.horizontal, 16).padding(.vertical, 2)
                }.padding(.horizontal, -Handoff.margin).padding(.top, -10)
            }
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    HandoffLabel(title: "TRANSACTIONS")
                    Spacer()
                    Button(showActivitySearch ? "Close" : "Search") { showActivitySearch.toggle(); if !showActivitySearch { activitySearch = "" } }
                        .font(.system(size: 13, weight: .semibold)).foregroundStyle(Handoff.accentLink)
                }.padding(.top, 22)
                if showActivitySearch { TextField("Search purchases", text: $activitySearch).font(Handoff.body).padding(14).handoffSurface(radius: Handoff.fieldRadius).padding(.top, 12) }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(["All"] + activityCategories, id: \.self) { category in
                            let on = activityFilter == category
                            Button { activityFilter = category } label: {
                                Text(category).font(.system(size: 13, weight: .semibold)).foregroundStyle(on ? Handoff.chipSolidInk : Handoff.secondary)
                                    .padding(.horizontal, 13).frame(height: 32)
                                    .background(on ? Handoff.chipSolidFill : Handoff.surface, in: Capsule())
                                    .overlay(Capsule().strokeBorder(on ? .clear : Handoff.rule))
                            }.buttonStyle(.plain)
                        }
                    }.padding(.horizontal, Handoff.margin).padding(.top, 14).padding(.bottom, 2)
                }.padding(.horizontal, -Handoff.margin)
                VStack(spacing: 0) {
                    Rectangle().fill(Handoff.rule).frame(height: 1)
                    Button { sheet = .transaction } label: {
                        HStack(spacing: 6) { Text("+").font(.system(size: 18)); Text("Add transaction").font(.system(size: 13, weight: .medium)) }
                            .foregroundStyle(Handoff.secondary).frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    }.buttonStyle(.plain)
                }.padding(.top, 12)
                if visible.isEmpty { Text("No purchases match.").font(Handoff.body).foregroundStyle(Handoff.muted).padding(.top, 16) }
                ForEach(transactionDays(visible), id: \.day) { group in
                    HStack {
                        Text(dayLabel(group.day))
                        Spacer()
                        Text((Double(group.items.reduce(Int64(0)) { $0 + $1.amountCents }) / 100).formatted(.currency(code: "USD")))
                    }.font(.system(size: 12, weight: .semibold)).tracking(0.24).foregroundStyle(Handoff.muted).padding(.top, 16).padding(.bottom, 4)
                    ForEach(Array(group.items.enumerated()), id: \.element.id) { index, transaction in
                        if index > 0 { Rectangle().fill(Handoff.rule).frame(height: 1).padding(.leading, 50) }
                        Button { selectedTransaction = transaction } label: { transactionRow(transaction) }.buttonStyle(.plain)
                    }
                }
            }.padding(.top, -12)
                .background(alignment: .top) { Rectangle().fill(Handoff.rule).frame(height: 1).padding(.horizontal, -Handoff.margin) }
        }
    }
    /// Round merchant logos, drawn the way the design draws them (white circle, logo filled or padded).
    private func merchantMark(_ name: String, size: CGFloat = 38) -> some View { HandoffMerchantMark(name: name, size: size) }
    private var activityCategories: [String] {
        let order = ["Groceries", "Dining & coffee", "Transport", "Shopping", "Entertainment", "Health", "Personal care", "Other"]
        let used = Set(transactions.map(\.category))
        return order.filter { used.contains($0) } + used.subtracting(order).sorted()
    }
    private func categoryColor(_ name: String) -> Color {
        switch name { case "Groceries": Handoff.chartColors[0]; case "Dining & coffee": Handoff.chartColors[1]; case "Transport": Handoff.chartColors[2]; case "Shopping": Handoff.chartColors[3]; case "Entertainment": Color(hex: 0xC99A9A); case "Health": Color(hex: 0x9CC2C6); default: Handoff.chartColors[4] }
    }
    private func transactionDays(_ items: [ManualTransaction]) -> [(day: Date, items: [ManualTransaction])] {
        Dictionary(grouping: items) { Calendar.current.startOfDay(for: $0.date) }.map { (day: $0.key, items: $0.value) }.sorted { $0.day > $1.day }
    }
    private func dayLabel(_ day: Date) -> String {
        let calendar = Calendar.current
        let monthDay = day.formatted(.dateTime.month(.abbreviated).day())
        if calendar.isDate(day, inSameDayAs: Handoff.now) { return "Today · " + monthDay }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: Handoff.now), calendar.isDate(day, inSameDayAs: yesterday) { return "Yesterday · " + monthDay }
        return day.formatted(.dateTime.weekday(.wide)) + ", " + monthDay
    }
    private func transactionRow(_ transaction: ManualTransaction) -> some View {
        HStack(spacing: 12) {
            merchantMark(transaction.name)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(transaction.name).font(.system(size: 15, weight: .semibold)).lineLimit(1)
                    if transaction.pending == true { Text("PENDING").font(.system(size: 10, weight: .semibold)).tracking(0.5).foregroundStyle(Handoff.amberInk) }
                }
                HStack(spacing: 0) {
                    RoundedRectangle(cornerRadius: 2).fill(categoryColor(transaction.category)).frame(width: 6, height: 6).padding(.trailing, 6)
                    Text(transaction.category)
                    if transaction.needsReview == true { Text(" · "); Text("Needs review").foregroundStyle(Handoff.amberInk) }
                }.font(.system(size: 12.5, weight: .medium)).foregroundStyle(Handoff.muted)
            }
            Spacer(minLength: 8)
            Text("−" + (Double(transaction.amountCents) / 100).formatted(.currency(code: "USD"))).font(.system(size: 15, weight: .semibold)).monospacedDigit()
        }.padding(.vertical, 12).contentShape(Rectangle())
    }
    private var budget: some View {
        let total = budgets.reduce(0) { $0 + $1.amount }
        let unbudgeted = Array(Set(thisMonth.map(\.category))).filter { name in !budgets.contains { $0.name == name } }.sorted()
        let spent = thisMonth.filter { transaction in budgets.contains { $0.name == transaction.category } }.reduce(0.0) { $0 + Double($1.amountCents) / 100 }
        return VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 9) {
                HStack { section("LEFT TO SPEND"); Spacer(); Text("\(max(0, (Calendar.current.range(of: .day, in: .month, for: Handoff.now)?.count ?? 30) - Calendar.current.component(.day, from: Handoff.now) + 1)) days left").font(Handoff.caption.weight(.semibold)).foregroundStyle(Handoff.tagInk).padding(.horizontal, 9).padding(.vertical, 5).background(Handoff.tagFill, in: Capsule()) }.frame(minHeight: 25)
                if !budgets.isEmpty {
                    HandoffMoney(amount: total - spent)
                    Text("About " + ((total - spent) / Double(max(1, (Calendar.current.range(of: .day, in: .month, for: Handoff.now)?.count ?? 30) - Calendar.current.component(.day, from: Handoff.now) + 1))).formatted(.currency(code: "USD").precision(.fractionLength(0))) + " a day from here").font(Handoff.body).foregroundStyle(Handoff.secondary)
                } else {
                    Text("—").font(Handoff.amount)
                    Text(budgets.isEmpty ? "Add category limits to plan your month." : "Spending data is not available for this account.").font(Handoff.body).foregroundStyle(Handoff.muted)
                }
                HandoffCalendar(transactions: thisMonth, monthlyBudget: total).padding(.top, 6)
            }.frame(maxWidth: .infinity, alignment: .leading).padding(20).background(Handoff.heroGradient, in: RoundedRectangle(cornerRadius: Handoff.heroRadius)).overlay(RoundedRectangle(cornerRadius: Handoff.heroRadius).strokeBorder(Handoff.rule)).padding(.horizontal, -6)
            HStack { HandoffLabel(title: "CATEGORIES"); Spacer(); Text(spent.formatted(.currency(code: "USD").precision(.fractionLength(0))) + " of " + total.formatted(.currency(code: "USD").precision(.fractionLength(0)))).font(Handoff.caption).foregroundStyle(Handoff.muted) }
            if budgets.isEmpty { Text("Add a category to start your budget.").font(Handoff.body).foregroundStyle(Handoff.muted) }
            VStack(spacing: 0) {
            ForEach(budgets) { item in
                let used = thisMonth.filter { $0.category == item.name }.reduce(0.0) { $0 + Double($1.amountCents) / 100 }
                Button { cloud.message = nil; selectedBudget = item } label: { HStack(alignment: .top, spacing: 14) {
                    categoryMark(item.name).foregroundStyle(Handoff.iconTint).frame(width: 36, height: 36).background(Handoff.iconWash, in: Circle()).padding(.top, -6)
                    VStack(alignment: .leading, spacing: 9) {
                        HStack { Text(item.name).font(Handoff.section); Spacer(); Text(item.amount - used > -0.5 ? max(0, item.amount - used).formatted(.currency(code: "USD").precision(.fractionLength(0))) + " left" : (used - item.amount).formatted(.currency(code: "USD").precision(.fractionLength(0))) + " over").font(Handoff.caption).foregroundStyle(Handoff.muted).monospacedDigit() }
                        GeometryReader { geometry in ZStack(alignment: .leading) { Capsule().fill(PremiumStyle.rule); Capsule().fill(Handoff.progress).frame(width: geometry.size.width * min(used / max(item.amount, 1), 1)) } }.frame(height: 8)
                        Text(cloud.userID == nil ? "\(used.formatted(.currency(code: "USD").precision(.fractionLength(0)))) of \(item.amount.formatted(.currency(code: "USD").precision(.fractionLength(0))))" : "Monthly limit").font(Handoff.caption).foregroundStyle(Handoff.muted)
                        let merchants = thisMonth.filter { $0.category == item.name }.sorted { $0.date > $1.date }.map(\.name).reduce(into: [String]()) { if !$0.contains($1) { $0.append($1) } }
                        Text(merchants.isEmpty ? "No spending yet" : merchants.prefix(2).joined(separator: " · ")).font(Handoff.caption).foregroundStyle(Handoff.muted)
                    }
                    Image(systemName: "chevron.right").font(Handoff.caption).foregroundStyle(Handoff.muted)
                }.padding(.horizontal, 20).padding(.vertical, 20) }.buttonStyle(.plain)
                if item.id != budgets.last?.id { Rectangle().fill(Handoff.rule).frame(height: 1).padding(.leading, 64) }
            }
            }.handoffSurface().padding(.horizontal, -6).padding(.top, -12)
            ForEach(unbudgeted, id: \.self) { name in
                Button { sheet = .budget } label: {
                    HStack(spacing: 14) {
                        categoryMark(name).foregroundStyle(Handoff.iconTint).frame(width: 36, height: 36).background(Handoff.iconWash, in: Circle())
                        Text(name).font(Handoff.section)
                        Spacer()
                        Text("Set a limit").font(Handoff.caption).foregroundStyle(Handoff.muted)
                    }.padding(16).handoffSurface(radius: Handoff.fieldRadius)
                }.buttonStyle(.plain)
            }
            Button("+ Add category") { sheet = .budget }.font(.system(size: 13, weight: .medium)).foregroundStyle(Handoff.secondary).padding(.top, -10)
            VStack(alignment: .leading, spacing: 0) {
                HandoffLabel(title: "NOT COUNTED HERE").padding(.bottom, 12)
                Rectangle().fill(Handoff.rule).frame(height: 1)
                HStack(spacing: 0) {
                    notCounted(ledger.bills.filter { !$0.paid }.reduce(0) { $0 + $1.amount }, "Bills ahead ›", link: true)
                    Rectangle().fill(Handoff.rule).frame(width: 1, height: 44)
                    notCounted(transactions.filter { $0.pending == true }.reduce(0) { $0 + Double($1.amountCents) / 100 }, "Pending").padding(.leading, 14)
                    Rectangle().fill(Handoff.rule).frame(width: 1, height: 44)
                    notCounted(ledger.bills.filter(\.paid).reduce(0) { $0 + $1.amount }, "Bills paid").padding(.leading, 14)
                }.padding(.vertical, 14)
                Rectangle().fill(Handoff.rule).frame(height: 1)
            }.padding(.top, 8)
        }
    }
    private func notCounted(_ amount: Double, _ title: String, link: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(amount.formatted(.currency(code: "USD").precision(.fractionLength(0)))).font(.system(size: 22, weight: .semibold)).tracking(-0.4)
            Text(title).font(.system(size: 12, weight: .medium)).foregroundStyle(link ? Handoff.accentLink : Handoff.muted)
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
    private func categoryMark(_ name: String) -> some View {
        let symbols = ["groceries": "basket", "dining & coffee": "fork.knife", "transport": "bus", "shopping": "bag", "entertainment": "play.rectangle", "health": "cross.case", "personal care": "person.crop.circle", "other": "ellipsis"]
        let key = name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return Group {
            if let symbol = symbols[key] { Image(systemName: symbol).font(.system(size: 15, weight: .light)) }
            else { Text(name.split(separator: " ").prefix(2).compactMap(\.first).map(String.init).joined().uppercased()).font(.caption.weight(.semibold)) }
        }
    }
    private var goalsPage: some View {
        let saved = goals.reduce(0) { $0 + $1.saved }
        let target = goals.reduce(0) { $0 + $1.target }
        return VStack(alignment: .leading, spacing: 0) {
            HandoffSavingsRing(saved: saved, target: target, firstSaved: goals.first?.saved ?? 0, monthly: goals.compactMap(\.monthly).reduce(0, +))
                .frame(maxWidth: .infinity).padding(.top, 8)
            if let nextGoal = goals.filter({ $0.saved < $0.target }).min(by: { milestoneRemaining($0) < milestoneRemaining($1) }) {
                HandoffGoalMilestone(name: nextGoal.name, saved: nextGoal.saved, target: nextGoal.target, monthly: nextGoal.monthly)
                    .padding(.horizontal, -6).padding(.top, 8)
            }
            HStack { HandoffLabel(title: "SAVING"); Spacer(); Text(saved, format: .currency(code: "USD")).font(Handoff.caption).foregroundStyle(Handoff.secondary) }.padding(.top, 28).padding(.bottom, 24)
            VStack(spacing: 0) {
                ForEach(goals) { goal in
                    Button { cloud.message = nil; selectedGoal = goal } label: {
                        HandoffSavingRow(name: goal.name, saved: goal.saved, target: goal.target, monthly: goal.monthly, icon: goal.icon, secondary: goal.id != goals.first?.id)
                    }.buttonStyle(.plain)
                }
                HStack(alignment: .top, spacing: 18) {
                    Circle().strokeBorder(Handoff.goalSecondary).background(Handoff.background, in: Circle()).frame(width: 8, height: 8).padding(.leading, 3).padding(.top, 8)
                    Button("+ Add a goal") { sheet = .goal }.font(Handoff.body).foregroundStyle(Handoff.secondary).frame(minHeight: 32)
                    Spacer()
                }.frame(height: 48, alignment: .top)
            }.background(alignment: .leading) { Rectangle().fill(Handoff.rule).frame(width: 2).padding(.leading, 6) }
            HandoffPayoffs(ledger: ledger).padding(.top, 28)
        }
    }
    private func milestoneRemaining(_ goal: PremiumGoal) -> Double {
        let next = [0.25, 0.5, 0.75, 1.0].first { $0 > goal.saved / max(goal.target, 1) } ?? 1
        return goal.target * next - goal.saved
    }
    private func section(_ text: String) -> some View { Text(text).font(PremiumStyle.section).tracking(1.3).foregroundStyle(PremiumStyle.muted) }
    private func saveTransactions(_ items: [ManualTransaction]) {
        guard !Handoff.fixtures else { return }
        if cloud.userID == nil { transactionsJSON = encode(items) }
        else { ledger.transactions = items; ledger.save() }
    }

    private func saveGoal(_ updated: PremiumGoal) {
        guard !Handoff.fixtures else { return }
        if cloud.userID == nil { var items = goals; if let index = items.firstIndex(where: { $0.id == updated.id }) { items[index] = updated; goalsJSON = encode(items); selectedGoal = updated } }
        else { Task { do { try await cloud.updateGoal(id: updated.id, name: updated.name, target: Int64((updated.target * 100).rounded()), saved: Int64((updated.saved * 100).rounded())); selectedGoal = updated } catch { cloud.message = error.localizedDescription } } }
    }
    private func deleteGoal(_ goal: PremiumGoal) {
        guard !Handoff.fixtures else { return }
        if cloud.userID == nil { goalsJSON = encode(goals.filter { $0.id != goal.id }); selectedGoal = nil }
        else { Task { do { try await cloud.deleteGoal(id: goal.id); selectedGoal = nil } catch { cloud.message = error.localizedDescription } } }
    }
    private func saveBudget(_ updated: PremiumBudget) {
        guard !Handoff.fixtures else { return }
        if cloud.userID == nil { var items = budgets; if let index = items.firstIndex(where: { $0.id == updated.id }) { items[index] = updated; budgetsJSON = encode(items); selectedBudget = nil } }
        else { Task { do { try await cloud.updateBudget(id: updated.id, cents: Int64((updated.amount * 100).rounded())); selectedBudget = nil } catch { cloud.message = error.localizedDescription } } }
    }
    private var goalEditor: some View { PremiumAmountEditor(cloud: cloud, title: "New goal", nameLabel: "What are you saving for?", amountLabel: "Target amount") { name, amount, saved, monthly, icon in if Handoff.fixtures { return }; if cloud.userID == nil { var items = goals; items.append(PremiumGoal(name: name, target: amount, saved: saved, monthly: monthly, icon: icon)); goalsJSON = encode(items); sheet = nil } else { Task { do { try await cloud.addGoal(name: name, cents: Int64((amount * 100).rounded())); sheet = nil } catch { cloud.message = error.localizedDescription } } } } }
    private var budgetEditor: some View {
        CategoryPickerSheet(existing: Set(budgets.map { $0.name.lowercased() }), cloud: cloud) { name, amount in
            guard !Handoff.fixtures else { return }
            if cloud.userID == nil { var items = budgets; items.append(PremiumBudget(name: name, amount: amount)); budgetsJSON = encode(items); sheet = nil }
            else { Task { do { try await cloud.addBudget(name: name, cents: Int64((amount * 100).rounded())); sheet = nil } catch { cloud.message = error.localizedDescription } } }
        }
    }
}

private enum PremiumSheet: String, Identifiable { case settings, account, afford, goal, budget, signin, transaction; var id: String { rawValue } }
private struct PremiumAmountEditor: View {
    @ObservedObject var cloud: PaevosCloudStore
    let title: String
    let nameLabel: String
    let amountLabel: String
    let save: (String, Double, Double, Double, String) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var amount = ""
    @State private var saved = "0"
    @State private var monthly = ""
    @State private var icon = "shield"
    var body: some View {
        HandoffFormSheet(title: title) {
            HandoffField(title: nameLabel, placeholder: "e.g. New laptop", text: $name)
            HandoffField(title: amountLabel, placeholder: "0", text: $amount, currency: true)
            HandoffField(title: "Already saved", placeholder: "0", text: $saved, currency: true).disabled(cloud.userID != nil)
            HandoffField(title: "Each month", placeholder: "0", text: $monthly, currency: true).disabled(cloud.userID != nil)
            VStack(alignment: .leading, spacing: 7) {
                Text("Icon").font(Handoff.body).foregroundStyle(Handoff.muted)
                HStack(spacing: 8) {
                    ForEach(["shield", "airplane", "house", "car", "creditcard"], id: \.self) { symbol in
                        Button { icon = symbol } label: {
                            Image(systemName: symbol).font(Handoff.navIcon).frame(width: 44, height: 38).handoffSurface(radius: 12)
                                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(icon == symbol ? Handoff.ink : .clear))
                        }.buttonStyle(.plain).accessibilityLabel(symbol)
                    }
                }
            }
            if cloud.userID != nil { Text("Cloud goals currently support a target. Add saved money after creating the goal; monthly schedules stay on device.").font(Handoff.caption).foregroundStyle(Handoff.muted) }
            if let message = cloud.message { Text(message).font(Handoff.caption).foregroundStyle(Handoff.muted) }
            HandoffPrimaryButton(title: "Create goal") {
                if let value = Double(amount), value > 0 { save(name.trimmingCharacters(in: .whitespaces), value, Double(saved) ?? 0, Double(monthly) ?? 0, icon) }
            }.disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || (Double(amount) ?? 0) <= 0 || (Double(amount) ?? .infinity) > 1_000_000_000 || (Double(saved) ?? -1) < 0 || (Double(saved) ?? .infinity) > 1_000_000_000 || (!monthly.isEmpty && (Double(monthly) ?? -1) < 0) || (Double(monthly) ?? 0) > 1_000_000_000 || cloud.isBusy)
                .padding(.top, 8)
        }.presentationDetents([.fraction(0.68), .large])
    }
}


private struct GoalDetailSheet: View {
    let goal: PremiumGoal
    @ObservedObject var cloud: PaevosCloudStore
    let onSave: (PremiumGoal) -> Void
    let onDelete: (PremiumGoal) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var amount = ""
    @State private var edit = false
    @State private var confirmDelete = false
    @State private var name = ""
    @State private var target = ""

    var body: some View {
        HandoffFormSheet(title: "", background: Handoff.sheetBackground) {
            VStack(spacing: 12) {
                Image(systemName: goal.name.lowercased().contains("trip") ? "airplane" : "shield").font(.system(size: 25, weight: .light)).foregroundStyle(Handoff.iconTint)
                    .frame(width: 56, height: 56).background(Handoff.tagFill, in: RoundedRectangle(cornerRadius: 18))
                Text(goal.name).font(Handoff.screenHeader)
                if let monthly = goal.monthly, monthly > 0,
                   let date = Calendar.current.date(byAdding: .month, value: Int(ceil(max(0, goal.target - goal.saved) / monthly)), to: Handoff.now) {
                    Text("On track for " + date.formatted(.dateTime.month(.abbreviated).year())).font(Handoff.body).foregroundStyle(Handoff.muted)
                }
                HandoffMoney(amount: goal.saved, compact: true).padding(.top, 4)
            }.frame(maxWidth: .infinity)
            HandoffProgress(value: goal.saved / max(goal.target, 1), height: 6)
            HStack {
                Text("\(Int(min(goal.saved / max(goal.target, 1), 1) * 100))% saved")
                Spacer()
                Text("Target " + goal.target.formatted(.currency(code: "USD").precision(.fractionLength(0))))
            }.font(Handoff.caption).foregroundStyle(Handoff.muted)
            VStack(alignment: .leading, spacing: 7) {
                Text("Add money to this goal").font(Handoff.body).foregroundStyle(Handoff.muted)
                HStack(spacing: 10) {
                    HStack { Text("$").foregroundStyle(Handoff.muted); TextField("0", text: $amount).keyboardType(.decimalPad) }
                        .font(Handoff.section).padding(14).handoffSurface(radius: Handoff.fieldRadius)
                    Button {
                        if let value = Double(amount), value > 0, value <= 1_000_000_000 { var next = goal; next.saved += value; onSave(next); amount = "" }
                    } label: { HStack(spacing: 10) { Text("Add"); Image(systemName: "arrow.up.right") }.font(Handoff.body.weight(.semibold)).foregroundStyle(Handoff.background).frame(width: 84, height: 48).background(Handoff.ink, in: RoundedRectangle(cornerRadius: 12)) }
                        .disabled((Double(amount) ?? 0) <= 0 || (Double(amount) ?? .infinity) > 1_000_000_000)
                }
            }.padding(.top, 16)
            VStack(spacing: 14) {
                if let monthly = goal.monthly {
                    HandoffDetailRow(title: "Monthly contribution", value: monthly.formatted(.currency(code: "USD").precision(.fractionLength(0))))
                }
                HandoffDetailRow(title: "Still to save", value: max(goal.target - goal.saved, 0).formatted(.currency(code: "USD")))
                if let monthly = goal.monthly, monthly > 0 { HStack { Text("Months to go").foregroundStyle(Handoff.muted); Spacer(); Text("\(Int(ceil(max(0, goal.target - goal.saved) / monthly)))") }.font(Handoff.body) }
            }.padding(16).handoffSurface().padding(.top, 1)
            Divider().padding(.top, 8)
            HStack {
                Button("Edit goal") { name = goal.name; target = String(goal.target); edit = true }
                Spacer()
                Button("Delete goal") { confirmDelete = true }.foregroundStyle(Handoff.negative)
            }.font(Handoff.body).padding(.vertical, 10)
            if let message = cloud.message { Text(message).font(Handoff.caption).foregroundStyle(Handoff.muted) }
        }
        .alert("Delete this goal?", isPresented: $confirmDelete) { Button("Delete", role: .destructive) { onDelete(goal) }; Button("Cancel", role: .cancel) {} } message: { Text("This cannot be undone.") }
        .sheet(isPresented: $edit) {
            HandoffFormSheet(title: "Edit goal") {
                HandoffField(title: "Goal name", text: $name)
                HandoffField(title: "Target", text: $target, currency: true)
                HandoffPrimaryButton(title: "Save changes") {
                    if let value = Double(target), value > 0, value <= 1_000_000_000 { var next = goal; next.name = name.trimmingCharacters(in: .whitespacesAndNewlines); next.target = value; onSave(next); edit = false }
                }.disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || (Double(target) ?? 0) <= 0 || (Double(target) ?? .infinity) > 1_000_000_000)
            }.presentationDetents([.medium, .large])
        }
    }
}


private struct BudgetDetailSheet: View {
    let budget: PremiumBudget
    let spent: Double
    @ObservedObject var cloud: PaevosCloudStore
    let onSave: (PremiumBudget) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var amount = ""
    var body: some View {
        HandoffFormSheet(title: "", background: Handoff.sheetBackground) {
            VStack(alignment: .leading, spacing: 6) {
                HandoffLabel(title: "MONTHLY BUDGET")
                Text(budget.name).font(.system(size: 30, weight: .bold)).tracking(-0.8)
            }.padding(.top, -50).padding(.trailing, 52)
            HandoffLabel(title: "YOUR LIMIT").padding(.top, 14)
            HStack {
                Button { adjust(-25) } label: { Image(systemName: "minus").font(.system(size: 18, weight: .medium)).frame(width: 44, height: 44).background(Handoff.surface, in: Circle()) }.buttonStyle(.plain).accessibilityLabel("Lower by $25")
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("$").font(.system(size: 30, weight: .light)).foregroundStyle(Handoff.muted)
                    TextField("Limit", text: $amount).keyboardType(.decimalPad).font(.system(size: 40, weight: .light)).fixedSize()
                }.frame(maxWidth: .infinity)
                Button { adjust(25) } label: { Image(systemName: "plus").font(.system(size: 18, weight: .medium)).frame(width: 44, height: 44).background(Handoff.surface, in: Circle()) }.buttonStyle(.plain).accessibilityLabel("Raise by $25")
            }.padding(.vertical, 12)
            Text("Tap the amount to enter it exactly · adjust by $25").font(Handoff.caption).foregroundStyle(Handoff.muted).frame(maxWidth: .infinity)
            HStack {
                Text("Spent so far  " + spent.formatted(.currency(code: "USD").precision(.fractionLength(0))))
                Spacer()
                Text("Left  " + max(0, (Double(amount) ?? 0) - spent).formatted(.currency(code: "USD").precision(.fractionLength(0))))
            }.font(Handoff.caption).foregroundStyle(Handoff.secondary).padding(.top, 8)
            HandoffProgress(value: spent / max(Double(amount) ?? 0, 1), height: 10)
            HStack(spacing: 8) {
                ForEach([150, 250, 400, 500], id: \.self) { value in
                    Button { amount = String(value) } label: {
                        let on = Double(amount) == Double(value)
                        Text("$\(value)").font(Handoff.caption).foregroundStyle(on ? Handoff.chipOnInk : Handoff.ink).frame(maxWidth: .infinity).frame(height: 38)
                            .handoffSurface(radius: 24)
                            .background(on ? Handoff.chipOnFill : .clear, in: Capsule())
                            .overlay(Capsule().strokeBorder(on ? Handoff.chipOnEdge : .clear, lineWidth: 1.5))
                    }.buttonStyle(.plain)
                }
            }.padding(.top, 4)
            if let message = cloud.message { Text(message).font(Handoff.caption).foregroundStyle(Handoff.muted) }
            HandoffPrimaryButton(title: "Save limit") {
                if let value = Double(amount), value >= 0, value <= 1_000_000_000 { var next = budget; next.amount = value; onSave(next) }
            }.disabled((Double(amount) ?? -1) < 0 || (Double(amount) ?? .infinity) > 1_000_000_000)
                .padding(.top, 16)
        }.onAppear { amount = Self.format(budget.amount) }
    }
    /// Whole amounts show without cents, as in the design ("$ 500").
    private static func format(_ value: Double) -> String { value.rounded() == value ? String(Int(value)) : String(format: "%.2f", value) }
    private func adjust(_ value: Double) { amount = Self.format(min(1_000_000_000, max(0, (Double(amount) ?? 0) + value))) }
}

private struct CategoryPickerSheet: View {
    let existing: Set<String>
    @ObservedObject var cloud: PaevosCloudStore
    let save: (String, Double) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var limit = ""
    private let categories: [(String, String)] = [
        ("Groceries", "basket"), ("Dining & coffee", "fork.knife"), ("Transport", "tram"),
        ("Shopping", "bag"), ("Entertainment", "play.rectangle"), ("Health", "cross.case"),
        ("Personal care", "person.crop.circle"), ("Other", "ellipsis")
    ]
    var body: some View {
        HandoffFormSheet(title: "Add category") {
            Text("Choose a category").font(Handoff.body).foregroundStyle(Handoff.muted)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(categories.filter { !existing.contains($0.0.lowercased()) }, id: \.0) { category in
                    Button { name = category.0 } label: {
                        HStack(spacing: 7) { Image(systemName: category.1); Text(category.0); Spacer(minLength: 0) }
                            .font(Handoff.caption).padding(12).handoffSurface(radius: 12)
                            .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(name == category.0 ? Handoff.chipOnEdge : .clear, lineWidth: 1.5))
                    }.buttonStyle(.plain)
                }
            }
            HandoffField(title: "Or create your own", placeholder: "Category name", text: $name)
            HandoffField(title: "Monthly limit", placeholder: "0", text: $limit, currency: true)
            if let message = cloud.message { Text(message).font(Handoff.caption).foregroundStyle(Handoff.muted) }
            HandoffPrimaryButton(title: "Add category") { if let value = Double(limit) { save(name.trimmingCharacters(in: .whitespacesAndNewlines), value) } }
                .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || existing.contains(name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()) || (Double(limit) ?? -1) < 0 || (Double(limit) ?? .infinity) > 1_000_000_000 || cloud.isBusy)
        }.presentationDetents([.fraction(0.7), .large])
    }
}
