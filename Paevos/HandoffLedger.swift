import Foundation
import Observation

struct HandoffAccount: Codable, Identifiable {
    var id = UUID()
    var name: String
    var institution: String
    var kind: String
    var balance: Double
    var lastFour: String
    var updated = Date()
}

struct HandoffBill: Codable, Identifiable {
    var id = UUID()
    var name: String
    var amount: Double
    var due: Date
    var paid = false
    /// How often it repeats, e.g. "Monthly".
    var frequency: String? = nil
    /// Last period's amount, used to point out increases.
    var previous: Double? = nil
}

struct HandoffPayoff: Codable, Identifiable {
    var id = UUID()
    var name: String
    var balance: Double
    var original: Double
    var monthly: Double
    var apr: Double
    /// SF Symbol for the debt type (card, car, house).
    var icon: String? = nil
}

struct HandoffBalancePoint: Codable, Identifiable {
    var id = UUID()
    var date: Date
    var amount: Double
}

/// Manual records are explicitly labeled and isolated by the authenticated user.
/// Preview fixtures live only in memory and never alter defaults or cloud records.
@MainActor @Observable
final class HandoffLedger {
    var accounts: [HandoffAccount] = []
    var bills: [HandoffBill] = []
    var payoffs: [HandoffPayoff] = []
    var history: [HandoffBalancePoint] = []
    var transactions: [ManualTransaction] = []
    var message: String?
    private let defaults: UserDefaults
    init(defaults: UserDefaults = .standard) { self.defaults = defaults }
    private var scope = "device"
    private var loaded = false
    private struct Archive: Codable {
        var accounts: [HandoffAccount]
        var bills: [HandoffBill]
        var payoffs: [HandoffPayoff]
        var history: [HandoffBalancePoint]
        var transactions: [ManualTransaction]?
    }

    func load(userID: UUID?) {
        scope = userID?.uuidString ?? "device"
        accounts = []; bills = []; payoffs = []; history = []; transactions = []; message = nil
        loaded = true
        if Handoff.fixtures { loadFixtures(); return }
        guard let data = defaults.data(forKey: "handoffLedger." + scope) else { return }
        do {
            let archive = try JSONDecoder().decode(Archive.self, from: data)
            accounts = archive.accounts; bills = archive.bills
            payoffs = archive.payoffs; history = archive.history; transactions = archive.transactions ?? []
        } catch {
            loaded = false
            message = "Your saved records could not be read. They have been preserved."
        }
    }

    func save() {
        guard loaded, !Handoff.fixtures else { return }
        do {
            let archive = Archive(accounts: accounts, bills: bills, payoffs: payoffs, history: history, transactions: transactions)
            defaults.set(try JSONEncoder().encode(archive), forKey: "handoffLedger." + scope)
        } catch { message = "Your changes could not be saved." }
    }

    func recordBalance() {
        let total = accounts.reduce(0) { $0 + $1.balance }
        if let index = history.firstIndex(where: { Calendar.current.isDateInToday($0.date) }) {
            history[index].amount = total
        } else { history.append(HandoffBalancePoint(date: Date(), amount: total)) }
        save()
    }

    var exportJSON: String {
        let archive = Archive(accounts: accounts, bills: bills, payoffs: payoffs, history: history, transactions: transactions)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return (try? String(data: encoder.encode(archive), encoding: .utf8)) ?? "{}"
    }

    private func loadFixtures() {
        #if DEBUG
        accounts = [
            HandoffAccount(name: "Everyday checking", institution: "Chase", kind: "Checking", balance: 1946.32, lastFour: "4821"),
            HandoffAccount(name: "Emergency savings", institution: "Ally", kind: "Savings", balance: 1840, lastFour: "9306"),
            HandoffAccount(name: "Bills checking", institution: "Ally", kind: "Checking", balance: 900, lastFour: "6158"),
            HandoffAccount(name: "Travel savings", institution: "Capital One", kind: "Savings", balance: 420, lastFour: "2047")
        ]
        let calendar = Calendar.current
        bills = [
            HandoffBill(name: "Car insurance", amount: 142, due: calendar.date(byAdding: .day, value: 1, to: Handoff.now) ?? Handoff.now, frequency: "Monthly", previous: 142),
            HandoffBill(name: "Spotify", amount: 12, due: calendar.date(byAdding: .day, value: 3, to: Handoff.now) ?? Handoff.now, frequency: "Monthly", previous: 12),
            HandoffBill(name: "Internet", amount: 68, due: calendar.date(byAdding: .day, value: 8, to: Handoff.now) ?? Handoff.now, frequency: "Monthly", previous: 62),
            HandoffBill(name: "Phone", amount: 45, due: calendar.date(byAdding: .day, value: 5, to: Handoff.now) ?? Handoff.now, frequency: "Monthly", previous: 45),
            HandoffBill(name: "Electricity", amount: 54, due: calendar.date(byAdding: .day, value: 6, to: Handoff.now) ?? Handoff.now, frequency: "Monthly", previous: 61),
            HandoffBill(name: "Gym", amount: 39, due: calendar.date(byAdding: .day, value: 12, to: Handoff.now) ?? Handoff.now, frequency: "Monthly", previous: 39),
            HandoffBill(name: "Rent", amount: 1480, due: calendar.date(from: calendar.dateComponents([.year, .month], from: Handoff.now)) ?? Handoff.now, paid: true, frequency: "Monthly", previous: 1480)
        ]
        payoffs = [
            HandoffPayoff(name: "Credit card", balance: 2480.5, original: 3600, monthly: 180, apr: 19.99, icon: "creditcard"),
            HandoffPayoff(name: "Car loan", balance: 12640, original: 18000, monthly: 385, apr: 5.4, icon: "car"),
            HandoffPayoff(name: "Mortgage", balance: 214800, original: 250000, monthly: 1450, apr: 4.5, icon: "house")
        ]
        history = [3990, 5740, 5600, 5520, 5500, 5420, 5410, 5350, 5230, 5180, 5150, 5106.32].enumerated().map {
            HandoffBalancePoint(date: calendar.date(byAdding: .day, value: $0.offset - 11, to: Handoff.now) ?? Handoff.now, amount: $0.element)
        }
        #endif
    }
}
