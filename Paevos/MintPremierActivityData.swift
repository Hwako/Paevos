import Foundation

/// The design fixture is separate from live bank data. No sample comparisons are
/// used by the transaction-based initializer.
struct MintActivityData {
    struct Purchase: Identifiable, Hashable, Codable {
        let id: String
        let merchant: String
        let category: BudgetCategory
        let amount: Double
        let day: Int
        var pending = false
        var account = "Card ••4821"
        var glyph: String {
            switch category {
            case .groceries: "cart"
            case .dining: "fork.knife"
            case .shopping: "bag"
            case .transport: "bus"
            default: "ellipsis"
            }
        }
    }

    var year = 2026
    var monthNumber = 11
    var month = "November"
    var day = 12
    var daysInMonth = 30
    var daily: [Double] = []
    var history: [Double] = []
    var monthLabels = ["Jun", "Jul", "Aug", "Sep", "Oct", "Nov"]
    var categorySpend: [BudgetCategory: Double] = [:]
    var usual: [BudgetCategory: Double] = [:]
    var purchases: [Purchase] = []
    var weekdayAverage: Double?
    var weekendAverage: Double?
    var isDesignFixture = false

    func dayLabel(_ day: Int) -> String {
        let date = Calendar.current.date(from: DateComponents(year: year, month: monthNumber, day: day))
        return date?.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()) ?? "\(month) \(day)"
    }

    var spent: Double { categorySpend.values.reduce(0, +) }
    var dailyAverage: Double { spent / Double(max(day, 1)) }
    var projection: Double { dailyAverage * Double(daysInMonth) }
    nonisolated static func money(_ value: Double) -> String {
        value.formatted(.currency(code: "USD").precision(.fractionLength(0)))
    }

    /// Build insights from purchases already classified by the data layer.
    /// The caller excludes bills/transfers and supplies the earliest fully synced
    /// history date, so a partial sync cannot produce a misleading usual figure.
    static func fromTransactions(
        _ transactions: [Transaction],
        asOf date: Date,
        historyStart: Date,
        categoryFor: (Transaction) -> BudgetCategory?
    ) -> MintActivityData {
        let calendar = Calendar.current
        let monthStart = calendar.dateInterval(of: .month, for: date)?.start ?? date
        let elapsed = calendar.component(.day, from: date)
        let count = calendar.range(of: .day, in: .month, for: date)?.count ?? 30
        let classified = transactions.compactMap { transaction -> (Transaction, BudgetCategory)? in
            guard transaction.amount > 0, let category = categoryFor(transaction), category != .goals else { return nil }
            return (transaction, category)
        }
        var result = MintActivityData()
        result.year = calendar.component(.year, from: date)
        result.monthNumber = calendar.component(.month, from: date)
        result.month = date.formatted(.dateTime.month(.wide))
        result.day = elapsed
        result.daysInMonth = count
        result.daily = Array(repeating: 0, count: elapsed)
        let current = classified.filter { $0.0.date >= monthStart && $0.0.date <= date }
        for (transaction, category) in current {
            let amount = NSDecimalNumber(decimal: transaction.amount).doubleValue
            let day = calendar.component(.day, from: transaction.date)
            result.daily[day - 1] += amount
            result.categorySpend[category, default: 0] += amount
            result.purchases.append(.init(id: transaction.id, merchant: transaction.merchantName, category: category,
                                          amount: amount, day: day, account: transaction.accountId))
        }
        result.purchases.sort { $0.day > $1.day }
        var fullMonths: [Date] = []
        result.monthLabels = []
        for offset in -5...0 {
            guard let start = calendar.date(byAdding: .month, value: offset, to: monthStart) else { continue }
            result.monthLabels.append(start.formatted(.dateTime.month(.abbreviated)))
            if offset < 0 {
                let end = calendar.date(byAdding: .month, value: 1, to: start) ?? monthStart
                result.history.append(classified.filter { $0.0.date >= start && $0.0.date < end }
                    .reduce(0) { $0 + NSDecimalNumber(decimal: $1.0.amount).doubleValue })
                if offset >= -3 && start >= historyStart { fullMonths.append(start) }
            }
        }
        if fullMonths.count >= 2 {
            for category in BudgetCategory.allCases where category != .goals {
                let totals = fullMonths.map { start in
                    let end = calendar.date(byAdding: .month, value: 1, to: start) ?? monthStart
                    return classified.filter {
                        $0.1 == category && $0.0.date >= start && $0.0.date < end &&
                        calendar.component(.day, from: $0.0.date) <= elapsed
                    }.reduce(0.0) { $0 + NSDecimalNumber(decimal: $1.0.amount).doubleValue }
                }
                result.usual[category] = totals.reduce(0, +) / Double(totals.count)
            }
        }
        var weekdays = 0, weekends = 0
        var weekdaySpend = 0.0, weekendSpend = 0.0
        for index in 0..<elapsed {
            guard let day = calendar.date(byAdding: .day, value: index, to: monthStart) else { continue }
            if calendar.isDateInWeekend(day) { weekends += 1; weekendSpend += result.daily[index] }
            else { weekdays += 1; weekdaySpend += result.daily[index] }
        }
        if weekdays > 0 { result.weekdayAverage = weekdaySpend / Double(weekdays) }
        if weekends > 0 { result.weekendAverage = weekendSpend / Double(weekends) }
        return result
    }

    /// Supplied November values, used only by the existing sample app and previews.
    static let designFixture = MintActivityData(
        daily: [38, 12, 64, 20, 76, 6, 52, 164, 22, 82, 18, 50],
        history: [1455, 1386, 1318, 1402, 1300],
        categorySpend: [.groceries: 238, .dining: 126, .shopping: 112, .transport: 46, .other: 82],
        usual: [.groceries: 202, .dining: 152, .shopping: 128, .transport: 58, .other: 96],
        purchases: [
            .init(id: "starbucks", merchant: "Starbucks", category: .dining, amount: 12, day: 12, pending: true),
            .init(id: "ralphs", merchant: "Ralphs", category: .groceries, amount: 38.20, day: 12),
            .init(id: "chipotle", merchant: "Chipotle", category: .dining, amount: 18.40, day: 11),
            .init(id: "wholefoods", merchant: "Whole Foods", category: .groceries, amount: 76.10, day: 10),
            .init(id: "metro", merchant: "Metro", category: .transport, amount: 6, day: 10),
            .init(id: "target", merchant: "Target", category: .shopping, amount: 21.60, day: 9)
        ],
        weekdayAverage: 39, weekendAverage: 85, isDesignFixture: true
    )
}
