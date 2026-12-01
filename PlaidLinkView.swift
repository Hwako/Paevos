import LinkKit
import SwiftUI

struct PlaidConnectionView: View {
    @SwiftUI.Environment(\.dismiss) private var dismiss
    let onAccountsSynced: ([Account]) -> Void

    @State private var linkSession: PlaidLinkSession?
    @State private var isPresentingLink = false
    @State private var status: ConnectionStatus = .loading
    @State private var isExchangingToken = false

    private let service = PlaidSandboxService()

    var body: some View {
        NavigationStack {
            ZStack {
                MistBackground()

                VStack(spacing: 22) {
                    Image(systemName: "building.columns.fill")
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundStyle(Color.mistAccent)
                        .frame(width: 70, height: 70)
                        .background(Color.mistAccent.opacity(0.13), in: Circle())

                    VStack(spacing: 8) {
                        Text("Connect your bank")
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(Color.mistInk)
                        Text(status.detail)
                            .font(.subheadline)
                            .foregroundStyle(Color.mistInk3)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    if isExchangingToken || status == .loading {
                        ProgressView()
                            .tint(Color.mistAccent)
                    }

                    Button {
                        isPresentingLink = true
                    } label: {
                        Text("Choose a bank")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.glassProminent)
                    .tint(Color.mistAccent)
                    .disabled(linkSession == nil || isExchangingToken)
                    .accessibilityHint("Opens Plaid's secure bank connection flow")

                    Text("Paevos never sees your bank password.")
                        .font(.caption)
                        .foregroundStyle(Color.mistInk3)
                }
                .padding(24)
            }
            .navigationTitle("Bank connection")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done", action: dismiss.callAsFunction)
                }
            }
        }
        .task {
            await prepareLink()
        }
        .sheet(isPresented: $isPresentingLink) {
            if let linkSession {
                linkSession.sheet()
            }
        }
    }

    @MainActor
    private func prepareLink() async {
        status = .loading

        do {
            let linkToken = try await service.createLinkToken()
            let configuration = LinkTokenConfiguration(
                token: linkToken,
                onSuccess: { success in
                    isPresentingLink = false
                    Task { @MainActor in
                        await exchange(
                            publicToken: success.publicToken,
                            institutionName: success.metadata.institution.name
                        )
                    }
                },
                onExit: { exit in
                    isPresentingLink = false
                    if let error = exit.error {
                        status = .error(error.displayMessage ?? "The bank connection could not be started.")
                    }
                },
                onEvent: { _ in },
                onLoad: {
                    status = .ready
                }
            )
            linkSession = try Plaid.createPlaidLinkSession(configuration: configuration)
        } catch {
            status = .error(error.localizedDescription)
        }
    }

    @MainActor
    private func exchange(publicToken: String, institutionName: String) async {
        isExchangingToken = true
        defer { isExchangingToken = false }

        do {
            _ = try await service.exchange(
                publicToken: publicToken,
                institutionName: institutionName
            )
            let accounts = try await service.accounts()
            onAccountsSynced(accounts)
            status = .connected
        } catch {
            status = .error(error.localizedDescription)
        }
    }
}

private enum ConnectionStatus: Equatable {
    case loading
    case ready
    case connected
    case error(String)

    var detail: String {
        switch self {
        case .loading:
            "Preparing a secure Sandbox connection."
        case .ready:
            "Choose a Sandbox institution to bring your balances and activity into Paevos."
        case .connected:
            "Your Sandbox account is connected. Syncing your data is the next step."
        case .error(let message):
            message
        }
    }
}

private struct PlaidSandboxService {
    private let baseURL = URL(string: "http://127.0.0.1:8080")!

    func createLinkToken() async throws -> String {
        let response: LinkTokenResponse = try await request(
            path: "/v1/plaid/link-token",
            body: LinkTokenRequest(userId: "paevos-sandbox-user")
        )
        return response.linkToken
    }

    func exchange(publicToken: String, institutionName: String) async throws -> String {
        let response: ExchangeResponse = try await request(
            path: "/v1/plaid/exchange",
            body: ExchangeRequest(
                publicToken: publicToken,
                institutionName: institutionName,
                userId: "paevos-sandbox-user"
            )
        )
        return response.itemId
    }

    func accounts() async throws -> [Account] {
        let response: AccountsResponse = try await request(
            path: "/v1/plaid/accounts",
            body: LinkTokenRequest(userId: "paevos-sandbox-user")
        )
        return response.accounts.map { Account($0) }
    }

    private func request<Request: Encodable, Response: Decodable>(
        path: String,
        body: Request
    ) async throws -> Response {
        var request = URLRequest(url: baseURL.appending(path: path))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw PlaidSandboxError.invalidResponse
        }

        if !(200..<300).contains(httpResponse.statusCode) {
            let error = try? JSONDecoder().decode(ServerError.self, from: data)
            throw PlaidSandboxError.server(error?.error ?? "The Sandbox server returned an error.")
        }

        return try JSONDecoder().decode(Response.self, from: data)
    }
}

private struct LinkTokenRequest: Encodable {
    let userId: String
}

private struct LinkTokenResponse: Decodable {
    let linkToken: String
}

private struct ExchangeRequest: Encodable {
    let publicToken: String
    let institutionName: String
    let userId: String
}

private struct ExchangeResponse: Decodable {
    let itemId: String
}

private struct AccountsResponse: Decodable {
    let accounts: [PlaidAccount]
}

private struct PlaidAccount: Decodable {
    let id: String
    let institutionName: String
    let name: String
    let mask: String
    let type: String
    let subtype: String
    let current: Double
    let available: Double
    let creditLimit: Double?
}

private extension Account {
    init(_ account: PlaidAccount) {
        let kind: AccountKind
        if account.type == "credit" {
            kind = .credit
        } else if account.subtype == "savings" {
            kind = .savings
        } else {
            kind = .debit
        }

        self.init(
            id: account.id,
            institutionName: account.institutionName,
            name: account.name,
            lastFour: account.mask,
            balance: Decimal(kind == .credit ? abs(account.current) : account.available),
            kind: kind,
            creditLimit: account.creditLimit.map { Decimal($0) }
        )
    }
}

private struct ServerError: Decodable {
    let error: String
}

private enum PlaidSandboxError: LocalizedError {
    case invalidResponse
    case server(String)

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            "Paevos could not reach the local Sandbox server."
        case .server(let message):
            message
        }
    }
}

#Preview {
    PlaidConnectionView(onAccountsSynced: { _ in })
}
