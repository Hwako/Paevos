import Foundation
import Combine
import Supabase

/// Holds only the signed-in user's cloud data. Device-local entries are not imported automatically.
@MainActor
final class PaevosCloudStore: ObservableObject {
    @Published private(set) var userID: UUID?
    @Published private(set) var goals: [BackendGoal] = []
    @Published private(set) var budgets: [BackendBudgetCategory] = []
    @Published private(set) var isBusy = false
    @Published var message: String?

    private let client: SupabaseClient

    init() {
        let url = URL(string: Bundle.main.object(forInfoDictionaryKey: "SupabaseURL") as! String)!
        let key = Bundle.main.object(forInfoDictionaryKey: "SupabasePublishableKey") as! String
        client = SupabaseClient(supabaseURL: url, supabaseKey: key)
    }

    func restore() async {
        guard let session = try? await client.auth.session else { clear(); return }
        userID = session.user.id
        await refresh()
    }

    func signIn(email: String, password: String) async {
        isBusy = true; defer { isBusy = false }
        do {
            let session = try await client.auth.signIn(email: email, password: password)
            userID = session.user.id
            message = nil
            await refresh()
        } catch { message = error.localizedDescription }
    }

    func signUp(email: String, password: String) async {
        isBusy = true; defer { isBusy = false }
        do {
            let response = try await client.auth.signUp(email: email, password: password)
            if let session = response.session {
                userID = session.user.id
                message = nil
                await refresh()
            } else {
                message = "Check your email to confirm your account, then sign in."
            }
        } catch { message = error.localizedDescription }
    }

    func signOut() async {
        do { try await client.auth.signOut(); clear(); message = nil }
        catch { message = error.localizedDescription }
    }

    func refresh() async {
        guard let expectedUserID = userID else { return }
        do {
            let backend = try SupabaseBackend()
            let token = try await client.auth.session.accessToken
            async let fetchedGoals = backend.goals(accessToken: token)
            async let fetchedBudgets = backend.budgetCategories(accessToken: token)
            let result = try await (fetchedGoals, fetchedBudgets)
            guard userID == expectedUserID else { return }
            goals = result.0; budgets = result.1
        } catch { message = "Couldn't load your saved plans. \(error.localizedDescription)" }
    }

    func addGoal(name: String, cents: Int64) async throws {
        guard userID != nil else { throw SupabaseBackend.BackendError.missingAuthentication }
        isBusy = true; message = nil; defer { isBusy = false }
        struct NewGoal: Encodable { let name: String; let target_cents: Int64 }
        _ = try await client.from("savings_goals").insert(NewGoal(name: name, target_cents: cents)).execute()
        await refresh()
    }

    func addBudget(name: String, cents: Int64) async throws {
        guard userID != nil else { throw SupabaseBackend.BackendError.missingAuthentication }
        isBusy = true; message = nil; defer { isBusy = false }
        struct NewBudget: Encodable { let name: String; let monthly_limit_cents: Int64 }
        _ = try await client.from("budget_categories").insert(NewBudget(name: name, monthly_limit_cents: cents)).execute()
        await refresh()
    }

    func updateGoal(id: UUID, name: String, target: Int64, saved: Int64) async throws {
        guard userID != nil else { throw SupabaseBackend.BackendError.missingAuthentication }
        struct Update: Encodable { let name: String; let target_cents: Int64; let saved_cents: Int64 }
        try await client.from("savings_goals").update(Update(name: name, target_cents: target, saved_cents: saved)).eq("id", value: id.uuidString).execute()
        await refresh()
    }

    func deleteGoal(id: UUID) async throws {
        guard userID != nil else { throw SupabaseBackend.BackendError.missingAuthentication }
        try await client.from("savings_goals").delete().eq("id", value: id.uuidString).execute()
        await refresh()
    }

    func updateBudget(id: UUID, cents: Int64) async throws {
        guard userID != nil else { throw SupabaseBackend.BackendError.missingAuthentication }
        struct Update: Encodable { let monthly_limit_cents: Int64 }
        try await client.from("budget_categories").update(Update(monthly_limit_cents: cents)).eq("id", value: id.uuidString).execute()
        await refresh()
    }

    private func clear() { userID = nil; goals = []; budgets = [] }
}
