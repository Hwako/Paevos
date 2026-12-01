import Foundation

enum Engine {

    // MARK: - Safe To Spend

    static func safeToSpend(snapshot: FinanceSnapshot) -> Decimal {
        let bills = snapshot.billsBeforePayday.reduce(Decimal(0)) { $0 + $1.amount }
        return max(0, snapshot.balance - bills - snapshot.buffer)
    }

    static func daysToPayday(snapshot: FinanceSnapshot, from date: Date = .now) -> Int {
        let cal = Calendar.current
        let days = cal.dateComponents(
            [.day],
            from: cal.startOfDay(for: date),
            to: cal.startOfDay(for: snapshot.nextPayday)
        ).day ?? 1
        return max(1, days)
    }

    static func perDay(snapshot: FinanceSnapshot, from date: Date = .now) -> Decimal {
        let safe = safeToSpend(snapshot: snapshot)
        let days = Decimal(daysToPayday(snapshot: snapshot, from: date))
        return safe / days
    }

    static func monthlySurplus(snapshot: FinanceSnapshot) -> Decimal {
        max(0, snapshot.monthIn - snapshot.monthOut)
    }

    // MARK: - Check Verdict

    static func checkVerdict(
        amount: Decimal,
        snapshot: FinanceSnapshot,
        policy: VerdictPolicy = VerdictPolicy(),
        from date: Date = .now
    ) -> Verdict {
        guard amount > 0 else { return .waiting }
        let safe = safeToSpend(snapshot: snapshot)
        if amount <= safe * policy.fitsThreshold { return .fits }
        if amount <= safe * policy.tightThreshold { return .tight }
        if amount <= safe { return .overPace(reason: .lowDaily) }
        if amount <= safe + snapshot.buffer { return .overPace(reason: .usesBuffer(amount - safe)) }
        return .overPace(reason: .pastBills)
    }

    // MARK: - Template Sentence

    static func verdictSentence(
        verdict: Verdict,
        amount: Decimal,
        snapshot: FinanceSnapshot,
        from date: Date = .now
    ) -> String {
        let safe = safeToSpend(snapshot: snapshot)
        let days = Decimal(daysToPayday(snapshot: snapshot, from: date))
        let newPerDay = max(0, safe - amount) / days
        let pd = perDay(snapshot: snapshot, from: date)
        let weekday = paydayWeekday(snapshot: snapshot)
        let buffer = snapshot.buffer

        let fmt = NumberFormatter()
        fmt.numberStyle = .currency
        fmt.maximumFractionDigits = 0
        fmt.minimumFractionDigits = 0

        func money(_ d: Decimal) -> String {
            fmt.string(from: d as NSDecimalNumber) ?? "$\(d)"
        }

        switch verdict {
        case .waiting:
            return "Type an amount or scan a price tag."
        case .fits:
            return "Leaves \(money(newPerDay)) a day through \(weekday). Still on pace."
        case .tight:
            return "Leaves \(money(newPerDay)) a day through \(weekday), down from \(money(pd))."
        case .overPace(let reason):
            switch reason {
            case .lowDaily:
                return "Leaves only \(money(newPerDay)) a day until your paycheck lands \(weekday)."
            case .usesBuffer(let x):
                return "Uses \(money(x)) of your \(money(buffer)) buffer before payday."
            case .pastBills:
                return "Runs past your upcoming bills and buffer before \(weekday)."
            }
        }
    }

    static func paydayWeekday(snapshot: FinanceSnapshot) -> String {
        let fmt = DateFormatter()
        fmt.dateFormat = "EEEE"
        return fmt.string(from: snapshot.nextPayday)
    }

    // MARK: - Snapshot Score

    static func snapshotScore(
        snapshot: FinanceSnapshot,
        policy: ScorePolicy = ScorePolicy()
    ) -> SnapshotScore {
        let balance   = snapshot.balance.doubleValue
        let avgDaily  = snapshot.avgDailySpend90d.doubleValue
        let monthOut  = snapshot.monthOut.doubleValue
        let normal    = snapshot.normalSpendByToday.doubleValue
        let bills14   = snapshot.billsNext14d.doubleValue
        let monthIn   = snapshot.monthIn.doubleValue

        let runwayDays = avgDaily > 0 ? balance / avgDaily : 0
        let runwayPts  = 25 * clamp(runwayDays / policy.runwayTarget, lo: 0, hi: 1)

        let paceRatio = normal > 0 ? monthOut / normal : 1
        let pacePts   = 25 * clamp(1 - (paceRatio - policy.paceBaseline) / policy.paceRange, lo: 0, hi: 1)

        let billsRatio = balance > 0 ? bills14 / balance : 1
        let billsPts   = 25 * clamp(1 - billsRatio, lo: 0, hi: 1)

        let savingsRate = monthIn > 0 ? (monthIn - monthOut) / monthIn : 0
        let savingsPts  = 25 * clamp(savingsRate / policy.savingsTarget, lo: 0, hi: 1)

        let total = Int((runwayPts + pacePts + billsPts + savingsPts).rounded())

        let parts: [ScorePart] = [
            ScorePart(label: "Runway",
                      value: runwayDays,
                      points: runwayPts, maxPoints: 25,
                      description: "\(Int(runwayDays)) days of spending covered",
                      ink: .runwayInk),
            ScorePart(label: "Pace",
                      value: paceRatio,
                      points: pacePts, maxPoints: 25,
                      description: "Spending vs. your normal pace",
                      ink: .paceInk),
            ScorePart(label: "Bills ahead",
                      value: billsRatio,
                      points: billsPts, maxPoints: 25,
                      description: "Upcoming bills vs. balance",
                      ink: .billsInk),
            ScorePart(label: "Savings rate",
                      value: savingsRate,
                      points: savingsPts, maxPoints: 25,
                      description: "\(Int(savingsRate * 100))% of income saved",
                      ink: .savingsInk)
        ]

        let label: String
        switch total {
        case 80...: label = "Strong"
        case 60..<80: label = "Steady"
        case 40..<60: label = "Stretched"
        default: label = "Tight"
        }

        return SnapshotScore(score: total, label: label, parts: parts)
    }

    // MARK: - Goals

    static func monthsToGoal(_ goal: SavingsGoal) -> Int {
        let remaining = goal.targetAmount - goal.currentAmount
        guard remaining > 0, goal.monthlyContribution > 0 else { return 0 }
        return Int(ceil(remaining.doubleValue / goal.monthlyContribution.doubleValue))
    }

    static func goalProjectedDate(_ goal: SavingsGoal) -> Date {
        let months = monthsToGoal(goal)
        guard months > 0 else { return .now }
        return Calendar.current.date(byAdding: .month, value: months, to: .now) ?? .now
    }

    // MARK: - Debt

    static func debtMonthsToPayoff(_ debt: DebtAccount) -> Int {
        guard debt.balance > 0, debt.monthlyPayment > 0 else { return 0 }
        return Int(ceil(debt.balance.doubleValue / debt.monthlyPayment.doubleValue))
    }

    static func debtPayoffDate(_ debt: DebtAccount) -> Date {
        let months = debtMonthsToPayoff(debt)
        guard months > 0 else { return .now }
        return Calendar.current.date(byAdding: .month, value: months, to: .now) ?? .now
    }

    // MARK: - Helpers

    static func clamp(_ value: Double, lo: Double, hi: Double) -> Double {
        Swift.min(Swift.max(value, lo), hi)
    }
}
