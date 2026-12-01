import SwiftUI
import LocalAuthentication
import UserNotifications

struct FinalConnectedAccount: Identifiable, Codable {
    let id: String
    let name: String
    let institution: String
    let mask: String
}

struct FinalSettingsView: View {
    @AppStorage("paevos.billReminders") private var billReminders = false
    @AppStorage("paevos.weeklySummary") private var weeklySummary = false
    @AppStorage("paevos.faceID") private var faceID = false
    @AppStorage("hasCompletedOnboarding") private var onboarded = false
    @AppStorage("paevos.connectedAccounts") private var accountData = Data()
    @State private var connecting = false
    @State private var accountsVisible = false
    @State private var error: String?
    @State private var signOut = false
    @Environment(\.dismiss) private var dismiss

    private var accounts: [FinalConnectedAccount] {
        (try? JSONDecoder().decode([FinalConnectedAccount].self, from: accountData)) ?? []
    }

    var body: some View {
        NavigationStack {
            PaevosPage {
                ScrollView {
                    VStack(alignment: .leading, spacing: 30) {
                        group("CONNECTIONS") {
                            Button { accountsVisible = true } label: {
                                settingsRow("Connected accounts", symbol: "creditcard", tint: V10.mint, value: String(accounts.count))
                            }
                            Divider()
                            Button { connecting = true } label: { settingsRow("Add an account", symbol: "plus", tint: V10.sky) }
                        }
                        group("REMINDERS") {
                            settingsToggle("Bill reminders", symbol: "bell", tint: V10.sky,
                                           value: Binding(get: { billReminders }, set: { enabled in
                                Task { await reminders(enabled, weekly: false) }
                            }))
                            Divider()
                            settingsToggle("Weekly summary", symbol: "chart.bar", tint: V10.peach,
                                           value: Binding(get: { weeklySummary }, set: { enabled in
                                Task { await reminders(enabled, weekly: true) }
                            }))
                        }
                        group("SECURITY") {
                            settingsToggle("Face ID", symbol: "shield", tint: V10.mint,
                                           value: Binding(get: { faceID }, set: { enabled in
                                Task { await biometrics(enabled) }
                            }))
                        }
                        VStack(spacing: 12) {
                            Text("Paevos reads your accounts but never moves money.")
                            Text("Version " + (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"))
                        }
                        .pFont(V10.caption, color: P.text2).multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity).padding(.top, 10)
                        Button("Sign out") { signOut = true }
                            .pFont(V10.body, .medium, color: P.destructive).frame(maxWidth: .infinity)
                    }.padding(24)
                }
            }
            .safeAreaInset(edge: .top, spacing: 0) { FinalPushHeader("Settings") }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: $accountsVisible) {
                PaevosPage {
                    ScrollView {
                        FinalCard {
                            VStack(alignment: .leading, spacing: 18) {
                                if accounts.isEmpty { Text("No connected accounts yet.").pFont(V10.body, color: P.text2) }
                                ForEach(accounts) { account in
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(account.name + " ••" + account.mask).pFont(V10.body, .medium)
                                        Text(account.institution).pFont(V10.caption, color: P.text2)
                                    }
                                }
                            }
                        }.padding(V10.inset)
                    }
                }
                .safeAreaInset(edge: .top, spacing: 0) { FinalPushHeader("Connected accounts") }
                .toolbar(.hidden, for: .navigationBar)
            }
            .sheet(isPresented: $connecting) {
                PlaidConnectionView { synced in
                    var merged = Dictionary(uniqueKeysWithValues: accounts.map { ($0.id, $0) })
                    for account in synced {
                        merged[account.id] = .init(id: account.id, name: account.name, institution: account.institutionName, mask: account.lastFour)
                    }
                    if let data = try? JSONEncoder().encode(Array(merged.values).sorted { $0.name < $1.name }) { accountData = data }
                }
            }
            .alert("Settings", isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } })) {
                Button("OK") { error = nil }
            } message: { Text(error ?? "") }
            .confirmationDialog("Sign out of Paevos?", isPresented: $signOut, titleVisibility: .visible) {
                Button("Sign out", role: .destructive) {
                    faceID = false
                    onboarded = false
                    dismiss()
                }
            }
        }.buttonStyle(.plain)
    }

    private func group<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).pFont(V10.caption, .medium, color: P.text2).padding(.leading, 6)
            FinalCard(padding: 18) { VStack(spacing: 0, content: content) }
        }
    }

    private func settingsRow(_ title: String, symbol: String, tint: Color, value: String = "") -> some View {
        HStack(spacing: 14) {
            icon(symbol, tint: tint)
            Text(title).pFont(V10.body)
            Spacer()
            Text(value).pFont(V10.label, color: P.text2)
            Image(systemName: "chevron.right").foregroundStyle(P.text2)
        }.padding(.vertical, 12)
    }

    private func settingsToggle(_ title: String, symbol: String, tint: Color, value: Binding<Bool>) -> some View {
        Toggle(isOn: value) {
            HStack(spacing: 14) {
                icon(symbol, tint: tint)
                Text(title).pFont(V10.body)
            }
        }.tint(P.mintCoin).padding(.vertical, 12)
    }

    private func icon(_ symbol: String, tint: Color) -> some View {
        Image(systemName: symbol).font(.system(size: 20)).foregroundStyle(P.forest)
            .frame(width: 34, height: 34).background(tint, in: RoundedRectangle(cornerRadius: 10))
    }

    private func biometrics(_ enabled: Bool) async {
        let context = LAContext()
        var issue: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &issue) else {
            error = issue?.localizedDescription ?? "Biometric authentication is unavailable."
            return
        }
        do {
            if try await context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "Change Paevos app lock") {
                faceID = enabled
            }
        } catch { self.error = error.localizedDescription }
    }

    private func reminders(_ enabled: Bool, weekly: Bool) async {
        let center = UNUserNotificationCenter.current()
        let identifier = weekly ? "paevos.weekly" : "paevos.bills"
        if !enabled {
            center.removePendingNotificationRequests(withIdentifiers: [identifier])
            if weekly { weeklySummary = false } else { billReminders = false }
            return
        }
        do {
            guard try await center.requestAuthorization(options: [.alert, .sound]) else {
                error = "Allow notifications in iOS Settings to enable reminders."
                return
            }
            let content = UNMutableNotificationContent()
            content.title = weekly ? "Your weekly money check-in" : "Check your upcoming bills"
            content.body = weekly ? "Open Paevos to review your week." : "Review upcoming bills in Paevos. Payments are made through your bank."
            var date = DateComponents()
            date.hour = 9
            if weekly { date.weekday = 1 }
            try await center.add(UNNotificationRequest(identifier: identifier, content: content,
                                                       trigger: UNCalendarNotificationTrigger(dateMatching: date, repeats: true)))
            if weekly { weeklySummary = true } else { billReminders = true }
        } catch { self.error = error.localizedDescription }
    }
}

struct FinalAppLock: ViewModifier {
    @AppStorage("paevos.faceID") private var enabled = false
    @Environment(\.scenePhase) private var phase
    @State private var locked = true
    @State private var authenticating = false
    @State private var message = "Unlock to view your money."

    func body(content: Content) -> some View {
        ZStack {
            content.opacity(enabled && locked ? 0 : 1)
                .allowsHitTesting(!enabled || !locked)
                .accessibilityHidden(enabled && locked)
            if enabled && locked {
                PaevosPage {
                    VStack(spacing: 22) {
                        Spacer()
                        Text("Paevos is locked").pFont(V10.title, .light)
                        Text(message).pFont(V10.body, color: P.text2)
                        Button("Unlock") { Task { await unlock() } }
                            .pFont(V10.body, .medium).disabled(authenticating)
                        Spacer()
                    }.frame(maxWidth: .infinity).padding(24)
                }
            }
        }
        .task { if enabled { await unlock() } }
        .onChange(of: phase) { _, phase in
            if phase == .background { locked = true }
            if phase == .active && enabled && locked { Task { await unlock() } }
        }
    }

    private func unlock() async {
        guard !authenticating else { return }
        authenticating = true
        defer { authenticating = false }
        do {
            locked = !(try await LAContext().evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "Unlock Paevos"))
        } catch { message = "Authentication was not completed. Try again to unlock." }
    }
}
