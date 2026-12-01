import SwiftUI
import UserNotifications
import LocalAuthentication

struct HandoffSettings: View {
    @ObservedObject var cloud: PaevosCloudStore
    let ledger: HandoffLedger
    @Binding var appearance: String
    @AppStorage("onboardingName") private var name = ""
    @Environment(\.dismiss) private var dismiss
    @State private var signIn = false
    private let sections: [(String, [String])] = [
        ("YOUR ACCOUNT", ["Connections", "Membership", "Security"]),
        ("PREFERENCES", ["Display", "Notifications"]),
        ("SUPPORT & PRIVACY", ["Support", "Legal", "Your data"])
    ]
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Text("Settings").font(.system(size: 29, weight: .semibold)).tracking(-1)
                        Spacer()
                        Button { dismiss() } label: { Image(systemName: "xmark").font(Handoff.navIcon).frame(width: 38, height: 38).background(Handoff.surface, in: Circle()) }.accessibilityLabel("Close settings")
                    }.padding(.bottom, 24)
                    NavigationLink {
                        HandoffProfile(cloud: cloud, name: $name)
                    } label: {
                        HStack(spacing: 13) {
                            Text(name.isEmpty ? "P" : String(name.prefix(1))).font(Handoff.section).frame(width: 45, height: 45).background(Handoff.surface, in: Circle()).overlay(Circle().strokeBorder(Handoff.rule))
                            VStack(alignment: .leading, spacing: 5) {
                                Text(name.isEmpty ? "Your profile" : name).font(Handoff.section)
                                Text("Personal details").font(Handoff.caption).foregroundStyle(Handoff.muted)
                            }
                            Spacer(); Image(systemName: "chevron.right").font(Handoff.caption).foregroundStyle(Handoff.muted)
                        }
                    }.buttonStyle(.plain)
                    Rectangle().fill(Handoff.rule).frame(height: 1).padding(.top, 20)
                    ForEach(sections, id: \.0) { section in
                        HandoffLabel(title: section.0).padding(.top, 22).padding(.bottom, 8)
                        ForEach(section.1, id: \.self) { title in
                            NavigationLink {
                                HandoffSettingsDetail(title: title, ledger: ledger, appearance: $appearance)
                            } label: {
                                HStack(spacing: 16) {
                                    Image(systemName: symbol(title)).font(Handoff.navIcon).frame(width: 22).foregroundStyle(Handoff.secondary)
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(displayTitle(title)).font(.system(size: 16, weight: .bold)).tracking(-0.4)
                                        if !subtitle(title).isEmpty { Text(subtitle(title)).font(Handoff.caption).foregroundStyle(Handoff.muted) }
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right").font(Handoff.caption).foregroundStyle(Handoff.muted)
                                }.frame(minHeight: 64)
                            }.buttonStyle(.plain)
                            if title != section.1.last { Rectangle().fill(Handoff.rule).frame(height: 1).padding(.leading, 38) }
                        }
                    }
                    if cloud.userID == nil {
                        Button("Sign in or create an account") { signIn = true }.font(Handoff.body).frame(minHeight: 44).padding(.top, 18)
                    } else { Button("Sign out") { Task { await cloud.signOut() } }.font(Handoff.body).frame(minHeight: 44).padding(.top, 18) }
                    if let message = cloud.message { Text(message).font(Handoff.caption).foregroundStyle(Handoff.muted) }
                }.padding(.horizontal, Handoff.margin).padding(.top, 12).padding(.bottom, 24)
            }.background(Handoff.sheetBackground).foregroundStyle(Handoff.ink)
                .toolbar(.hidden, for: .navigationBar)
                .sheet(isPresented: $signIn) { CloudSignInView(cloud: cloud) }
        }
    }
    private func displayTitle(_ title: String) -> String {
        ["Connections": "Connected accounts", "Display": "Appearance", "Support": "Help & support", "Legal": "Privacy & data", "Your data": "Manage account"][title] ?? title
    }
    private func subtitle(_ title: String) -> String {
        ["Connections": "Manage connections", "Membership": "Plans and billing", "Security": "App lock and sign-in", "Display": appearance.capitalized, "Notifications": "Choose your alerts", "Legal": "Your data and choices", "Your data": "Export or delete your data"][title] ?? ""
    }
    private func symbol(_ title: String) -> String {
        ["Connections": "building.columns", "Membership": "creditcard", "Display": "sun.max", "Notifications": "text.bubble", "Security": "shield", "Your data": "arrow.counterclockwise", "Support": "info.circle", "Legal": "shield"][title] ?? "circle"
    }
}

struct HandoffProfile: View {
    @ObservedObject var cloud: PaevosCloudStore
    @Binding var name: String
    var body: some View {
        HandoffFormSheet(title: "Your profile") {
            HandoffField(title: "First name", text: $name)
            Text(cloud.userID == nil ? "Sign in from Settings to access your cloud goals and budgets." : "Your goals and budgets use your signed-in account. The display name is stored on this device.").font(Handoff.body).foregroundStyle(Handoff.muted)
            Divider()
            Text("Account deletion").font(Handoff.section)
            Text("Cloud account deletion is not available in this build. Signing out does not delete your cloud records.").font(Handoff.body).foregroundStyle(Handoff.muted)
        }.toolbar(.hidden, for: .navigationBar)
    }
}

struct HandoffSettingsDetail: View {
    let title: String
    let ledger: HandoffLedger
    @Binding var appearance: String
    @State private var notificationStatus = "Checking…"
    @State private var biometricStatus = ""
    @Environment(\.openURL) private var openURL
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                HandoffSheetHeader(title: title)
                switch title {
                case "Connections":
                    HandoffEmpty(title: "No bank connections", detail: "Secure bank linking is not configured in this build. Manual accounts remain available from Home.", icon: "building.columns")
                    Text("\(ledger.accounts.count) manual accounts on this device").font(Handoff.caption).foregroundStyle(Handoff.muted)
                case "Membership":
                    HandoffPlanPicker()
                case "Display":
                    HandoffLabel(title: "APPEARANCE")
                    ForEach(["dark", "light", "system"], id: \.self) { value in
                        Button { appearance = value } label: {
                            HStack { Text(value == "system" ? "Match system" : value.capitalized); Spacer(); Image(systemName: appearance == value ? "checkmark.circle.fill" : "circle") }
                                .font(Handoff.body).padding(18).handoffSurface(radius: Handoff.fieldRadius)
                        }.buttonStyle(.plain)
                    }
                case "Notifications":
                    HandoffEmpty(title: "Notifications", detail: notificationStatus, icon: "bell")
                    Text("No automated spending or bill alerts are scheduled in this build.").font(Handoff.body).foregroundStyle(Handoff.muted)
                    Button("Open notification settings") { if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) } }
                case "Security":
                    HandoffEmpty(title: "Device security", detail: biometricStatus, icon: "faceid")
                    Text("An app lock is not enabled. Device authentication is managed in iOS Settings.").font(Handoff.body).foregroundStyle(Handoff.muted)
                case "Your data":
                    HandoffEmpty(title: "Your records stay yours", detail: "Manual accounts, bills, and payoffs are stored on this device, separately for each signed-in user. Cloud goals and budgets remain in your account.", icon: "externaldrive")
                    ShareLink("Export manual records", item: ledger.exportJSON)
                    Text("This export includes manual accounts, bills, payoffs, and recorded balance history. Signed-in manual transactions are included. Device-only transactions, cloud goals, and budgets are not included.").font(Handoff.caption).foregroundStyle(Handoff.muted)
                case "Support":
                    HandoffEmpty(title: "How can we help?", detail: "Add accounts by hand from Home, set category limits in Budget, and track savings and payoffs in Goals.", icon: "questionmark.circle")
                    Text("A support contact has not been configured for this build.").font(Handoff.body).foregroundStyle(Handoff.muted)
                default:
                    HandoffEmpty(title: "Legal information", detail: "Terms of service and a privacy policy have not been configured for this build. Subscription checkout remains unavailable.", icon: "doc.text")
                    Text("Manual estimates are informational and depend on the records you enter.").font(Handoff.body).foregroundStyle(Handoff.muted)
                }
            }.padding(Handoff.margin)
        }.toolbar(.hidden, for: .navigationBar).background(Handoff.sheetBackground)
            .task {
                if title == "Notifications" {
                    let settings = await UNUserNotificationCenter.current().notificationSettings()
                    notificationStatus = settings.authorizationStatus == .authorized ? "Permission is enabled in iOS." : settings.authorizationStatus == .denied ? "Permission is disabled in iOS." : "Permission has not been granted."
                }
                if title == "Security" {
                    let context = LAContext()
                    biometricStatus = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil) ? "Biometric authentication is available on this device." : "Biometric authentication is not available or has not been enrolled."
                }
            }
    }
}

struct HandoffPlanPicker: View {
    @State private var plan = "Base"
    @State private var yearly = false
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HandoffLabel(title: "PAEVOS MEMBERSHIP")
            Text("Feel good about\nyour money.").font(.system(size: 32, weight: .bold)).tracking(-0.8)
            Text("Your money, moving in the right direction.").font(.system(size: 14)).foregroundStyle(Handoff.muted)
            ForEach(["All your accounts in one place", "Budgets and goals that fit your life", "Know what you can afford", "Ask questions about your money"], id: \.self) { feature in
                HStack(spacing: 14) { Image(systemName: "checkmark"); Text(feature) }.font(.system(size: 14, weight: .medium))
            }
            HStack(spacing: 0) {
                ForEach([false, true], id: \.self) { annual in
                    Button { yearly = annual } label: {
                        Text(annual ? "Yearly" : "Monthly").font(Handoff.body.weight(.semibold))
                            .foregroundStyle(yearly == annual ? Handoff.ink : Handoff.secondary)
                            .frame(maxWidth: .infinity).frame(height: 34)
                            .background(yearly == annual ? Handoff.surface : .clear, in: Capsule())
                            .overlay(Capsule().strokeBorder(yearly == annual ? Handoff.rule : .clear))
                    }.buttonStyle(.plain)
                }
            }.padding(4).background(Handoff.surface, in: Capsule())
            ForEach(["Base", "Pro"], id: \.self) { name in
                Button { plan = name } label: {
                    HStack(spacing: 12) {
                        Image(systemName: plan == name ? "checkmark.circle.fill" : "circle").font(.system(size: 22)).foregroundStyle(plan == name ? Handoff.ink : Handoff.muted)
                        VStack(alignment: .leading, spacing: 5) {
                            Text(name).font(Handoff.section)
                            Text(name == "Base" ? "Up to 3 bank connections" : "More connections, debt planning & investments")
                                .font(Handoff.caption).foregroundStyle(Handoff.muted)
                        }
                        Spacer(minLength: 4)
                        HStack(alignment: .firstTextBaseline, spacing: 3) {
                            Text(name == "Base" ? (yearly ? "$49.99" : "$5.99") : (yearly ? "$79.99" : "$9.99")).font(Handoff.section)
                            Text(yearly ? "/ year" : "/ month").font(Handoff.accountFooter).foregroundStyle(Handoff.muted)
                        }
                    }.padding(14).frame(maxWidth: .infinity, minHeight: 66, alignment: .leading).handoffSurface(radius: Handoff.fieldRadius)
                        .overlay(RoundedRectangle(cornerRadius: Handoff.fieldRadius).strokeBorder(plan == name ? Color.primary : .clear))
                }.buttonStyle(.plain).accessibilityAddTraits(plan == name ? .isSelected : [])
            }
            Text("Pro connection limit to be confirmed.").font(Handoff.caption).foregroundStyle(Handoff.muted)
            Text("Preview only · no purchase will be made. Checkout and restore are not available in this build.")
                .font(Handoff.caption).foregroundStyle(Handoff.muted)
        }
    }
}
