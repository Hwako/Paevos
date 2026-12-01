import SwiftUI

// MARK: - Mock Accounts

extension Array where Element == Account {
    static let mock: [Account] = [
        Account(
            id: "acc1",
            institutionName: "Chase",
            name: "Sapphire Preferred",
            lastFour: "4821",
            balance: 742.30,
            kind: .credit,
            creditLimit: 6_500
        ),
        Account(
            id: "acc2",
            institutionName: "Bank of America",
            name: "Advantage Debit",
            lastFour: "1648",
            balance: 2_150.00,
            kind: .debit,
            creditLimit: nil
        ),
        Account(
            id: "acc3",
            institutionName: "Wells Fargo",
            name: "Active Cash",
            lastFour: "9034",
            balance: 315.40,
            kind: .credit,
            creditLimit: 5_000
        ),
        Account(
            id: "acc4",
            institutionName: "Capital One",
            name: "360 Debit",
            lastFour: "7712",
            balance: 1_420.00,
            kind: .debit,
            creditLimit: nil
        ),
        Account(
            id: "acc5",
            institutionName: "Marcus",
            name: "High-Yield Savings",
            lastFour: "7710",
            balance: 4_280.00,
            kind: .savings,
            creditLimit: nil
        )
    ]
}

// MARK: - Mock Transactions (6 months)

extension Array where Element == Transaction {
    static let mock: [Transaction] = {
        typealias T = (Int, String, Decimal, String, String, String)
        let template: [T] = [
            (1,  "Landlord",      1200.00, "Housing",      "Rent",          "acc1"),
            (3,  "Whole Foods",     87.43, "Food & drink", "Grocery",       "acc1"),
            (4,  "Uber",            18.50, "Transport",    "Rideshare",     "acc1"),
            (6,  "Netflix",         15.49, "Bills & other","Subscription",  "acc1"),
            (7,  "Chipotle",        14.25, "Food & drink", "Restaurant",    "acc1"),
            (8,  "Amazon",          43.20, "Shopping",     "Online retail", "acc1"),
            (9,  "Shell",           52.00, "Transport",    "Gas",           "acc1"),
            (10, "Spotify",         11.99, "Bills & other","Subscription",  "acc1"),
            (11, "Trader Joe's",    62.17, "Food & drink", "Grocery",       "acc1"),
            (12, "Target",          38.94, "Shopping",     "Retail",        "acc2"),
            (13, "Starbucks",        8.75, "Food & drink", "Coffee",        "acc1"),
            (14, "Gym",             29.99, "Bills & other","Subscription",  "acc1"),
            (15, "Electric Bill",   78.00, "Bills & other","Utility",       "acc1"),
            (16, "Lyft",            22.00, "Transport",    "Rideshare",     "acc1"),
            (17, "Domino's",        24.99, "Food & drink", "Restaurant",    "acc1"),
            (18, "H&M",             54.00, "Shopping",     "Clothing",      "acc2"),
            (19, "Whole Foods",     73.11, "Food & drink", "Grocery",       "acc1"),
            (20, "Apple",           14.99, "Bills & other","Subscription",  "acc1"),
            (21, "CVS",             31.50, "Shopping",     "Pharmacy",      "acc1"),
            (22, "Uber Eats",       33.00, "Food & drink", "Delivery",      "acc1"),
            (23, "Phone Bill",      45.00, "Bills & other","Subscription",  "acc1"),
            (24, "Shell",           48.00, "Transport",    "Gas",           "acc1"),
            (25, "Zara",            89.00, "Shopping",     "Clothing",      "acc2"),
            (26, "Sweetgreen",      16.50, "Food & drink", "Restaurant",    "acc1"),
            (27, "Internet",        59.99, "Bills & other","Utility",       "acc1"),
            (28, "Amazon",          27.89, "Shopping",     "Online retail", "acc1"),
        ]

        let cal = Calendar.current
        let today = Date.now
        var txns: [Transaction] = []

        for offset in -5...0 {
            guard let base = cal.date(byAdding: .month, value: offset, to: cal.monthStart(for: today)) else { continue }
            let cutoff = offset == 0 ? cal.component(.day, from: today) : 31
            for (day, merchant, baseAmount, primary, detailed, acct) in template {
                guard day <= cutoff else { continue }
                guard var txDate = cal.date(bySetting: .day, value: day, of: base) else { continue }
                let daysInMonth = cal.range(of: .day, in: .month, for: base)?.count ?? 28
                if day > daysInMonth { continue }
                txDate = cal.date(bySetting: .day, value: Swift.min(day, daysInMonth), of: base) ?? txDate

                let isFixed = ["Landlord","Netflix","Spotify","Gym","Phone Bill","Internet","Electric Bill"].contains(merchant)
                let drift: Decimal = isFixed ? 0 : Decimal(Double(offset + 5) * 2)
                let amount = Swift.max(1, baseAmount + drift)

                txns.append(Transaction(
                    id: "\(offset)-\(day)-\(merchant)",
                    accountId: acct,
                    date: txDate,
                    merchantName: merchant,
                    amount: amount,
                    primaryCategory: primary,
                    detailedCategory: detailed
                ))
            }
        }
        return txns.sorted { $0.date > $1.date }
    }()
}

// MARK: - FinanceSnapshot

extension FinanceSnapshot {
    static let mock: FinanceSnapshot = {
        let cal = Calendar.current
        let today = Date.now
        let payday = cal.date(byAdding: .day, value: 5, to: today)!

        let bills: [Bill] = [
            Bill(id: UUID(), name: "Car insurance", amount: 142.00,
                 dueDate: cal.date(byAdding: .day, value: 2, to: today)!),
            Bill(id: UUID(), name: "Phone",         amount: 45.00,
                 dueDate: cal.date(byAdding: .day, value: 3, to: today)!),
            Bill(id: UUID(), name: "Gym",           amount: 29.99,
                 dueDate: cal.date(byAdding: .day, value: 4, to: today)!),
            Bill(id: UUID(), name: "Music",         amount: 11.99,
                 dueDate: cal.date(byAdding: .day, value: 4, to: today)!)
        ]

        let dayOfMonth  = cal.component(.day, from: today)
        let daysInMonth = cal.range(of: .day, in: .month, for: today)?.count ?? 30
        let normalSpend = Decimal(1968) * Decimal(dayOfMonth) / Decimal(daysInMonth)

        return FinanceSnapshot(
            balance: 742.30,
            billsBeforePayday: bills,
            nextPayday: payday,
            buffer: 100,
            monthIn: 2140,
            monthOut: 1968,
            avgDailySpend90d: 65.60,
            normalSpendByToday: normalSpend,
            billsNext14d: 228.98,
            firstName: "Hamza",
            insightLine: "Car insurance ($142) comes out in 2 days. Around $82 a day keeps you comfortable through payday.",
            spendingByCategory: [
                SpendingCategory(id: UUID(), name: "Housing",        amount: 950,  color: .periwinkle),
                SpendingCategory(id: UUID(), name: "Food & drink",   amount: 412,  color: .rose),
                SpendingCategory(id: UUID(), name: "Shopping",       amount: 214,  color: .butter),
                SpendingCategory(id: UUID(), name: "Transport",      amount: 186,  color: .aqua),
                SpendingCategory(id: UUID(), name: "Bills & other",  amount: 206,  color: .mistTrack)
            ]
        )
    }()
}

// MARK: - Mock Goals

extension Array where Element == SavingsGoal {
    static let mock: [SavingsGoal] = [
        SavingsGoal(id: UUID(), name: "Emergency Fund", icon: "umbrella.fill",
                    targetAmount: 5000, currentAmount: 1850, monthlyContribution: 300),
        SavingsGoal(id: UUID(), name: "Vacation",       icon: "airplane",
                    targetAmount: 2500, currentAmount: 640,  monthlyContribution: 200),
    ]
}

// MARK: - Mock Debts

extension Array where Element == DebtAccount {
    static let mock: [DebtAccount] = [
        DebtAccount(id: UUID(), name: "Chase Sapphire", lastFour: "4821",
                    balance: 742.30, originalBalance: 1_100,
                    monthlyPayment: 250, interestRate: 0.2099),
        DebtAccount(id: UUID(), name: "Car Loan",       lastFour: "9034",
                    balance: 8400, originalBalance: 15000,
                    monthlyPayment: 450, interestRate: 0.0699),
    ]
}
