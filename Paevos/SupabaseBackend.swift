import Foundation

/// Public project configuration. Never place a Supabase secret or service-role key in the app.
struct SupabaseBackend {
    enum BackendError: Error {
        case missingConfiguration
        case missingAuthentication
        case invalidResponse
        case server(status: Int)
    }

    private let baseURL: URL
    private let publishableKey: String
    private let session: URLSession

    init(bundle: Bundle = .main, session: URLSession = .shared) throws {
        guard let urlString = bundle.object(forInfoDictionaryKey: "SupabaseURL") as? String,
              let url = URL(string: urlString), url.scheme == "https",
              let key = bundle.object(forInfoDictionaryKey: "SupabasePublishableKey") as? String,
              !key.isEmpty else { throw BackendError.missingConfiguration }
        self.baseURL = url
        self.publishableKey = key
        self.session = session
    }

    /// Checks the public Auth endpoint. This does not authenticate a user or test database access.
    func checkConnection() async throws {
        var request = URLRequest(url: baseURL.appendingPathComponent("auth/v1/settings"))
        request.setValue(publishableKey, forHTTPHeaderField: "apikey")
        let (_, response) = try await session.data(for: request)
        guard let response = response as? HTTPURLResponse else { throw BackendError.invalidResponse }
        guard (200..<300).contains(response.statusCode) else { throw BackendError.server(status: response.statusCode) }
    }
}

// Database records use cents so stored amounts don't depend on floating-point arithmetic.
struct BackendGoal: Codable, Identifiable {
    let id: UUID
    let name: String
    let targetCents: Int64
    let savedCents: Int64
    let monthlyCents: Int64
    let icon: String?

    enum CodingKeys: String, CodingKey {
        case id, name, icon
        case targetCents = "target_cents"
        case savedCents = "saved_cents"
        case monthlyCents = "monthly_cents"
    }
}

struct BackendBudgetCategory: Codable, Identifiable {
    let id: UUID
    let name: String
    let monthlyLimitCents: Int64

    enum CodingKeys: String, CodingKey {
        case id, name
        case monthlyLimitCents = "monthly_limit_cents"
    }
}

extension SupabaseBackend {
    /// The access token must come from an authenticated Supabase session, not the publishable key.
    func goals(accessToken: String) async throws -> [BackendGoal] {
        try await readRows("savings_goals", accessToken: accessToken)
    }

    func budgetCategories(accessToken: String) async throws -> [BackendBudgetCategory] {
        try await readRows("budget_categories", accessToken: accessToken)
    }

    private func readRows<T: Decodable>(_ table: String, accessToken: String) async throws -> [T] {
        guard !accessToken.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw BackendError.missingAuthentication
        }
        var components = URLComponents(url: baseURL.appendingPathComponent("rest/v1/\(table)"), resolvingAgainstBaseURL: false)
        components?.queryItems = [URLQueryItem(name: "select", value: "*")]
        guard let url = components?.url else { throw BackendError.invalidResponse }
        var request = URLRequest(url: url)
        request.setValue(publishableKey, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        let (data, response) = try await session.data(for: request)
        guard let response = response as? HTTPURLResponse else { throw BackendError.invalidResponse }
        guard (200..<300).contains(response.statusCode) else { throw BackendError.server(status: response.statusCode) }
        return try JSONDecoder().decode([T].self, from: data)
    }
}
