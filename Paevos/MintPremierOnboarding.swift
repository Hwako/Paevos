import SwiftUI
import Charts
import UserNotifications

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var completed = false
    @AppStorage("premiumAppearance") private var appearance = "dark"
    @AppStorage("onboardingName") private var name = ""
    @AppStorage("onboardingGoal") private var goal = ""
    @AppStorage("onboardingPayRhythm") private var payRhythm = ""
    @AppStorage("onboardingIncome") private var income = ""
    @AppStorage("onboardingCheckin") private var checkin = ""
    @AppStorage("onboardingHelp") private var help = ""
    @AppStorage("onboardingAccountTypes") private var accountTypes = ""
    @AppStorage("onboardingNotifications") private var notificationsChoice = ""
    @StateObject private var cloud = PaevosCloudStore()
    @State private var step = 0
    @State private var login = false
    @State private var phone = ""
    @State private var email = ""
    @State private var code = ""
    @State private var notice: String?
    @State private var building = 0.0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Steps follow the onboarding demo: splash, welcome, three app previews, sign-up, contact and code,
    /// seven questions, alerts, Face ID, membership, bank, building, ready.
    private enum Step: Int { case splash, welcome, tourHome, tourBudget, tourAsk, method, phone, email, code, name, goal, help, pay, income, accounts, checkin, notifications, faceID, paywall, connect, building, ready }
    private var current: Step { Step(rawValue: step) ?? .ready }
    private var isQuestion: Bool { (9...15).contains(step) }

    var body: some View {
        VStack(spacing: 0) {
            if step > 1 && current != .notifications && current != .faceID && current != .building && current != .ready {
                HStack {
                    Button { move(to: back(from: step)) } label: { Image(systemName: "arrow.left").font(.system(size: 17, weight: .medium)).frame(width: 44, height: 44) }.accessibilityLabel("Back")
                    Spacer()
                    if (2...4).contains(step) { Button("Skip") { move(to: Step.method.rawValue) }.font(.system(size: 14, weight: .semibold)).foregroundStyle(Handoff.accentLink) }
                    if current == .income { Button("Skip") { income = ""; move(to: step + 1) }.font(.system(size: 14, weight: .semibold)).foregroundStyle(Handoff.accentLink) }
                    if current == .connect { Button("Later") { move(to: step + 1) }.font(.system(size: 14, weight: .semibold)).foregroundStyle(Handoff.accentLink) }
                }.padding(.horizontal, 10)
                if isQuestion { HandoffProgress(value: Double(step - 8) / 7, color: Handoff.green, height: 3).padding(.horizontal, Handoff.margin).padding(.top, 6) }
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 22) { content }
                    .padding(.horizontal, Handoff.margin).padding(.top, 10).padding(.bottom, 22).frame(maxWidth: .infinity, alignment: .leading)
            }.scrollDismissesKeyboard(.interactively).scrollBounceBehavior(.basedOnSize)
            footer
        }
        .background(Handoff.background.ignoresSafeArea()).foregroundStyle(Handoff.ink)
        .preferredColorScheme(appearance == "dark" ? .dark : appearance == "light" ? .light : nil)
        .sheet(isPresented: $login, onDismiss: { if cloud.userID != nil && step <= Step.code.rawValue { move(to: Step.name.rawValue) } }) { CloudSignInView(cloud: cloud) }
        .alert(notice ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } })) { Button("OK", role: .cancel) {} }
        .task {
            #if DEBUG
            if let argument = ProcessInfo.processInfo.arguments.first(where: { $0.hasPrefix("--handoff-onboarding=") }),
               let value = Int(argument.replacingOccurrences(of: "--handoff-onboarding=", with: "")), (0...21).contains(value) { step = value }
            #endif
            if step == 0 && !ProcessInfo.processInfo.arguments.contains("--handoff-onboarding=0") {
                try? await Task.sleep(for: .milliseconds(1100))
                if !Task.isCancelled { move(to: 1) }
            }
        }
    }

    @ViewBuilder private var content: some View {
        switch current {
        case .splash: HandoffSplash()
        case .welcome: HandoffWelcome()
        case .tourHome: HandoffTour(index: 0)
        case .tourBudget: HandoffTour(index: 1)
        case .tourAsk: HandoffTour(index: 3)
        case .method:
            VStack(spacing: 12) {
                Text("Let’s get you started.").font(.system(size: 26, weight: .bold)).tracking(-0.6)
                Text("Choose how you’d like to create your Paevos account.").font(.system(size: 14)).foregroundStyle(Handoff.muted).multilineTextAlignment(.center)
            }.frame(maxWidth: .infinity).padding(.top, 28)
            HandoffMethodArt().frame(maxWidth: .infinity).padding(.top, 54)
        case .phone:
            HandoffOnboardingTitle(title: "Your phone number", subtitle: "We’ll text a confirmation code to this number.")
            HStack(spacing: 10) {
                Text("🇺🇸  +1").font(.system(size: 16, weight: .medium)).padding(.horizontal, 16).frame(height: 56).background(Handoff.closeFill, in: RoundedRectangle(cornerRadius: 14))
                TextField("(415) 555-0199", text: $phone).keyboardType(.phonePad).textContentType(.telephoneNumber).font(.system(size: 17))
                    .padding(.horizontal, 16).frame(height: 56).background(Handoff.surface, in: RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Handoff.chipOnEdge, lineWidth: 1.2))
            }
            alreadyHaveAccount
        case .email:
            HandoffOnboardingTitle(title: "What’s your email?", subtitle: "We’ll send a 6-digit code so there’s no password to forget.")
            VStack(alignment: .leading, spacing: 3) {
                Text("Email address").font(.system(size: 11)).foregroundStyle(Handoff.muted)
                TextField("you@example.com", text: $email).keyboardType(.emailAddress).textContentType(.emailAddress).textInputAutocapitalization(.never).autocorrectionDisabled().font(.system(size: 16))
            }.padding(.horizontal, 16).padding(.vertical, 10).background(Handoff.surface, in: RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Handoff.chipOnEdge, lineWidth: 1.2))
            alreadyHaveAccount
        case .code:
            HandoffOnboardingTitle(title: "6-digit code", subtitle: "Enter the code sent to " + (phone.isEmpty ? "your phone" : "+1 ••• ••• " + String(phone.filter(\.isNumber).suffix(4))))
            HandoffCodeBoxes(code: $code)
            Text("Phone verification isn’t connected yet, so this sets up Paevos on this device.").font(.system(size: 12)).foregroundStyle(Handoff.muted)
        case .name:
            HandoffOnboardingTitle(title: "What should we call\nyou?", subtitle: "Just a first name. Paevos talks to you, not at you.")
            VStack(alignment: .leading, spacing: 3) {
                Text("First name").font(.system(size: 11)).foregroundStyle(Handoff.muted)
                TextField("First name", text: $name).textContentType(.givenName).font(.system(size: 16))
            }.padding(.horizontal, 16).padding(.vertical, 10).background(Handoff.surface, in: RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Handoff.chipOnEdge, lineWidth: 1.2))
        case .goal:
            HandoffOnboardingTitle(title: name.isEmpty ? "What brings you here?" : "What brings you here,\n\(name)?", subtitle: "Pick the one that matters most right now. You can change it later.")
            HandoffGoalChoices(selection: $goal)
        case .help:
            HandoffOnboardingTitle(title: "What should Paevos\nhelp with?", subtitle: "Choose everything that applies.")
            HandoffHelpChoices(selection: $help)
        case .pay:
            HandoffOnboardingTitle(title: "How often do you get\npaid?", subtitle: "Paevos plans your month around your real pay rhythm.")
            HandoffWrapChips(options: ["Weekly", "Every 2 weeks", "Twice a month", "Monthly", "It varies"], selection: $payRhythm)
        case .income:
            HandoffOnboardingTitle(title: "Monthly take-home", subtitle: "After tax, roughly. Type the exact amount, or skip and connect a bank instead.")
            VStack(spacing: 10) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("$").font(.system(size: 26, weight: .light)).foregroundStyle(Handoff.muted)
                    TextField("0", text: $income).keyboardType(.numberPad).font(.system(size: 52, weight: .semibold)).tracking(-1.5).fixedSize()
                }
                if let monthly = Double(income), monthly > 0, let perPay = paycheck(monthly) { Text("About " + perPay.formatted(.currency(code: "USD").precision(.fractionLength(0))) + " per paycheck").font(.system(size: 12)).foregroundStyle(Handoff.muted) }
                HStack(spacing: 8) {
                    ForEach([2500, 4000, 6000], id: \.self) { value in
                        Button { income = String(value) } label: {
                            Text(Double(value).formatted(.currency(code: "USD").precision(.fractionLength(0)))).font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(income == String(value) ? Handoff.chipOnInk : Handoff.ink).padding(.horizontal, 14).frame(height: 34)
                                .background(income == String(value) ? Handoff.chipOnFill : Handoff.surface, in: Capsule())
                                .overlay(Capsule().strokeBorder(income == String(value) ? Handoff.chipOnEdge : Handoff.rule))
                        }.buttonStyle(.plain)
                    }
                }.padding(.top, 10)
            }.frame(maxWidth: .infinity).padding(.top, 24)
        case .accounts:
            HandoffOnboardingTitle(title: "What do you use day to\nday?", subtitle: "We’ll shape Home around these.")
            HandoffCheckRows(options: [("Checking", "Day-to-day spending"), ("Savings", "Where money rests"), ("Credit card", "One or more cards"), ("Cash", "Envelope or wallet"), ("Investments", "Brokerage, 401(k), IRA")], selection: $accountTypes)
        case .checkin:
            HandoffOnboardingTitle(title: "When do you like to\ncheck in?", subtitle: "Paevos gets a fresh read on your money ready for that moment.")
            HandoffIconChoices(choices: [("Morning coffee", "cup.and.saucer"), ("Lunch break", "sun.max"), ("Evening wind-down", "moon"), ("Sunday reset", "calendar")], selection: $checkin)
        case .notifications:
            VStack(spacing: 16) {
                Capsule().fill(Handoff.closeFill).frame(width: 64, height: 36).overlay(alignment: .leading) { Circle().fill(.white).frame(width: 30, height: 30).shadow(color: .black.opacity(0.15), radius: 3, y: 1).padding(3) }.padding(.top, 50)
                Text("KNOW BEFORE\nYOU OVERSPEND").font(.system(size: 30, weight: .heavy)).multilineTextAlignment(.center).tracking(-0.3).padding(.top, 34)
                Text("A heads-up when a bill is due, a subscription jumps, or a category is running hot. Only what you asked for, never noise.").font(.system(size: 15)).foregroundStyle(Handoff.muted).multilineTextAlignment(.center)
                HStack(alignment: .top, spacing: 12) {
                    RoundedRectangle(cornerRadius: 9).fill(Handoff.green).frame(width: 38, height: 38).overlay { Capsule().fill(Color(hex: 0x53C6A2)).frame(width: 12, height: 5) }
                    VStack(alignment: .leading, spacing: 2) {
                        HStack { Text("Paevos").font(.system(size: 13, weight: .semibold)); Spacer(); Text("now").font(.system(size: 11)).foregroundStyle(Handoff.muted) }
                        Text("Netflix went from $15.49 to $17.99 this month.").font(.system(size: 13)).foregroundStyle(Handoff.secondary)
                    }
                }.padding(14).background(Handoff.surface, in: RoundedRectangle(cornerRadius: 18)).shadow(color: .black.opacity(0.08), radius: 14, y: 6).padding(.top, 30)
            }.frame(maxWidth: .infinity)
        case .faceID:
            VStack(spacing: 16) {
                Image(systemName: "faceid").font(.system(size: 54, weight: .light)).padding(.top, 110)
                Text("UNLOCK WITH\nA LOOK").font(.system(size: 30, weight: .heavy)).multilineTextAlignment(.center).tracking(-0.3).padding(.top, 20)
                Text("Use Face ID to quickly unlock Paevos on this device.").font(.system(size: 15)).foregroundStyle(Handoff.muted).multilineTextAlignment(.center)
            }.frame(maxWidth: .infinity)
        case .paywall: HandoffPlanPicker()
        case .connect:
            HandoffOnboardingTitle(title: "Connect your bank", subtitle: "Read-only through Plaid. Paevos can see transactions, never move money.")
            VStack(spacing: 10) {
                ForEach([("Chase", "Chase"), ("Bank of America", "Bank of America"), ("Wells Fargo", "Wells Fargo"), ("Capital One", "Capital One"), ("Ally", "Ally"), ("Chime", "Chime")], id: \.0) { bank, key in
                    Button { notice = "Bank connection through Plaid isn’t available in this build yet. You can add accounts by hand from Home." } label: {
                        HStack(spacing: 14) { HandoffBankMark(institution: key).frame(width: 34, height: 34).clipShape(Circle()); Text(bank).font(.system(size: 15, weight: .semibold)); Spacer(); Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(Handoff.muted) }
                            .padding(.horizontal, 16).frame(height: 60).background(Handoff.surface, in: RoundedRectangle(cornerRadius: 16)).overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Handoff.rule))
                    }.buttonStyle(.plain)
                }
                Button { notice = "Bank search arrives with Plaid in a later build." } label: {
                    HStack(spacing: 14) { Image(systemName: "building.columns.fill").font(.system(size: 22)).frame(width: 34); Text("Search 12,000+ banks").font(.system(size: 15, weight: .semibold)); Spacer(); Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(Handoff.muted) }
                        .padding(.horizontal, 16).frame(height: 60).background(Handoff.surface, in: RoundedRectangle(cornerRadius: 16)).overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Handoff.rule))
                }.buttonStyle(.plain)
                Label("Bank-level encryption · Disconnect any time", systemImage: "lock").font(.system(size: 11)).foregroundStyle(Handoff.muted).padding(.top, 8)
            }
        case .building:
            VStack(spacing: 22) {
                ZStack {
                    Circle().stroke(Handoff.rule, lineWidth: 5)
                    Circle().trim(from: 0, to: building).stroke(Handoff.green, style: StrokeStyle(lineWidth: 5, lineCap: .round)).rotationEffect(.degrees(-90))
                    Text("\(Int(building * 100))%").font(.system(size: 22, weight: .semibold)).monospacedDigit()
                }.frame(width: 96, height: 96).padding(.top, 60)
                Text(name.isEmpty ? "Setting up Paevos" : "Setting up Paevos\nfor \(name)").font(.system(size: 28, weight: .bold)).tracking(-0.6).multilineTextAlignment(.center)
                VStack(alignment: .leading, spacing: 22) {
                    ForEach(Array(buildSteps.enumerated()), id: \.offset) { index, text in
                        let done = building >= Double(index + 1) / Double(buildSteps.count)
                        let active = !done && building >= Double(index) / Double(buildSteps.count)
                        HStack(spacing: 12) {
                            ZStack {
                                if done { Circle().fill(Handoff.green).overlay(Image(systemName: "checkmark").font(.system(size: 10, weight: .bold)).foregroundStyle(.white)) }
                                else if active { Circle().trim(from: 0, to: 0.75).stroke(Handoff.green, lineWidth: 2) }
                                else { Circle().strokeBorder(Handoff.rule, lineWidth: 2) }
                            }.frame(width: 22, height: 22)
                            Text(text).font(.system(size: 14)).foregroundStyle(done || active ? Handoff.ink : Handoff.muted)
                        }
                    }
                }.padding(18).frame(maxWidth: .infinity, alignment: .leading).background(Handoff.surface, in: RoundedRectangle(cornerRadius: 20))
            }.frame(maxWidth: .infinity)
                .task {
                    building = 0
                    for index in 1...20 { try? await Task.sleep(for: .milliseconds(140)); withAnimation(.easeOut(duration: 0.14)) { building = Double(index) / 20 } }
                    try? await Task.sleep(for: .milliseconds(400)); move(to: Step.ready.rawValue)
                }
        case .ready:
            VStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 6) { Capsule().fill(Color(hex: 0x53C6A2)).frame(width: 38, height: 16).offset(x: 8); Capsule().fill(Handoff.green).frame(width: 38, height: 16) }.frame(height: 70).padding(.top, 150).accessibilityHidden(true)
                if !name.isEmpty { Text(name.uppercased()).font(.system(size: 11, weight: .semibold)).tracking(2).foregroundStyle(Handoff.accentLink).padding(.top, 40) }
                Text("YOU’RE ALL SET").font(.system(size: 30, weight: .heavy)).tracking(-0.3)
                Text("Your plan is built from what you told us, not guesses. Open Paevos and take your first look.").font(.system(size: 15)).foregroundStyle(Handoff.muted).multilineTextAlignment(.center)
                HandoffWrapLayout(spacing: 6) {
                    ForEach(summaryChips, id: \.self) { chip in Text(chip).font(.system(size: 12, weight: .medium)).padding(.horizontal, 11).frame(height: 28).background(Handoff.closeFill, in: Capsule()) }
                }.padding(.top, 14)
            }.frame(maxWidth: .infinity)
        }
    }

    private var alreadyHaveAccount: some View {
        HStack(spacing: 3) { Text("Already have an account?"); Button("Log in") { login = true }.fontWeight(.semibold) }.font(.system(size: 12)).foregroundStyle(Handoff.accentLink)
    }

    @ViewBuilder private var footer: some View {
        switch current {
        case .splash, .building: EmptyView()
        case .method:
            VStack(spacing: 10) {
                Button { notice = "Sign in with Apple is coming soon. Use email for now." } label: {
                    Label("Continue with Apple", systemImage: "apple.logo").font(Handoff.section).foregroundStyle(Handoff.background)
                        .frame(maxWidth: .infinity, minHeight: Handoff.controlHeight).background(Handoff.ink, in: Capsule())
                }.buttonStyle(.plain)
                Button { notice = "Sign in with Google is coming soon. Use email for now." } label: {
                    HStack(spacing: 8) { Text("G").font(.system(size: 17, weight: .bold)).foregroundStyle(LinearGradient(colors: [Color(hex: 0x4285F4), Color(hex: 0x34A853), Color(hex: 0xFBBC05), Color(hex: 0xEA4335)], startPoint: .topLeading, endPoint: .bottomTrailing)); Text("Continue with Google") }
                        .font(Handoff.section).frame(maxWidth: .infinity, minHeight: Handoff.controlHeight).background(Handoff.closeFill, in: Capsule())
                }.buttonStyle(.plain)
                HStack(spacing: 10) {
                    Button("Use email") { move(to: Step.email.rawValue) }
                    Text("·").foregroundStyle(Handoff.muted)
                    Button("Use phone number") { move(to: Step.phone.rawValue) }
                }.font(.system(size: 14, weight: .semibold)).padding(.top, 6)
                Text("Terms of Service · Privacy Policy").font(.system(size: 11)).foregroundStyle(Handoff.muted)
            }.padding(.horizontal, Handoff.margin).padding(.bottom, 4)
        case .notifications, .faceID:
            VStack(spacing: 10) {
                HandoffPrimaryButton(title: current == .notifications ? "Allow notifications" : "Enable Face ID") {
                    if current == .notifications {
                        Task {
                            let allowed = (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])) ?? false
                            notificationsChoice = allowed ? "on" : "off"; move(to: step + 1)
                        }
                    } else { move(to: step + 1) }
                }
                Button("Not now") { move(to: step + 1) }.font(Handoff.section).frame(maxWidth: .infinity, minHeight: Handoff.controlHeight).background(Handoff.closeFill, in: Capsule()).buttonStyle(.plain)
            }.padding(.horizontal, Handoff.margin).padding(.bottom, 4)
        default:
            VStack(spacing: 10) {
                HandoffPrimaryButton(title: buttonTitle) { advance() }
                    .disabled((current == .name && name.trimmingCharacters(in: .whitespaces).isEmpty) || (current == .code && code.count < 6))
                if current == .welcome {
                    Button("Log in") { login = true }.font(Handoff.section).frame(maxWidth: .infinity, minHeight: Handoff.controlHeight).background(Handoff.closeFill, in: Capsule()).buttonStyle(.plain)
                }
            }.padding(.horizontal, Handoff.margin).padding(.top, 8).padding(.bottom, 4)
        }
    }
    private var buttonTitle: String {
        switch current {
        case .welcome: "Create account"
        case .tourAsk: "Get started"
        case .help:
            help.isEmpty ? "Continue" : "Continue · \(help.components(separatedBy: "|").filter { !$0.isEmpty }.count)"
        case .paywall: "Continue with Base"
        case .ready: "Open Paevos"
        default: "Continue"
        }
    }
    private var buildSteps: [String] {
        ["Creating your space",
         payRhythm.isEmpty ? "Shaping a budget around your pay" : "Shaping a budget around \(payRhythm.lowercased()) pay",
         goal.isEmpty ? "Setting your first goal" : "Setting up “\(goal)”",
         checkin.isEmpty ? "Preparing your daily read" : "Preparing your \(checkin.lowercased()) read"]
    }
    private var summaryChips: [String] {
        [goal, payRhythm.isEmpty ? "" : "Paid " + payRhythm.lowercased(), checkin, notificationsChoice == "on" ? "Alerts on" : ""].filter { !$0.isEmpty }
    }
    private func paycheck(_ monthly: Double) -> Double? {
        switch payRhythm { case "Weekly": monthly * 12 / 52; case "Every 2 weeks": monthly * 12 / 26; case "Twice a month": monthly / 2; case "Monthly": monthly; default: nil }
    }
    private func advance() {
        switch current {
        case .welcome: move(to: Step.tourHome.rawValue)
        case .tourAsk: move(to: Step.method.rawValue)
        case .phone: move(to: Step.code.rawValue)
        case .email: login = true
        case .ready: completed = true
        default: move(to: step + 1)
        }
    }
    private func back(from value: Int) -> Int {
        switch Step(rawValue: value) {
        case .email: Step.method.rawValue
        case .code: Step.phone.rawValue
        case .name: Step.method.rawValue
        default: max(1, value - 1)
        }
    }
    private func move(to value: Int) {
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { step = value }
    }
}

/// Six boxes filled from one hidden number field.
struct HandoffCodeBoxes: View {
    @Binding var code: String
    @FocusState private var focused: Bool
    var body: some View {
        ZStack {
            TextField("", text: $code).keyboardType(.numberPad).textContentType(.oneTimeCode).focused($focused).opacity(0.01)
                .onChange(of: code) { code = String(code.filter(\.isNumber).prefix(6)) }
            HStack(spacing: 10) {
                ForEach(0..<6, id: \.self) { index in
                    let characters = Array(code)
                    Text(index < characters.count ? String(characters[index]) : "").font(.system(size: 24, weight: .medium))
                        .frame(maxWidth: .infinity).frame(height: 58)
                        .background(index < characters.count ? Handoff.surface : Handoff.closeFill, in: RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(index == characters.count ? Handoff.chipOnEdge : .clear, lineWidth: 1.2))
                    if index == 3 - 1 { Text("–").foregroundStyle(Handoff.muted) }
                }
            }.allowsHitTesting(false)
        }.contentShape(Rectangle()).onTapGesture { focused = true }.onAppear { focused = true }
    }
}

/// The sign-up illustration: a soft sage card with the Paevos mark, lines and rising bars.
struct HandoffMethodArt: View {
    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 22).fill(LinearGradient(colors: [Color(hex: 0xC9D3CC), Color(hex: 0x9EAEA3)], startPoint: .topLeading, endPoint: .bottomTrailing))
            VStack(alignment: .leading, spacing: 4) {
                Capsule().fill(Color(hex: 0x53C6A2)).frame(width: 18, height: 6)
                Capsule().fill(Color(hex: 0x1D4A3D)).frame(width: 18, height: 6)
            }.padding(22)
            VStack(alignment: .leading, spacing: 7) {
                Capsule().fill(Color(hex: 0x6E8577)).frame(width: 74, height: 4)
                Capsule().fill(Color(hex: 0x6E8577)).frame(width: 52, height: 4)
            }.padding(.leading, 22).padding(.top, 84)
            HStack(alignment: .bottom, spacing: 5) {
                ForEach([18.0, 28, 40, 54], id: \.self) { height in Capsule().fill(Color(hex: 0x2B6447)).frame(width: 6, height: height) }
            }.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing).padding(20)
        }.frame(width: 180, height: 156).shadow(color: .black.opacity(0.18), radius: 22, y: 16).accessibilityHidden(true)
    }
}

/// Wrapping pill choices, filled green when picked.
struct HandoffWrapChips: View {
    let options: [String]
    @Binding var selection: String
    var body: some View {
        HandoffWrapLayout(spacing: 8) {
            ForEach(options, id: \.self) { option in
                let on = selection == option
                Button { selection = option } label: {
                    Text(option).font(.system(size: 14, weight: .semibold)).foregroundStyle(on ? Handoff.chipSolidInk : Handoff.ink)
                        .padding(.horizontal, 16).frame(height: 40).background(on ? Handoff.chipSolidFill : Handoff.surface, in: Capsule()).overlay(Capsule().strokeBorder(on ? .clear : Handoff.rule))
                }.buttonStyle(.plain).accessibilityAddTraits(on ? .isSelected : [])
            }
        }
    }
}

/// Rows with a title, a hint and a checkbox on the right.
struct HandoffCheckRows: View {
    let options: [(String, String)]
    @Binding var selection: String
    var body: some View {
        VStack(spacing: 10) {
            ForEach(options, id: \.0) { title, detail in
                let picked = selection.components(separatedBy: "|").contains(title)
                Button {
                    var values = Set(selection.components(separatedBy: "|").filter { !$0.isEmpty })
                    if picked { values.remove(title) } else { values.insert(title) }
                    selection = values.sorted().joined(separator: "|")
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) { Text(title).font(.system(size: 15, weight: .semibold)); Text(detail).font(.system(size: 12)).foregroundStyle(Handoff.muted) }
                        Spacer()
                        RoundedRectangle(cornerRadius: 6).fill(picked ? Handoff.green : .clear).frame(width: 22, height: 22)
                            .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(picked ? .clear : Handoff.muted.opacity(0.6), lineWidth: 1.5))
                            .overlay { if picked { Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)).foregroundStyle(.white) } }
                    }.padding(.horizontal, 16).frame(height: 64)
                        .background(picked ? Handoff.chipOnFill : Handoff.surface, in: RoundedRectangle(cornerRadius: 16))
                        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(picked ? Handoff.chipOnEdge : Handoff.rule, lineWidth: picked ? 1.2 : 1))
                }.buttonStyle(.plain).accessibilityAddTraits(picked ? .isSelected : [])
            }
        }
    }
}

/// Single-choice cards with an icon above the label.
struct HandoffIconChoices: View {
    let choices: [(String, String)]
    @Binding var selection: String
    var body: some View {
        VStack(spacing: 10) {
            ForEach(choices, id: \.0) { title, icon in
                let on = selection == title
                Button { selection = title } label: {
                    VStack(alignment: .leading, spacing: 12) {
                        Image(systemName: icon).font(.system(size: 18)).foregroundStyle(on ? Handoff.green : Handoff.ink)
                        Text(title).font(.system(size: 15, weight: .semibold))
                    }.padding(18).frame(maxWidth: .infinity, minHeight: 82, alignment: .leading)
                        .background(on ? Handoff.chipOnFill : Handoff.surface, in: RoundedRectangle(cornerRadius: 17))
                        .overlay(RoundedRectangle(cornerRadius: 17).strokeBorder(on ? Handoff.chipOnEdge : Handoff.rule, lineWidth: on ? 1.2 : 1))
                }.buttonStyle(.plain).accessibilityAddTraits(on ? .isSelected : [])
            }
        }
    }
}

/// Lays children out left to right, wrapping onto new rows.
struct HandoffWrapLayout: Layout {
    var spacing: CGFloat = 8
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 360
        var x: CGFloat = 0, y: CGFloat = 0, row: CGFloat = 0, widest: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > 0 && x + size.width > width { x = 0; y += row + spacing; row = 0 }
            x += size.width + spacing; row = max(row, size.height); widest = max(widest, x - spacing)
        }
        return CGSize(width: proposal.width ?? widest, height: y + row)
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, row: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > bounds.minX && x + size.width > bounds.maxX { x = bounds.minX; y += row + spacing; row = 0 }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing; row = max(row, size.height)
        }
    }
}

struct HandoffSplash: View {
    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Capsule().fill(Color(hex: 0x53C6A2)).frame(width: 16, height: 7)
                Capsule().fill(Handoff.green).frame(width: 16, height: 7).offset(x: -3)
            }
            Text("paevos").font(.system(size: 30, weight: .semibold)).tracking(-0.6)
        }.frame(maxWidth: .infinity, minHeight: 640)
    }
}

struct HandoffOnboardingTitle: View {
    let title: String
    let subtitle: String
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title).font(.system(size: 30, weight: .bold)).tracking(-0.8).fixedSize(horizontal: false, vertical: true)
            Text(subtitle).font(.system(size: 15)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }.padding(.top, 16)
    }
}

struct HandoffWelcome: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var reveal = false
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 16) {
                HandoffMark(branded: true).scaleEffect(0.65)
                Text("Welcome to Paevos").font(.system(size: 13, weight: .medium)).foregroundStyle(Handoff.secondary)
            }
            Text("Feel good about\nyour money.").font(.system(size: 34, weight: .bold)).tracking(-1).padding(.top, 12)
            VStack(spacing: 14) {
                Text("TOTAL CASH · EXAMPLE").font(.system(size: 10, weight: .medium)).tracking(1.7).foregroundStyle(Handoff.secondary)
                HStack(alignment: .firstTextBaseline, spacing: 0) {
                    Text("$5,106").font(.system(size: 44, weight: .light)).tracking(-1.7)
                    Text(".32").font(.system(size: 28, weight: .light)).tracking(-1.1).foregroundStyle(Handoff.cents)
                }.monospacedDigit()
                Text("Example balance").font(.system(size: 11)).foregroundStyle(Handoff.secondary)
            }.frame(maxWidth: .infinity).padding(.top, 94)
            HandoffWelcomeWave(reveal: reveal).frame(height: 100).padding(.top, 70).padding(.horizontal, -Handoff.margin)
        }.task {
            withAnimation(reduceMotion ? nil : .easeOut(duration: 1.5)) { reveal = true }
        }
    }
}

struct HandoffWelcomeWave: View {
    let reveal: Bool
    var body: some View {
        GeometryReader { geometry in
            Path { path in
                let width = geometry.size.width
                path.move(to: CGPoint(x: 0, y: 90))
                path.addCurve(to: CGPoint(x: width * 0.19, y: 60), control1: CGPoint(x: width * 0.07, y: 85), control2: CGPoint(x: width * 0.12, y: 58))
                path.addCurve(to: CGPoint(x: width * 0.34, y: 74), control1: CGPoint(x: width * 0.24, y: 60), control2: CGPoint(x: width * 0.29, y: 78))
                path.addCurve(to: CGPoint(x: width * 0.54, y: 22), control1: CGPoint(x: width * 0.43, y: 74), control2: CGPoint(x: width * 0.49, y: 22))
                path.addCurve(to: CGPoint(x: width * 0.64, y: 34), control1: CGPoint(x: width * 0.58, y: 19), control2: CGPoint(x: width * 0.61, y: 31))
                path.addCurve(to: CGPoint(x: width * 0.82, y: 18), control1: CGPoint(x: width * 0.70, y: 40), control2: CGPoint(x: width * 0.76, y: 24))
                path.addCurve(to: CGPoint(x: width, y: -6), control1: CGPoint(x: width * 0.88, y: 12), control2: CGPoint(x: width * 0.94, y: 2))
            }.trim(from: 0, to: reveal ? 1 : 0).stroke(Handoff.ink, style: StrokeStyle(lineWidth: 2, lineCap: .round))
        }.accessibilityHidden(true)
    }
}

struct HandoffTour: View {
    let index: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var phase = false
    @State private var navigation = 0
    private let titles = ["Your money,\nall together.", "A budget that\nmoves with you.", "Make room for\nwhat matters.", "A little clarity,\non demand."]
    private let subtitles = ["See your accounts, balances and upcoming bills in one clear view.", "See your month at a glance, then adjust each category to fit your life.", "Keep savings goals and debt payoff in view, with a clear path forward.", "Ask about a purchase, upcoming bills, or the goals you’re working toward."]
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("A LOOK INSIDE · 0\(index + 1) / 04").foregroundStyle(Handoff.accentLink).font(.system(size: 10, weight: .bold)).tracking(1.5)
            Text(titles[index]).font(.system(size: 30, weight: .bold)).tracking(-0.8).padding(.top, 12)
            Text(subtitles[index]).font(.system(size: 14)).foregroundStyle(Handoff.secondary).lineSpacing(4).padding(.top, 12)
            HandoffTourStage(index: index, phase: phase).frame(height: 438).padding(.top, 28)
            HStack(spacing: 6) {
                ForEach(0..<4) { dot in Capsule().fill(dot == index ? Handoff.ink : Handoff.rule).frame(width: dot == index ? 28 : 18, height: 4) }
            }.frame(maxWidth: .infinity).padding(.top, 26)
        }.id(index).task(id: index) {
            phase = false
            withAnimation(reduceMotion ? nil : .easeInOut(duration: 1.4)) { phase = true }
        }
    }
}

struct HandoffTourStage: View {
    let index: Int
    let phase: Bool
    @State private var question = ""
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if index == 3 {
                HandoffAskTourContent().padding(22)
            } else {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(index == 0 ? "Thursday, Nov 12" : index == 1 ? "November" : "Saving and paying down").font(Handoff.caption).foregroundStyle(Handoff.secondary)
                        Text(index == 0 ? "Home" : index == 1 ? "Budget" : "Goals").font(Handoff.screenHeader)
                    }
                    Spacer()
                    if index == 0 { Image(systemName: "gearshape").font(Handoff.navIcon).frame(width: 38, height: 38).handoffSurface(radius: 19) }
                }.padding(22)
                if index == 0 {
                    VStack(spacing: 12) {
                        HandoffLabel(title: "TOTAL CASH · 4 ACCOUNTS")
                        HandoffMoney(amount: 5106.32, size: 54)
                        Text("+$1,116 since Nov 1").font(Handoff.caption).foregroundStyle(Handoff.secondary)
                    }.frame(maxWidth: .infinity).padding(.top, 10)
                    HandoffTourBalanceChart(phase: phase).frame(height: 96).padding(.top, 14).padding(.trailing, 22)
                    HStack { Text("Nov 1"); Spacer(); Text("Touch and drag to explore"); Spacer(); Text("Today") }.font(.system(size: 9)).foregroundStyle(Handoff.muted).padding(.horizontal, 22)
                    HandoffLabel(title: "ACCOUNTS").padding(22)
                } else if index == 1 {
                    VStack(alignment: .leading, spacing: 9) {
                        HandoffLabel(title: "LEFT TO SPEND")
                        HandoffMoney(amount: phase ? 596 : 646)
                        Text("About $31 a day from here").font(Handoff.body).foregroundStyle(Handoff.secondary)
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 5), count: 7), spacing: 6) {
                            ForEach(1...30, id: \.self) { day in
                                Text("\(day)").font(Handoff.caption).frame(maxWidth: .infinity).frame(height: 28)
                                    .background(day <= 12 ? Handoff.selected : .clear, in: RoundedRectangle(cornerRadius: 8))
                                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(day == 12 ? Handoff.sage : Handoff.rule))
                            }
                        }
                    }.padding(18).handoffSurface(radius: Handoff.heroRadius).padding(.horizontal, 16)
                } else {
                    HandoffSavingsRing(saved: phase ? 2260 : 2000, target: 5400, firstSaved: 1840, monthly: 280).frame(maxWidth: .infinity)
                    HandoffGoalMilestone(name: "Japan trip", saved: 420, target: 2400, monthly: 120).padding(.horizontal, 16)
                }
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Handoff.background)
        .overlay(alignment: .bottom) { HandoffNavigation(selection: .constant(index == 3 ? 4 : index == 2 ? 3 : index == 1 ? 2 : 0)).padding(.bottom, 10).background(Handoff.background) }
        .overlay(alignment: .topTrailing) { Text("Example").font(.system(size: 10)).foregroundStyle(Handoff.secondary).padding(.horizontal, 9).padding(.vertical, 5).background(Color(white: 0.1), in: Capsule()).padding(12) }
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(Handoff.rule))
        .environment(\.colorScheme, .dark)
        .allowsHitTesting(false)
        .accessibilityLabel("Animated example of the \(index == 0 ? "Home" : index == 1 ? "Budget" : index == 2 ? "Goals" : "Ask") screen")
    }
}

/// The onboarding reference uses the larger editorial Ask preview.
struct HandoffAskTourContent: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "viewfinder").font(Handoff.caption)
                Text("Ask about your money").font(Handoff.body.weight(.semibold))
            }.padding(.horizontal, 12).frame(height: 32).handoffSurface(radius: 30)
            VStack(alignment: .leading, spacing: 0) {
                Text("What’s on").fixedSize().frame(height: 47)
                Text("your mind?").fixedSize().frame(height: 47)
            }.font(.system(size: 45, weight: .regular)).tracking(-2).padding(.top, 32)
            Text("Your money, at a glance").font(Handoff.caption).foregroundStyle(Handoff.muted).padding(.top, 28)
            HStack {
                Text("Spent this month").font(Handoff.body).foregroundStyle(Handoff.secondary)
                Spacer()
                Text("$604").font(Handoff.statistic.weight(.medium))
                Image(systemName: "chevron.right").font(Handoff.caption)
            }.padding(.top, 24).padding(.bottom, 14)
            Rectangle().fill(Handoff.rule).frame(height: 1)
            HStack {
                Text("Ask about your money").font(Handoff.body).foregroundStyle(Handoff.muted)
                Spacer()
                Image(systemName: "arrow.up").font(Handoff.navIcon).foregroundStyle(Handoff.background)
                    .frame(width: 38, height: 38).background(Handoff.ink, in: Circle())
            }.padding(.leading, 16).padding(.trailing, 7).frame(height: 54).background(Handoff.navSurface, in: Capsule())
                .overlay(Capsule().strokeBorder(Handoff.rule)).padding(.top, 4)
        }
    }
}

struct HandoffTourBalanceChart: View {
    let phase: Bool
    private let values: [Double] = [3990, 5740, 5600, 5520, 5500, 5420, 5410, 5350, 5230, 5180, 5150, 5106.32]
    var body: some View {
        Chart(Array(values.enumerated()), id: \.offset) { item in
            AreaMark(x: .value("Day", item.offset), yStart: .value("Base", 3990), yEnd: .value("Cash", item.element))
                .interpolationMethod(.catmullRom).foregroundStyle(LinearGradient(colors: [Handoff.ink.opacity(0.08), .clear], startPoint: .top, endPoint: .bottom))
            LineMark(x: .value("Day", item.offset), y: .value("Cash", item.element)).interpolationMethod(.catmullRom).foregroundStyle(Handoff.ink).lineStyle(StrokeStyle(lineWidth: 1.5))
            if item.offset == values.count - 1 { PointMark(x: .value("Day", item.offset), y: .value("Cash", item.element)).foregroundStyle(Handoff.sage).symbolSize(35) }
        }.chartXAxis(.hidden).chartYAxis(.hidden).chartYScale(domain: 3900...6000)
            .mask(alignment: .leading) { Rectangle().scaleEffect(x: phase ? 1 : 0, anchor: .leading) }
    }
}

struct HandoffTourChart: View {
    let reveal: Bool
    private let values: [Double] = [10, 18, 30, 34, 29, 25, 31, 48, 60, 54, 69]
    var body: some View {
        Chart(Array(values.enumerated()), id: \.offset) { item in
            LineMark(x: .value("Day", item.offset), y: .value("Example balance", item.element)).interpolationMethod(.catmullRom).foregroundStyle(Color.primary)
        }.chartXAxis(.hidden).chartYAxis(.hidden)
            .mask(alignment: .leading) { Rectangle().scaleEffect(x: reveal ? 1 : 0, anchor: .leading) }
            .accessibilityLabel("Illustrative balance chart")
    }
}

struct HandoffChoiceRow: View {
    let title: String
    var subtitle = ""
    var symbol = "circle"
    var selected = false
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: selected ? "checkmark.circle.fill" : symbol).foregroundStyle(selected ? Handoff.green : Color.secondary)
                VStack(alignment: .leading, spacing: 5) {
                    Text(title).font(Handoff.section)
                    if !subtitle.isEmpty { Text(subtitle).font(Handoff.caption).foregroundStyle(.secondary) }
                }
                Spacer(minLength: 0)
            }.padding(18).frame(maxWidth: .infinity, minHeight: 64, alignment: .leading).handoffSurface(radius: Handoff.fieldRadius)
                .overlay(RoundedRectangle(cornerRadius: Handoff.fieldRadius).strokeBorder(selected ? Handoff.chipOnEdge : .clear))
        }.buttonStyle(.plain).accessibilityAddTraits(selected ? .isSelected : [])
    }
}

struct HandoffChoices: View {
    let options: [String]
    @Binding var selection: String
    var body: some View {
        VStack(spacing: 10) {
            ForEach(options, id: \.self) { option in
                HandoffChoiceRow(title: option, selected: selection == option) { selection = option }
            }
        }
    }
}

struct HandoffMultiChoices: View {
    let options: [String]
    @Binding var selection: String
    var body: some View {
        VStack(spacing: 10) {
            ForEach(options, id: \.self) { option in
                HandoffChoiceRow(title: option, selected: selection.components(separatedBy: "|").contains(option)) {
                    var values = Set(selection.components(separatedBy: "|").filter { !$0.isEmpty })
                    if values.contains(option) { values.remove(option) } else { values.insert(option) }
                    selection = values.sorted().joined(separator: "|")
                }
            }
        }
    }
}

struct HandoffGoalChoices: View {
    @Binding var selection: String
    private let choices = [("See where my money goes", "eye"), ("Save for something big", "target"), ("Pay down what I owe", "creditcard"), ("Stop living paycheck to paycheck", "water.waves"), ("Build wealth steadily", "arrow.up.right")]
    var body: some View {
        VStack(spacing: 8) {
            ForEach(choices, id: \.0) { title, icon in
                Button { selection = title } label: {
                    VStack(alignment: .leading, spacing: 12) {
                        Image(systemName: icon).font(.system(size: 18)).foregroundStyle(selection == title ? Handoff.green : Handoff.ink)
                        Text(title).font(Handoff.section)
                    }.padding(18).frame(maxWidth: .infinity, minHeight: 80, alignment: .leading)
                        .background(selection == title ? Handoff.chipOnFill : Handoff.surface, in: RoundedRectangle(cornerRadius: 17))
                        .overlay(RoundedRectangle(cornerRadius: 17).strokeBorder(selection == title ? Handoff.chipOnEdge : Handoff.rule, lineWidth: selection == title ? 1.2 : 1))
                }.buttonStyle(.plain).accessibilityAddTraits(selection == title ? .isSelected : [])
            }
        }
    }
}

struct HandoffHelpChoices: View {
    @Binding var selection: String
    private func symbol(for label: String) -> String {
        switch label {
        case "Budgeting": "receipt"
        case "Bills & subscriptions": "arrow.triangle.2.circlepath"
        case "Spending alerts": "bolt.fill"
        case "Groceries & dining": "cart"
        case "Transport", "Car loan": "car.fill"
        case "Travel fund": "beach.umbrella.fill"
        case "Emergency fund": "lifepreserver.fill"
        case "Big purchase": "house.fill"
        case "Gifts & events": "gift.fill"
        case "Credit cards": "creditcard.fill"
        case "Student loans": "graduationcap.fill"
        default: "person.2.fill"
        }
    }
    private let groups: [(String, [[String]])] = [
        ("Everyday", [["🧾 Budgeting", "🔄 Bills & subscriptions"], ["⚡ Spending alerts", "🛒 Groceries & dining"], ["🚗 Transport"]]),
        ("Saving", [["🏝️ Travel fund", "🛟 Emergency fund"], ["🏠 Big purchase", "🎁 Gifts & events"]]),
        ("Debt", [["💳 Credit cards", "🎓 Student loans"], ["🚙 Car loan", "👥 Money owed to friends"]])
    ]
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            ForEach(groups, id: \.0) { title, rows in
                VStack(alignment: .leading, spacing: 8) {
                    Text(title).font(Handoff.section).padding(.bottom, 2)
                    ForEach(rows, id: \.self) { row in
                        HStack(spacing: 8) {
                            ForEach(row, id: \.self) { option in
                                let label = String(option.dropFirst(2))
                                let selected = selection.components(separatedBy: "|").contains(label)
                                Button {
                                    var values = Set(selection.components(separatedBy: "|").filter { !$0.isEmpty })
                                    if selected { values.remove(label) } else { values.insert(label) }
                                    selection = values.sorted().joined(separator: "|")
                                } label: {
                                    HStack(spacing: 6) {
                                        Image(systemName: symbol(for: label)).font(.system(size: 13)).symbolRenderingMode(selected ? .monochrome : .multicolor).frame(width: 16)
                                        Text(label).font(.system(size: 13, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.8)
                                    }.foregroundStyle(selected ? Handoff.chipSolidInk : Handoff.ink).fixedSize(horizontal: true, vertical: false).padding(.horizontal, 12).frame(height: 36)
                                        .background(selected ? Handoff.chipSolidFill : Handoff.surface, in: Capsule())
                                        .overlay(Capsule().strokeBorder(selected ? .clear : Handoff.rule))
                                }.buttonStyle(.plain).accessibilityAddTraits(selected ? .isSelected : [])
                            }
                        }
                    }
                }
            }
        }.padding(.top, 12)
    }
}
