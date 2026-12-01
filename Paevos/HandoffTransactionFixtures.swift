import Foundation

enum HandoffTransactionFixtures {
    static var items: [ManualTransaction] {
        #if DEBUG
        let calendar = Calendar.current
        let start = calendar.date(from: calendar.dateComponents([.year, .month], from: Handoff.now)) ?? Handoff.now
        let rows: [(String, String, Int64, Int)] = [
            ("Starbucks", "Dining & coffee", 1200, 12),
            ("Metro pass", "Transport", 4600, 12), ("Blue Bottle", "Dining & coffee", 400, 12),
            ("Sweetgreen", "Dining & coffee", 1800, 11), ("Whole Foods", "Groceries", 8200, 10),
            ("Uber", "Transport", 2200, 9), ("Ralphs", "Groceries", 3820, 8),
            ("Target", "Groceries", 3580, 8), ("Bavel", "Dining & coffee", 9000, 8),
            ("Jon & Vinny’s", "Dining & coffee", 5200, 7), ("Dayglow", "Dining & coffee", 600, 6),
            ("Whole Foods", "Groceries", 7600, 5), ("Uber", "Transport", 2000, 4),
            ("Trader Joe’s", "Groceries", 6400, 3), ("Gjusta", "Dining & coffee", 1200, 2),
            ("Shell", "Transport", 3800, 1)
        ]
        return rows.enumerated().map { index, row in
            // Stable fixture identity keeps selection and row state intact across redraws.
            let id = UUID(uuidString: String(format: "00000000-0000-0000-0000-%012d", index + 1)) ?? UUID()
            return ManualTransaction(id: id, name: row.0, amountCents: row.2, category: row.1, date: calendar.date(byAdding: .day, value: row.3 - 1, to: start) ?? start,
                                     pending: index == 0 ? true : nil, needsReview: (1...3).contains(index) ? true : nil)
        }
        #else
        []
        #endif
    }
}
