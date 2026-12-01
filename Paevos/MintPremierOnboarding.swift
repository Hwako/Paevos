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
    @StateObject private var cloud = PaevosCloudStore()
    @State private var step = 0
    @State private var login = false
    @State private var permissionMessage = ""
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var scheme
    private var isTour: Bool { (2...5).contains(step) }

    var body: some View {
        VStack(spacing: 0) {
            if step > 1 {
                HStack {
                    Button { move(to: max(1, step - 1)) } label: {
                        Image(systemName: "arrow.left").frame(width: 44, height: 44)
                    }.accessibilityLabel("Back")
                    Spacer()
                    if isTour { Button("Skip") { move(to: 6) }.font(Handoff.body) }

                }.padding(.horizontal, 12)
                if !isTour && step < 18 { HandoffProgress(value: Double(max(1, step - 7)) / 15, color: Handoff.sage, height: 3).padding(.horizontal, Handoff.margin).padding(.top, 12).padding(.bottom, 2) }
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    switch step {
                    case 0:
                        HandoffSplash()
                    case 1:
                        HandoffWelcome()
                    case 2...5:
                        HandoffTour(index: step - 2)
                    case 6:
                        HandoffOnboardingTitle(title: "Make it yours.", subtitle: "Create your account to keep your plans together.")
                        HandoffChoiceRow(title: "Continue with email", subtitle: "Secure sign-in for your goals and budgets", symbol: "envelope") { login = true }
                        HandoffEmpty(title: "More ways to sign in", detail: "Apple, Google, and phone sign-in are not available in this build.", icon: "person.crop.circle")
                    case 7:
                        HandoffOnboardingTitle(title: "Your account.", subtitle: cloud.userID == nil ? "Sign in with email or continue with a device-only profile." : "You’re signed in.")
                        HandoffChoiceRow(title: cloud.userID == nil ? "Sign in with email" : "Account connected", subtitle: "Cloud goals and budgets", symbol: "envelope") { login = true }
                    case 8:
                        HandoffOnboardingTitle(title: "Check your email.", subtitle: "If you created an account, follow the confirmation link in your email, then sign in.")
                        HandoffEmpty(title: cloud.userID == nil ? "No verified session yet" : "Signed in", detail: cloud.userID == nil ? "You can finish setting up this device without claiming verification." : "Your authentication session is active.", icon: "checkmark.shield")
                        Button("Open sign-in") { login = true }.font(Handoff.body)
                    case 9:
                        HandoffOnboardingTitle(title: "What should we call\nyou?", subtitle: "Just a first name. Paevos talks to you, not at you.")
                        VStack(alignment: .leading, spacing: 3) { Text("First name").font(Handoff.caption).foregroundStyle(Handoff.muted); TextField("First name", text: $name).textContentType(.givenName).font(Handoff.section) }.padding(16).frame(minHeight: 60).handoffSurface(radius: 17).overlay(RoundedRectangle(cornerRadius: 17).strokeBorder(Handoff.sage))
                    case 10:
                        HandoffOnboardingTitle(title: name.isEmpty ? "What brings you here?" : "What brings you here,\n\(name)?", subtitle: "Pick the one that matters most right now. You can change it later.")
                        HandoffGoalChoices(selection: $goal)
                    case 11:
                        HandoffOnboardingTitle(title: "What should Paevos\nhelp with?", subtitle: "Choose everything that applies.")
                        HandoffHelpChoices(selection: $help)
                    case 12:
                        HandoffOnboardingTitle(title: "How often do\nyou get paid?", subtitle: "Let’s find your rhythm.")
                        HandoffChoices(options: ["Weekly", "Every 2 weeks", "Twice a month", "Monthly", "It varies"], selection: $payRhythm)
                    case 13:
                        HandoffOnboardingTitle(title: "What comes in\neach month?", subtitle: "Your take-home income. An estimate is fine.")
                        HStack { Text("$").font(Handoff.detailAmount); TextField("0", text: $income).keyboardType(.decimalPad).font(Handoff.amount) }.padding(18).handoffSurface()
                        Text("This is a preference for your setup, not a verified income amount.").font(Handoff.caption).foregroundStyle(.secondary)
                    case 14:
                        HandoffOnboardingTitle(title: "Where does your\nmoney live?", subtitle: "Choose the types of accounts you use.")
                        HandoffMultiChoices(options: ["Checking", "Savings", "Credit card", "Cash", "Investments"], selection: $accountTypes)
                    case 15:
                        HandoffOnboardingTitle(title: "A moment\nfor your money.", subtitle: "When does a quick check-in fit your day?")
                        HandoffChoices(options: ["Morning coffee", "Lunch break", "Evening wind-down", "Sunday reset"], selection: $checkin)
                    case 16:
                        HandoffOnboardingTitle(title: "A helpful\nheads-up.", subtitle: "Choose whether Paevos can send notifications.")
                        Image(systemName: "bell.badge").font(Handoff.hero).frame(maxWidth: .infinity).padding(.vertical, 32)
                        HandoffPrimaryButton(title: "Allow notifications") {
                            Task {
                                do {
                                    let allowed = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
                                    permissionMessage = allowed ? "Permission granted. Alerts are not scheduled in this build." : "Notifications are not enabled."
                                } catch { permissionMessage = error.localizedDescription }
                            }
                        }
                        Text(permissionMessage.isEmpty ? "You can change permission in iOS Settings. Alerts are not scheduled yet." : permissionMessage).font(Handoff.body).foregroundStyle(.secondary)
                    case 17:
                        HandoffOnboardingTitle(title: "Just for you.", subtitle: "Keep your financial life private.")
                        Image(systemName: "faceid").font(Handoff.hero).frame(maxWidth: .infinity).padding(.vertical, 32)
                        HandoffEmpty(title: "Face ID app lock", detail: "App locking is not configured in this build. Your device’s biometric enrollment is managed by iOS Settings.", icon: "lock")
                    case 18:
                        HandoffPlanPicker()
                    case 19:
                        HandoffOnboardingTitle(title: "Bring it\nall together.", subtitle: "Your accounts, in one clear view.")
                        HandoffEmpty(title: "Bank connection is not available yet", detail: "You can add accounts manually from Home. No bank has been connected during this setup.", icon: "building.columns")
                    case 20:
                        HandoffOnboardingTitle(title: "Your space\nis taking shape.", subtitle: "Your preferences are saved on this device.")
                        HandoffMark(branded: true).scaleEffect(3).frame(maxWidth: .infinity, minHeight: 140)
                        Text("No bank data is being imported. You can begin with manual records.").font(Handoff.body).foregroundStyle(.secondary)
                    case 21:
                        HandoffOnboardingTitle(title: "One quick look.", subtitle: "Review only what needs your attention.")
                        HandoffEmpty(title: "Nothing to review yet", detail: "There are no imported transactions waiting for a category.", icon: "checkmark.circle")
                    default:
                        HandoffOnboardingTitle(title: name.isEmpty ? "You’re ready." : "You’re ready,\n\(name).", subtitle: "A little clarity starts here.")
                        HandoffEmpty(title: "Your space is ready", detail: "Add your first account, set a budget, or start a savings goal.", icon: "checkmark")
                        Text("No subscription or bank connection has been activated.").font(Handoff.caption).foregroundStyle(.secondary)
                    }
                }.padding(.horizontal, Handoff.margin).padding(.top, step == 1 ? 8 : 12).padding(.bottom, 22).frame(maxWidth: .infinity, alignment: .leading)
            }.scrollDismissesKeyboard(.interactively)
            if step > 0 {
                VStack(spacing: 10) {
                    HandoffPrimaryButton(title: buttonTitle) {
                        if step == 22 { completed = true } else { move(to: step + 1) }
                    }.disabled(step == 9 && name.trimmingCharacters(in: .whitespaces).isEmpty)
                    if step == 1 {
                        Button("Log in") { login = true }.font(Handoff.section).frame(maxWidth: .infinity, minHeight: Handoff.controlHeight).background(Handoff.surface, in: Capsule())
                    }
                }.padding(.horizontal, Handoff.margin).padding(.top, 12).padding(.bottom, 2)
            }
        }
        .background(Color(hex: 0x080908).ignoresSafeArea()).foregroundStyle(Color.primary)
        .preferredColorScheme(appearance == "dark" ? .dark : appearance == "light" ? .light : nil)
        .sheet(isPresented: $login) { CloudSignInView(cloud: cloud) }
        .task {
            #if DEBUG
            if let argument = ProcessInfo.processInfo.arguments.first(where: { $0.hasPrefix("--handoff-onboarding=") }),
               let value = Int(argument.replacingOccurrences(of: "--handoff-onboarding=", with: "")), (0...22).contains(value) { step = value }
            #endif
            if step == 0 {
                try? await Task.sleep(for: .milliseconds(650))
                if !Task.isCancelled { move(to: 1) }
            }
        }
    }
    private var buttonTitle: String {
        switch step {
        case 1: "Create account"
        case 5: "Get started"
        case 6...8: cloud.userID == nil ? "Continue on this device" : "Continue"
        case 16, 17: "Continue"
        case 18: "Continue without purchasing"
        case 19: "Set up manually"
        case 22: "Open Paevos"
        default: "Continue"
        }
    }
    private func move(to value: Int) {
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { step = value }
    }
}

struct HandoffSplash: View {
    var body: some View {
        VStack(spacing: 20) {
            HandoffMark(branded: true).scaleEffect(3)
            Text("Paevos").font(Handoff.title)
        }.frame(maxWidth: .infinity, minHeight: 550)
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
                    Text(".32").font(.system(size: 28, weight: .light)).tracking(-1.1).foregroundStyle(Handoff.sage)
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
            Text("A LOOK INSIDE · 0\(index + 1) / 04").font(.system(size: 10, weight: .bold)).tracking(1.5).foregroundStyle(Handoff.secondary)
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
                Image(systemName: selected ? "checkmark.circle.fill" : symbol).foregroundStyle(selected ? Handoff.sage : Color.secondary)
                VStack(alignment: .leading, spacing: 5) {
                    Text(title).font(Handoff.section)
                    if !subtitle.isEmpty { Text(subtitle).font(Handoff.caption).foregroundStyle(.secondary) }
                }
                Spacer(minLength: 0)
            }.padding(18).frame(maxWidth: .infinity, minHeight: 64, alignment: .leading).handoffSurface(radius: Handoff.fieldRadius)
                .overlay(RoundedRectangle(cornerRadius: Handoff.fieldRadius).strokeBorder(selected ? Handoff.sage : .clear))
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
                        Image(systemName: icon).font(.system(size: 20)).foregroundStyle(selection == title ? Handoff.sage : Handoff.ink)
                        Text(title).font(Handoff.section)
                    }.padding(18).frame(maxWidth: .infinity, minHeight: 80, alignment: .leading)
                        .background(selection == title ? Handoff.sage.opacity(0.1) : Handoff.surface, in: RoundedRectangle(cornerRadius: 17))
                        .overlay(RoundedRectangle(cornerRadius: 17).strokeBorder(selection == title ? Handoff.sage : Handoff.rule))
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
                                        Image(systemName: symbol(for: label)).font(.system(size: 16)).symbolRenderingMode(.multicolor).frame(width: 18)
                                        Text(label).font(.system(size: 14, weight: .medium)).lineLimit(1).minimumScaleFactor(0.8)
                                    }.fixedSize(horizontal: true, vertical: false).padding(.horizontal, 12).frame(height: 38)
                                        .background(selected ? Handoff.sage.opacity(0.2) : Handoff.surface, in: Capsule())
                                        .overlay(Capsule().strokeBorder(selected ? Handoff.sage : .clear))
                                }.buttonStyle(.plain).accessibilityAddTraits(selected ? .isSelected : [])
                            }
                        }
                    }
                }
            }
        }.padding(.top, 12)
    }
}
