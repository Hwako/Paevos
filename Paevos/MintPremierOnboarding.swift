import SwiftUI

private enum OnboardingStyle {
    static let accent = Color(red: 0.325, green: 0.776, blue: 0.635)
    static let line = Color.primary.opacity(0.10)
    static let secondary = Color.secondary
}

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var completed = false
    @AppStorage("onboardingName") private var name = ""
    @AppStorage("onboardingGoal") private var goal = ""
    @State private var step = 0
    @State private var draw = false
    @State private var plan = "Base"
    @State private var yearly = false
    @Environment(\.colorScheme) private var scheme
    private let goals = ["See where my money goes", "Save for something big", "Pay down what I owe", "Build more breathing room"]

    var body: some View {
        ZStack {
            (scheme == .dark ? Color.black : Color(white: 0.97)).ignoresSafeArea()
            VStack(alignment: .leading, spacing: 0) {
                if step > 0 {
                    Button { withAnimation { step -= 1 } } label: {
                        Image(systemName: "arrow.left").font(.system(size: 20, weight: .medium)).frame(width: 44, height: 44, alignment: .leading)
                    }.accessibilityLabel("Back")
                }
                switch step {
                case 0: welcome
                case 1...4: tour
                case 5: identity
                case 6: goalsPage
                case 7: pricing
                default: availability
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 14)
        }
        .foregroundStyle(Color.primary)
    }

    private var welcome: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) { mark.frame(width: 22, height: 20); Text("Welcome to Paevos").font(.subheadline).foregroundStyle(.secondary) }
            Text("Feel good about\nyour money.").font(.system(size: 36, weight: .bold)).tracking(-1.2).padding(.top, 20)
            Spacer(minLength: 10)
            VStack(spacing: 8) {
                Text("TOTAL CASH · EXAMPLE").font(.system(size: 10, weight: .medium)).tracking(1.5).foregroundStyle(.secondary)
                Text("$5,106.32").font(.system(size: 46, weight: .light)).tracking(-2).monospacedDigit()
                Text("Example balance").font(.caption).foregroundStyle(.secondary)
                OnboardingGraph(progress: draw ? 1 : 0).stroke(Color.primary, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)).frame(height: 150).padding(.horizontal, -24).padding(.top, 6)
            }.accessibilityElement(children: .combine)
            Spacer(minLength: 10)
            primary("Get started") { withAnimation { step = 1 } }
        }.onAppear { withAnimation(.easeOut(duration: 2.5)) { draw = true } }
    }
    private var tour: some View {
        let titles = ["Your money,\nall together.", "A budget that\nmoves with you.", "Make room for\nwhat matters.", "A little clarity,\non demand."]
        let subtitles = ["See your accounts, balances and upcoming bills in one clear view.", "See your month at a glance, then adjust each category to fit your life.", "Keep savings goals and debt payoff in view, with a clear path forward.", "Ask about a purchase, upcoming bills, or the goals you’re working toward."]
        let labels = ["TOTAL CASH · EXAMPLE", "LEFT TO SPEND · EXAMPLE", "SAVED · EXAMPLE", "ASK ABOUT YOUR MONEY"]
        let values = ["$5,106.32", "$596", "$2,260", "What’s on your mind?"]
        return VStack(alignment: .leading, spacing: 12) {
            HStack { Text("A LOOK INSIDE · 0\(step) / 04").font(.caption.weight(.semibold)).tracking(1.2).foregroundStyle(.secondary); Spacer(); Button("Skip") { withAnimation { step = 5 } }.foregroundStyle(.primary) }.padding(.top, 24)
            Text(titles[step - 1]).font(.system(size: 32, weight: .bold)).tracking(-1)
            Text(subtitles[step - 1]).foregroundStyle(.secondary)
            Spacer(minLength: 12)
            VStack(alignment: .leading, spacing: 14) {
                Text(labels[step - 1]).font(.caption2.weight(.medium)).tracking(1.1).foregroundStyle(.secondary)
                Text(values[step - 1]).font(.system(size: step == 4 ? 24 : 37, weight: step == 4 ? .semibold : .light)).monospacedDigit()
                if step == 1 {
                    OnboardingGraph(progress: draw ? 1 : 0).stroke(Color.primary, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round)).frame(height: 92)
                } else if step == 2 {
                    ForEach(["Groceries", "Dining & coffee", "Entertainment"], id: \.self) { title in HStack { Text(title); Spacer(); Image(systemName: "chevron.right").foregroundStyle(.secondary) }.font(.subheadline); Rectangle().fill(Color.primary.opacity(0.1)).frame(height: 2) }
                } else if step == 3 {
                    ForEach(["Emergency fund", "Paying down"], id: \.self) { title in HStack { Image(systemName: "circle"); Text(title); Spacer(); Image(systemName: "chevron.right") }.font(.subheadline); Rectangle().fill(Color.primary.opacity(0.1)).frame(height: 2) }
                } else {
                    Text("Your money, a little clearer.").font(.subheadline).foregroundStyle(.secondary)
                    ForEach(["What bills are coming up?", "Where could I cut back?"], id: \.self) { Text($0).font(.subheadline); Divider() }
                }
            }.padding(22).frame(maxWidth: .infinity, minHeight: 230, alignment: .topLeading).background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 22))
            HStack(spacing: 7) { ForEach(1...4, id: \.self) { i in Capsule().fill(i == step ? Color.primary : Color.primary.opacity(0.18)).frame(width: i == step ? 22 : 6, height: 6) } }.frame(maxWidth: .infinity).padding(.top, 10)
            Spacer(minLength: 12)
            primary(step == 4 ? "Get started" : "Continue") { withAnimation { step += 1 } }
        }.onAppear { draw = false; withAnimation(.easeOut(duration: 0.8)) { draw = true } }
    }
    private var identity: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("What should we call you?").font(.system(size: 32, weight: .bold)).tracking(-1).padding(.top, 32)
            Text("You can change this later.").foregroundStyle(.secondary)
            TextField("First name", text: $name).textContentType(.givenName).padding(16).background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 16)).padding(.top, 16)
            Spacer()
            primary("Continue") { withAnimation { step = 6 } }.disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
        }
    }
    private var goalsPage: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("What brings you here?").font(.system(size: 32, weight: .bold)).tracking(-1).padding(.top, 32)
            Text("Choose what matters most right now.").foregroundStyle(.secondary)
            ForEach(goals, id: \.self) { item in
                Button { goal = item } label: {
                    HStack { Text(item).font(.body.weight(.semibold)); Spacer(); if goal == item { Image(systemName: "checkmark") } }
                        .padding(18).frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
                        .background(Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 16))
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(goal == item ? Color.primary : OnboardingStyle.line, lineWidth: 1))
                }.buttonStyle(.plain)
            }.padding(.top, 4)
            Spacer()
            primary("Continue") { withAnimation { step = 7 } }.disabled(goal.isEmpty)
        }
    }
    private var pricing: some View {
        let amount = plan == "Base" ? (yearly ? "$49.99" : "$5.99") : (yearly ? "$79.99" : "$9.99")
        return VStack(alignment: .leading, spacing: 14) {
            Text("Choose your plan.").font(.system(size: 32, weight: .bold)).tracking(-1).padding(.top, 16)
            Text("The right fit for your money.").foregroundStyle(.secondary)
            Picker("Billing period", selection: $yearly) { Text("Monthly").tag(false); Text("Yearly").tag(true) }.pickerStyle(.segmented)
            planCard("Base", yearly ? "$49.99 / year" : "$5.99 / month", "Up to 3 bank connections\nBudgets, goals and unlimited Afford it\nAbout 100 Ask questions per month")
            planCard("Pro", yearly ? "$79.99 / year" : "$9.99 / month", "More bank connections\nDebt planner and investments\nUnlimited Ask and longer history")
            Text("Pro connection limit to be confirmed.").font(.caption).foregroundStyle(.secondary)
            Spacer(minLength: 8)
            Text("Billed \(amount) today, then \(yearly ? "yearly" : "monthly"). Cancel anytime.").font(.caption).foregroundStyle(.secondary).frame(maxWidth: .infinity)
            primary("Continue with \(plan)") { withAnimation { step = 8 } }
            Text("Preview only · no purchase will be made").font(.caption).foregroundStyle(.secondary).frame(maxWidth: .infinity)
        }
    }
    private func planCard(_ name: String, _ price: String, _ detail: String) -> some View {
        Button { plan = name } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack { Text(name).font(.headline); Spacer(); Text(price).font(.subheadline.weight(.semibold)) }
                Text(detail).font(.caption).foregroundStyle(.secondary).lineSpacing(4).multilineTextAlignment(.leading)
            }.padding(16).frame(maxWidth: .infinity, alignment: .leading).background(Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 16)).overlay(RoundedRectangle(cornerRadius: 16).stroke(plan == name ? Color.primary : OnboardingStyle.line, lineWidth: 1))
        }.buttonStyle(.plain)
    }
    private var availability: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Your setup").font(.system(size: 32, weight: .bold)).tracking(-1).padding(.top, 32)
            Text("Your plan is ready. Connect your accounts to see your money together.").foregroundStyle(.secondary).lineSpacing(4)
            Spacer()
            primary("Open Paevos") { completed = true }
        }
    }
    private var mark: some View {
        VStack(alignment: .leading, spacing: 3) {
            Capsule().fill(OnboardingStyle.accent).frame(width: 17, height: 5)
            Capsule().fill(scheme == .dark ? Color.white : Color(red: 0.03, green: 0.35, blue: 0.39)).frame(width: 17, height: 5).offset(x: 5)
        }
    }
    private func tourRow(_ icon: String, _ title: String, _ detail: String) -> some View {
        HStack(spacing: 16) { Image(systemName: icon).font(.system(size: 20)).frame(width: 28); VStack(alignment: .leading, spacing: 4) { Text(title).font(.headline); Text(detail).font(.subheadline).foregroundStyle(.secondary) } }
    }
    private func primary(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { Text(title).font(.body.weight(.semibold)).frame(maxWidth: .infinity).frame(height: 54).foregroundStyle(scheme == .dark ? Color.black : Color.white).background(scheme == .dark ? Color.white : Color.black, in: Capsule()) }.buttonStyle(.plain)
    }
}

private struct OnboardingGraph: Shape {
    var progress: CGFloat
    var animatableData: CGFloat { get { progress } set { progress = newValue } }
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.height * 0.75))
        path.addCurve(to: CGPoint(x: rect.width * 0.38, y: rect.height * 0.62), control1: CGPoint(x: rect.width * 0.15, y: rect.height * 0.22), control2: CGPoint(x: rect.width * 0.22, y: rect.height * 1.05))
        path.addCurve(to: CGPoint(x: rect.width * 0.66, y: rect.height * 0.42), control1: CGPoint(x: rect.width * 0.49, y: rect.height * 0.42), control2: CGPoint(x: rect.width * 0.48, y: rect.height * 0.16))
        path.addCurve(to: CGPoint(x: rect.width, y: rect.height * 0.12), control1: CGPoint(x: rect.width * 0.82, y: rect.height * 0.60), control2: CGPoint(x: rect.width * 0.76, y: rect.height * 0.10))
        return path.trimmedPath(from: 0, to: progress)
    }
}
