import SwiftUI

struct MintTransactionsView: View {
    let data: MintActivityData
    @Binding var tab: Int
    @Environment(\.dismiss) private var dismiss
    @State private var search = ""
    @State private var category: BudgetCategory?
    @State private var account = "All"
    @State private var categories: Set<BudgetCategory> = []
    @State private var period = "This month"
    @State private var customStart = Date()
    @State private var customEnd = Date()
    @State private var showFilters = false

    private var filtered: [MintActivityData.Purchase] {
        data.purchases.filter {
            (search.isEmpty || $0.merchant.localizedCaseInsensitiveContains(search)) &&
            (category == nil || $0.category == category) &&
            (categories.isEmpty || categories.contains($0.category)) &&
            (account == "All" || $0.account.hasPrefix(account == "Cards" ? "Card" : account)) &&
            (period != "Last 7 days" || $0.day >= data.day - 6) &&
            (period != "Custom" || isWithinCustomDates($0.day))
        }
    }
    private func isWithinCustomDates(_ day: Int) -> Bool {
        guard let date = Calendar.current.date(from: DateComponents(year: data.year, month: data.monthNumber, day: day)) else { return false }
        return date >= Calendar.current.startOfDay(for: customStart) && date <= Calendar.current.startOfDay(for: customEnd)
    }
    private var days: [Int] { Array(Set(filtered.map(\.day))).sorted(by: >) }

    var body: some View {
        PaevosPage {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    RoundButton(systemName: "chevron.left") { dismiss() }
                        .padding(.horizontal, 22).padding(.top, 5).accessibilityLabel("Back")
                    TabHeader(title: "Transactions", sub: "All accounts, \(data.month)")
                    HStack(spacing: 10) {
                        HStack(spacing: 10) {
                            Image(systemName: "magnifyingglass").foregroundStyle(P.placeholder)
                            TextField("Search merchants", text: $search).pFont(MintActivityType.field)
                                .autocorrectionDisabled()
                        }.padding(.horizontal, 16).frame(height: 46)
                            .background(Capsule().fill(P.activitySearchFill))
                            .overlay(Capsule().strokeBorder(P.hairline, lineWidth: 1))
                        RoundButton(systemName: "slider.horizontal.3") { showFilters = true }
                            .accessibilityLabel("Filter transactions")
                    }.padding(.horizontal, 18).padding(.top, 14)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            Button { category = nil; categories = [] } label: { FilterChip(title: "All", selected: category == nil && categories.isEmpty) }
                            ForEach([BudgetCategory.dining, .groceries, .transport, .shopping, .other]) { item in
                                Button { category = item; categories = [] } label: { FilterChip(title: item.rawValue, selected: category == item || categories.contains(item)) }
                            }
                        }.padding(.horizontal, 24)
                    }.padding(.top, 16)
                    HStack {
                        Text("Group by").pFont(MintActivityType.bodySmall, color: P.text2)
                        Spacer()
                        Text("Day").pFont(MintActivityType.link, .medium).padding(.bottom, 6)
                            .overlay(alignment: .bottom) { Rectangle().fill(P.forest).frame(height: 2) }
                        // Merchant grouping is explicitly not designed in v5.
                        Text("Merchant").pFont(MintActivityType.link, color: P.text2).padding(.leading, 22).padding(.bottom, 6)
                            .accessibilityHint("Not available yet")
                    }.padding(.horizontal, 24).padding(.top, 14)
                    if filtered.isEmpty {
                        MintActivityFootnote(text: "No transactions match your search.")
                    }
                    ForEach(days, id: \.self) { day in
                        let purchases = filtered.filter { $0.day == day }
                        DayCard(day: data.dayLabel(day),
                                total: "−" + purchases.reduce(0) { $0 + $1.amount }.formatted(.currency(code: "USD"))) {
                            ForEach(purchases) { purchase in
                                NavigationLink {
                                    MintPurchaseDetail(purchase: purchase, month: data.month)
                                } label: {
                                    MintPurchaseRow(purchase: purchase, first: purchase.id == purchases.first?.id)
                                }
                            }
                        }
                    }
                    Color.clear.frame(height: 140)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .overlay(alignment: .bottom) { PaevosTabBar(selection: $tab).padding(.bottom, MintNavToken.inset) }
        .overlay {
            if showFilters {
                MintFilterSheet(isPresented: $showFilters) {
                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Text("Filters").pFont(MintActivityType.sheetTitle, .medium)
                        Spacer()
                        MintSheetCloseButton { showFilters = false }
                    }.padding(.horizontal, 24)
                    VStack(alignment: .leading, spacing: 20) {
                        MintFilterOptions(title: "Account", options: ["All", "Checking", "Savings", "Cards"], selection: $account)
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Category").pFont(MintActivityType.bodySmall, color: P.text2)
                            FlowLayout(spacing: 8) {
                                Button { category = nil; categories = [] } label: {
                                    FilterChip(title: "All", selected: categories.isEmpty && category == nil)
                                }
                                ForEach([BudgetCategory.dining, .groceries, .shopping, .transport, .other]) { value in
                                    Button {
                                        category = nil
                                        if categories.contains(value) { categories.remove(value) }
                                        else { categories.insert(value) }
                                    } label: {
                                        FilterChip(title: value.rawValue, selected: categories.contains(value) || category == value)
                                    }
                                }
                            }
                        }
                        MintFilterOptions(title: "Date", options: ["Last 7 days", "Last 30 days", "This month", "Custom"], selection: $period)
                        if period == "Custom" {
                            DatePicker("From", selection: $customStart, displayedComponents: .date)
                            DatePicker("Through", selection: $customEnd, in: customStart..., displayedComponents: .date)
                        }
                        Button { showFilters = false } label: {
                            PrimaryButton(title: "Show \(filtered.count) purchases")
                        }.padding(.top, 6)
                        Button("Reset") {
                            account = "All"; category = nil; categories = []; period = "This month"
                        }.pFont(MintActivityType.link, .medium, color: P.forest).frame(maxWidth: .infinity)
                    }.padding(.horizontal, 24).padding(.top, 22)
                    Spacer(minLength: 20)
                }
                }
            }
        }
        .onAppear {
            #if DEBUG
            if ProcessInfo.processInfo.arguments.contains("--filters-v5") { showFilters = true }
            #endif
        }
        .buttonStyle(.plain)
    }
}
