import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var step = 0
    @State private var linked = false
    @State private var goals: Set<String> = ["Emergency fund", "Pay off debt"]

    var body: some View {
        ZStack(alignment: .bottom) {
            Pv.C4.heroGradient.ignoresSafeArea()
            if step == 0 { OnboardingWelcome() } else { OnboardingStep(step: step, linked: linked, goals: $goals) }
            VStack(spacing: 10) {
                Button(buttonTitle) { advance() }
                    .font(Pv.font(17, .semibold))
                    .foregroundStyle(step == 0 ? Pv.C4.heroBottom : Pv.C4.heroText)
                    .frame(maxWidth: .infinity, height: 54)
                    .background(step == 0 ? Pv.C4.heroText : Pv.C4.heroBottom, in: Capsule())
                if step == 1 { Button(linked ? "Add another later" : "Add by hand instead") { advance() }.font(Pv.font(15, .semibold)).foregroundStyle(Pv.C.ink2) }
                else if step == 0 { Text("I already have an account").font(Pv.font(14, .semibold)).foregroundStyle(Pv.C4.heroText2) }
            }
            .padding(.horizontal, 24).padding(.bottom, 34)
        }
        .preferredColorScheme(.light)
    }

    private var buttonTitle: String {
        switch step { case 0: "Get started"; case 1: linked ? "Continue" : "Connect a bank ↗"; case 2: "Use this plan"; case 3: "Continue"; default: "Open Paevos" }
    }
    private func advance() {
        if step == 1 && !linked { withAnimation { linked = true }; return }
        if step == 4 { hasCompletedOnboarding = true } else { withAnimation(.easeOut(duration: 0.25)) { step += 1 } }
    }
}

private struct OnboardingWelcome: View {
    var body: some View {
        VStack(alignment: .leading) {
            HStack(spacing: 10) { PvCoinMark(size: 22, dark: true).frame(width: 38, height: 38).background(Pv.C4.heroText, in: Circle()); Text("Paevos").font(Pv.font(21, .semibold)).foregroundStyle(Pv.C4.heroText) }
            .padding(.top, 62)
            OnboardingCardFan().padding(.top, 70)
            Spacer()
            Text("Know where your ") + Text("money").background(Pv.C4.gold.opacity(0.60), in: RoundedRectangle(cornerRadius: 3)) + Text(" is.")
            Text("Budgets and goals that fit what you really spend. Simple, and it stays that way.").font(Pv.font(17)).foregroundStyle(Pv.C4.heroText2).padding(.top, 14)
        }
        .font(Pv.font(42, .semibold)).tracking(-1.3).foregroundStyle(Pv.C4.heroText)
        .padding(.horizontal, 28).padding(.bottom, 132)
    }
}

private struct OnboardingCardFan: View {
    var body: some View {
        ZStack { OnboardingCard(color: Pv.C.slate).rotationEffect(.degrees(10)).offset(x: 82, y: -18); OnboardingCard(color: Pv.C.marine).rotationEffect(.degrees(-8)).offset(x: -45, y: -26); OnboardingCard(color: Pv.C.ink).rotationEffect(.degrees(4)).offset(x: 60, y: 70) }.frame(height: 230)
    }
}

private struct OnboardingCard: View { let color: Color; var body: some View { RoundedRectangle(cornerRadius: 18).fill(color).frame(width: 210, height: 132).overlay(alignment: .bottomLeading) { Text("Checking ···2210").font(Pv.font(12, .semibold)).foregroundStyle(Pv.C4.heroText).padding(16) } } }

private struct OnboardingStep: View {
    let step: Int; let linked: Bool; @Binding var goals: Set<String>
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack { Image(systemName: "chevron.left").foregroundStyle(Pv.C4.heroText); ForEach(0..<5, id: \.self) { item in Capsule().fill(item <= step ? Pv.C4.gold : Pv.C4.heroText.opacity(0.18)).frame(height: 3) } }.padding(.top, 66).padding(.horizontal, 24)
            VStack(alignment: .leading, spacing: 10) { Text(title).font(Pv.font(34, .semibold)).tracking(-1); Text(subtitle).font(Pv.font(16)).foregroundStyle(Pv.C4.heroText2); if step == 1 && linked { Text("✓ Chase connected · 2 accounts found").font(Pv.font(14, .semibold)).foregroundStyle(Pv.C4.goldLight).padding(.top, 10) } }.padding(.horizontal, 26).padding(.top, 28)
            VStack(alignment: .leading, spacing: 14) { content }.padding(24).padding(.bottom, 150).background(Pv.C4.sheetTop, in: UnevenRoundedRectangle(topLeadingRadius: 34, topTrailingRadius: 34)).padding(.top, 28)
            Spacer()
        }
    }
    private var title: String { ["", "Connect your accounts", "Here’s a plan that fits", "What are you working toward?", "You’re set, Hamza."][step] }
    private var subtitle: String { ["", "So Paevos can see what you actually spend.", "Built from your last three months. Drag to change it later.", "Pick any. You can change these later.", "Here’s what I set up."][step] }
    @ViewBuilder private var content: some View {
        if step == 1 { ForEach([("eye", "Read-only", "Paevos can see balances and spending. It can’t move money."), ("lock", "Private", "You sign in on your bank’s page. We never see your password."), ("checkmark", "Yours", "Disconnect any time in Settings.")], id: \.1) { item in HStack { Image(systemName: item.0).foregroundStyle(Pv.C4.goldText).frame(width: 40, height: 40).background(Pv.C4.gold.opacity(0.18), in: RoundedRectangle(cornerRadius: 13)); VStack(alignment: .leading) { Text(item.1).font(Pv.font(16, .semibold)); Text(item.2).font(Pv.font(14)).foregroundStyle(Pv.C.ink2) } } }; Text("Bank connection by Plaid.").font(Pv.font(12)).foregroundStyle(Pv.C.ink3) }
        else if step == 2 { Text("$1,910 to plan after bills.").font(Pv.font(18, .semibold)); Text("$1,390 is what you usually spend. The rest goes to goals.").font(Pv.font(14)).foregroundStyle(Pv.C.ink2) }
        else if step == 3 { FlowLayout(items: ["Emergency fund", "Pay off debt", "A trip", "Retirement", "A big purchase", "Just track spending"], selections: $goals) }
        else { Text("YOUR FIRST READ").font(Pv.font(11, .semibold)).tracking(1.1).foregroundStyle(Pv.C4.goldText); Text("You usually spend about $1,390 a month. That leaves $520 for goals.").font(Pv.font(19, .semibold)).padding(16).background(Pv.C4.goldWash, in: RoundedRectangle(cornerRadius: 20)); Text("✓ 2 accounts connected\n✓ Plan set: $1,390 spending, $520 to goals\n✓ \(goals.count) goals started").font(Pv.font(16)).lineSpacing(10) }
    }
}

private struct FlowLayout: View { let items: [String]; @Binding var selections: Set<String>; var body: some View { FlowLayoutBody(items: items, selections: $selections) } }
private struct FlowLayoutBody: View { let items: [String]; @Binding var selections: Set<String>; var body: some View { VStack(alignment: .leading, spacing: 10) { ForEach(items, id: \.self) { item in Button(item) { if selections.contains(item) { selections.remove(item) } else { selections.insert(item) } }.font(Pv.font(16, .semibold)).foregroundStyle(selections.contains(item) ? Pv.C4.heroText : Pv.C.ink).padding(.horizontal, 18).frame(height: 46).background(selections.contains(item) ? Pv.C4.heroBottom : Pv.C4.sheetTop, in: Capsule()).overlay(Capsule().stroke(Pv.C.ink.opacity(0.15), lineWidth: selections.contains(item) ? 0 : 1)) } } }
}
