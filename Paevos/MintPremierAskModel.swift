import Foundation
import Observation

/// Supplied only after a complete account sync and an established spending plan.
/// Nil means we cannot produce account-backed answers yet.
struct MintAskContext {
    let leftThisMonth: Double
    let daysRemaining: Int
    let monthlyPlan: Double
    let goalsAndBuffer: Double
    let nextPayday: Date?
    let source: String
    let activity: MintActivityData

    var safePerDay: Double { leftThisMonth / Double(max(1, daysRemaining)) }
}

struct MintAskAnswer: Codable {
    enum Kind: String, Codable { case easy, shifts, over, insight, unavailable }
    var kind: Kind
    var title: String
    var explanation: String
    var source: String
    var amount: Double?
    var before: Double?
    var after: Double?
    var dailyBefore: Double?
    var dailyAfter: Double?
    var daily: [Double] = []
    var highlightedDay: Int?
    var pace: Double?
    var purchases: [MintActivityData.Purchase] = []
}

struct MintAskExchange: Identifiable, Codable {
    var id = UUID()
    var date = Date()
    let question: String
    let answer: MintAskAnswer
}

struct MintAskPlan: Identifiable, Codable {
    let id: String
    let title: String
    let detail: String
}

@Observable
final class MintAskStore {
    private(set) var exchanges: [MintAskExchange] = []
    private(set) var history: [MintAskExchange] = []
    private(set) var savedPlans: [MintAskPlan] = []
    let context: MintAskContext?
    private let defaults: UserDefaults?

    init(context: MintAskContext? = nil, defaults: UserDefaults? = nil) {
        self.context = context
        self.defaults = defaults
        if let data = defaults?.data(forKey: "paevos.ask.history"),
           let saved = try? JSONDecoder().decode([MintAskExchange].self, from: data) { history = saved }
        if let data = defaults?.data(forKey: "paevos.ask.plans"),
           let plans = try? JSONDecoder().decode([MintAskPlan].self, from: data) {
            savedPlans = plans
        }
    }

    func clearConversation() { exchanges = [] }
    func reopen(_ exchange: MintAskExchange) { exchanges = [exchange] }
    func clearHistory() {
        history = []
        defaults?.removeObject(forKey: "paevos.ask.history")
    }

    func ask(_ question: String, amount: Double? = nil) {
        let question = question.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !question.isEmpty else { return }
        let answer: MintAskAnswer
        if let amount {
            answer = affordability(amount)
        } else if let amount = Self.purchaseAmount(in: question) {
            answer = affordability(amount)
        } else {
            answer = insight(question)
        }
        let exchange = MintAskExchange(question: question, answer: answer)
        exchanges.append(exchange)
        history.insert(exchange, at: 0)
        if let data = try? JSONEncoder().encode(history) { defaults?.set(data, forKey: "paevos.ask.history") }
    }

    func affordability(_ amount: Double) -> MintAskAnswer {
        guard amount.isFinite, amount > 0, amount <= 1_000_000_000 else {
            return unavailable("Enter an amount greater than zero.")
        }
        guard let context, context.daysRemaining > 0 else {
            return unavailable("I need synced account activity and a monthly plan before I can check this purchase.")
        }
        let after = context.leftThisMonth - amount
        let kind: MintAskAnswer.Kind = after < 0 ? .over : amount <= context.safePerDay * 3 ? .easy : .shifts
        let title = kind == .over ? "Not this month" : kind == .easy ? "Yes, easily" : "Yes, but it shifts things"
        let text = kind == .over
            ? "That is \(Self.money(-after)) more than you have left in your plan. Here is how it could still work."
            : "A \(Self.money(amount)) purchase leaves \(Self.money(after)) in your plan, or \(Self.money(after / Double(context.daysRemaining))) a day for the rest of the month."
        return .init(kind: kind, title: title, explanation: text, source: context.source,
                     amount: amount, before: context.leftThisMonth, after: after,
                     dailyBefore: context.safePerDay, dailyAfter: after / Double(context.daysRemaining))
    }

    func options(for answer: MintAskAnswer) -> [MintAskPlan] {
        guard let amount = answer.amount, let context else { return [] }
        var options: [MintAskPlan] = []
        if context.leftThisMonth > 0 {
            let installments = ceil(amount / context.leftThisMonth)
            let months = max(2, Int(min(installments, 1_000_000)))
            options.append(.init(id: "split-\(amount)", title: "Split it over \(months) months",
                                 detail: "Plan \(Self.money(amount / Double(months))) a month. This saves a planning note, not a credit or installment agreement."))
        }
        let shortfall = max(0, amount - context.leftThisMonth)
        if shortfall > 0 && shortfall <= context.goalsAndBuffer {
            options.append(.init(id: "buffer-\(amount)", title: "Use \(Self.money(shortfall)) from Goals and buffer",
                                 detail: "Save this option for review. It would leave \(Self.money(context.goalsAndBuffer - shortfall)) allocated to goals and buffer. Your budget is not changed."))
        }
        if let payday = context.nextPayday {
            options.append(.init(id: "payday-\(amount)", title: "Wait for payday, \(payday.formatted(.dateTime.month(.abbreviated).day()))",
                                 detail: "Save a note to check again after payday. Future affordability is not guaranteed."))
        }
        return options
    }

    func confirm(_ plan: MintAskPlan) {
        if !savedPlans.contains(where: { $0.id == plan.id }) { savedPlans.append(plan) }
        if let data = try? JSONEncoder().encode(savedPlans) { defaults?.set(data, forKey: "paevos.ask.plans") }
    }

    private func insight(_ question: String) -> MintAskAnswer {
        guard let context else {
            return unavailable("I do not have synced account activity to answer that yet. Connect and sync your accounts before checking your spending.")
        }
        let query = question.lowercased()
        let data = context.activity
        if query.contains("grocer") {
            let purchases = data.purchases.filter { $0.category == .groceries }
            let total = purchases.reduce(0) { $0 + $1.amount }
            return .init(kind: .insight, title: "Groceries: \(Self.money(total))",
                         explanation: "Your synced grocery purchases for \(data.month) are listed below.",
                         source: context.source, purchases: purchases)
        }
        if query.contains("why") || query.contains("high") {
            let requestedDay = query.split(whereSeparator: { !$0.isNumber }).compactMap { Int($0) }.first
            guard let day = requestedDay ?? data.daily.enumerated().max(by: { $0.element < $1.element }).map({ $0.offset + 1 }),
                  day > 0, day <= data.daily.count else {
                return unavailable("I do not have transactions for that day.")
            }
            let purchases = data.purchases.filter { $0.day == day }
            return .init(kind: .insight, title: "\(data.month) \(day) was \(Self.money(data.daily[day - 1]))",
                         explanation: "These are the synced purchases behind that day's spending.",
                         source: context.source, daily: data.daily, highlightedDay: day,
                         pace: context.monthlyPlan / Double(max(1, data.daysInMonth)), purchases: purchases)
        }
        if query.contains("weekend"), let average = data.weekendAverage {
            return .init(kind: .insight, title: "\(Self.money(average)) a weekend day",
                         explanation: "This is your average across elapsed weekend days in \(data.month).",
                         source: context.source)
        }
        return unavailable("I cannot answer that from the available data. Try a purchase amount, groceries, or a day in your synced activity.")
    }

    private func unavailable(_ explanation: String) -> MintAskAnswer {
        .init(kind: .unavailable, title: "I cannot answer that yet", explanation: explanation,
              source: context?.source ?? "Source: account activity is not available")
    }

    static func purchaseAmount(in text: String) -> Double? {
        // Require a currency marker or a purchase phrase so a date is never a price.
        let lower = text.lowercased()
        guard lower.contains("$") || lower.contains("afford") || lower.contains("what about") else { return nil }
        let pattern = #"\$\s*([0-9][0-9,]*(?:\.[0-9]{1,2})?)|(?:afford|what about)\s+([0-9][0-9,]*(?:\.[0-9]{1,2})?)"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive),
              let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)) else { return nil }
        for index in 1..<match.numberOfRanges {
            if let range = Range(match.range(at: index), in: text) {
                return Double(text[range].replacingOccurrences(of: ",", with: ""))
            }
        }
        return nil
    }

    static func money(_ value: Double) -> String {
        value.formatted(.currency(code: "USD").precision(.fractionLength(0)))
    }
}
