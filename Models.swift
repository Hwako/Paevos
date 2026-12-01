import SwiftUI

// MARK: - Core Data Models

struct Bill: Identifiable {
    let id: UUID
    let name: String
    let amount: Decimal
    let dueDate: Date
}

struct FinanceSnapshot {
    let balance: Decimal
    let billsBeforePayday: [Bill]
    let nextPayday: Date
    let buffer: Decimal
    let monthIn: Decimal
    let monthOut: Decimal
    let avgDailySpend90d: Decimal
    let normalSpendByToday: Decimal
    let billsNext14d: Decimal
    let firstName: String
    let insightLine: String
    let spendingByCategory: [SpendingCategory]
}

struct SpendingCategory: Identifiable {
    let id: UUID
    let name: String
    let amount: Decimal
    let color: Color
}

// MARK: - Verdict

enum Verdict: Equatable {
    case waiting
    case fits
    case tight
    case overPace(reason: OverReason)

    enum OverReason: Equatable {
        case lowDaily
        case usesBuffer(Decimal)
        case pastBills

        static func == (lhs: OverReason, rhs: OverReason) -> Bool {
            switch (lhs, rhs) {
            case (.lowDaily, .lowDaily): return true
            case (.usesBuffer(let a), .usesBuffer(let b)): return a == b
            case (.pastBills, .pastBills): return true
            default: return false
            }
        }
    }
}

extension Verdict {
    var ink: Color {
        switch self {
        case .waiting: return .mistInk2
        case .fits: return .fitsInk
        case .tight: return .tightInk
        case .overPace: return .overInk
        }
    }

    var fill: Color {
        switch self {
        case .waiting: return .white.opacity(0.7)
        case .fits: return .fitsFill
        case .tight: return .tightFill
        case .overPace: return .overFill
        }
    }
}

// MARK: - Transaction

struct Transaction: Identifiable {
    let id: String
    let accountId: String
    let date: Date
    let merchantName: String
    let amount: Decimal
    let primaryCategory: String
    let detailedCategory: String
}

// MARK: - Account

enum AccountKind: Equatable {
    case debit
    case credit
    case savings
}

struct Account: Identifiable {
    let id: String
    let institutionName: String
    let name: String
    let lastFour: String
    let balance: Decimal
    let kind: AccountKind
    let creditLimit: Decimal?

    var signedBalance: Decimal {
        kind == .credit ? -abs(balance) : balance
    }
}

// MARK: - Recurring

struct RecurringStream: Identifiable {
    let id = UUID()
    let merchantName: String
    let latestAmount: Decimal
    let frequency: StreamFrequency
    let nextDate: Date
    let amountIncreased: Bool
    let previousAmount: Decimal?
}

enum StreamFrequency: String {
    case weekly   = "Weekly"
    case biweekly = "Every 2 wks"
    case monthly  = "Monthly"
    case annual   = "Yearly"
}

// MARK: - Savings Goal

struct SavingsGoal: Identifiable {
    let id: UUID
    let name: String
    let icon: String
    let targetAmount: Decimal
    let currentAmount: Decimal
    let monthlyContribution: Decimal

    var progress: Double {
        guard targetAmount > 0 else { return 0 }
        return min(1.0, (currentAmount / targetAmount).doubleValue)
    }
}

// MARK: - Debt Account

struct DebtAccount: Identifiable {
    let id: UUID
    let name: String
    let lastFour: String
    let balance: Decimal
    let originalBalance: Decimal
    let monthlyPayment: Decimal
    let interestRate: Double

    var paidOffProgress: Double {
        guard originalBalance > 0 else { return 0 }
        let paid = originalBalance - balance
        return min(1.0, (paid / originalBalance).doubleValue)
    }
}

// MARK: - Calendar helpers

extension Calendar {
    func monthStart(for date: Date) -> Date {
        let c = dateComponents([.year, .month], from: date)
        return self.date(from: c) ?? date
    }
    func monthEnd(for date: Date) -> Date {
        var comps = DateComponents()
        comps.month = 1
        comps.day = -1
        return self.date(byAdding: comps, to: monthStart(for: date)) ?? date
    }
}

// MARK: - Category Color + Icon

extension String {
    var categoryColor: Color {
        switch self {
        case "Housing":       return .periwinkle
        case "Food & drink":  return .rose
        case "Shopping":      return .butter
        case "Transport":     return .aqua
        case "Bills & other": return .mistTrack
        case "Entertainment": return Color(hex: 0xC8A8E0)
        case "Health":        return Color(hex: 0x8FD3A0)
        default:              return .mistTrack
        }
    }

    var categoryIcon: String {
        switch self {
        case "Housing":       return "house.fill"
        case "Food & drink":  return "fork.knife"
        case "Shopping":      return "bag.fill"
        case "Transport":     return "car.fill"
        case "Bills & other": return "bolt.fill"
        case "Entertainment": return "tv.fill"
        case "Health":        return "cross.fill"
        default:              return "creditcard.fill"
        }
    }
}

// MARK: - Score

struct VerdictPolicy {
    var fitsThreshold: Decimal  = 0.20
    var tightThreshold: Decimal = 0.60
}

struct ScorePolicy {
    var runwayTarget: Double  = 20
    var paceBaseline: Double  = 0.85
    var paceRange: Double     = 0.50
    var savingsTarget: Double = 0.20
}

struct ScorePart: Identifiable {
    let id = UUID()
    let label: String
    let value: Double
    let points: Double
    let maxPoints: Double
    let description: String
    let ink: Color
}

struct SnapshotScore {
    let score: Int
    let label: String
    let parts: [ScorePart]
}
