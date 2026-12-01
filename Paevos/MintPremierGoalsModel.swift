import Foundation
import Observation

struct MintGoal: Identifiable, Codable {
    enum Kind: String, Codable, CaseIterable { case saving, debt }
    var id = UUID().uuidString
    var name: String
    var saved: Int
    var target: Int
    var monthly: Int
    var account: String
    var kind: Kind = .saving
    var referenceCompletion: String?
    var nextDateLabel: String?

    var remaining: Int { max(0, target - saved) }
    var percent: Int { min(100, max(0, Int((Double(saved) / Double(max(1, target)) * 100).rounded()))) }
    var completion: String {
        if remaining == 0 { return "Reached" }
        if let referenceCompletion { return referenceCompletion }
        guard monthly > 0 else { return "Set a monthly amount" }
        let months = remaining / monthly + (remaining % monthly == 0 ? 0 : 1)
        guard let date = Calendar.current.date(byAdding: .month, value: months, to: .now) else { return "Not available" }
        return date.formatted(.dateTime.month(.abbreviated).year())
    }

    static let sample: [MintGoal] = [
        .init(id: "emergency", name: "Emergency fund", saved: 2490, target: 5000, monthly: 120,
              account: "Savings ••8841", referenceCompletion: "Aug 2028", nextDateLabel: "Dec 2"),
        .init(id: "japan", name: "Trip to Japan", saved: 620, target: 1800, monthly: 90,
              account: "Savings ••8841", referenceCompletion: "Dec 2027", nextDateLabel: "Dec 2"),
        .init(id: "card4821", name: "Card ••4821", saved: 120, target: 862, monthly: 250,
              account: "Card ••4821", kind: .debt, nextDateLabel: "Nov 20"),
        .init(id: "card0937", name: "Card ••0937", saved: 66, target: 381, monthly: 180,
              account: "Card ••0937", kind: .debt, nextDateLabel: "Nov 23")
    ]
}

@Observable
final class MintGoalsStore {
    private(set) var goals: [MintGoal]
    private let defaults: UserDefaults?
    private let key = "paevos.mintPremier.sampleGoals.v1"

    init(defaults: UserDefaults? = nil) {
        self.defaults = defaults
        if let data = defaults?.data(forKey: key),
           let saved = try? JSONDecoder().decode([MintGoal].self, from: data) {
            goals = saved
        } else {
            goals = MintGoal.sample
        }
    }

    var saving: [MintGoal] { goals.filter { $0.kind == .saving } }
    var debts: [MintGoal] { goals.filter { $0.kind == .debt } }
    var savedTotal: Int { saving.reduce(0) { $0 + $1.saved } }

    func save(_ goal: MintGoal) {
        guard !goal.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              goal.target > 0, goal.monthly >= 0 else { return }
        if let index = goals.firstIndex(where: { $0.id == goal.id }) { goals[index] = goal }
        else { goals.append(goal) }
        persist()
    }

    func remove(id: String) {
        goals.removeAll { $0.id == id }
        persist()
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(goals) else { return }
        defaults?.set(data, forKey: key)
    }
}
