import SwiftUI

/// Home, screen 01. Build every other screen from the same components in PaevosComponents.swift.
/// Replace the sample values with real data. Layout, sizes and copy must stay as written.
struct MintPremierHomeView: View {
    @Binding var tab: Int
    @State private var showTransactions = false

    var body: some View {
        PaevosPage {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    header
                    Text("Thursday, Nov 12")
                        .pFont(14, .regular, color: P.text2)
                        .padding(.horizontal, 24).padding(.top, 14)
                    hero.padding(.horizontal, 18).padding(.top, 12)
                    comingUp
                    november
                    recent
                    thisWeek
                    Button { tab = 1 } label: { AskPill(placeholder: "Can I afford it?") }
                        .buttonStyle(.plain).padding(.horizontal, 24).padding(.top, 26)
                    Text("Synced just now")
                        .pFont(12.5, .regular, color: P.text2)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 16).padding(.bottom, 140)
                }
            }
        }
        .overlay(alignment: .bottom) { PaevosTabBar(selection: $tab).padding(.bottom, MintNavToken.inset) }
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(isPresented: $showTransactions) {
            MintTransactionsView(data: .designFixture, tab: Binding(get: { 2 }, set: { newTab in
                if newTab == 0 { showTransactions = false }
                else { tab = newTab }
            }))
        }
    }

    // 4.1 header: logo left, menu right. Content starts 64 pt from the top of the 844 frame (safe area + 5).
    private var header: some View {
        HStack {
            HStack(spacing: 8) {
                CoinMark(size: 22)
                Text("paevos").pFont(21, .medium, tracking: -0.03)
            }
            Spacer()
            RoundButton(systemName: "line.2.horizontal.decrease") // swap for the two-line menu glyph in ICONS.md
        }
        .padding(.horizontal, 22).padding(.top, 5)
    }

    // 4.4 hero card
    private var hero: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text("Checking ••2210").pFont(14, .regular, color: .white.opacity(0.65))
                Spacer()
                Text("Up $88 this week").pFont(13.5, .regular, color: P.lime)
            }
            Text("$3,418")
                .pFont(54, .extraLight, tracking: -0.05, color: .white)
                .padding(.top, 2)
            HeroLineChart().padding(.top, 16)
            Rectangle().fill(P.darkHairline).frame(height: 0.5).padding(.top, 12)
            HStack(alignment: .firstTextBaseline) {
                HStack(spacing: 4) {
                    Text("All accounts").pFont(13.5, .regular, color: .white.opacity(0.6))
                    Text("$5,908").pFont(13.5, .medium, color: .white)
                }
                Spacer()
                HStack(spacing: 4) {
                    Text("You owe").pFont(13.5, .regular, color: .white.opacity(0.6))
                    Text("$1,057").pFont(13.5, .medium, color: P.goldLight)
                }
            }
            .padding(.top, 13)
        }
        .padding(.top, 22).padding(.horizontal, 22).padding(.bottom, 18)
        .background(RoundedRectangle(cornerRadius: 32, style: .continuous).fill(P.forestGradient))
        .overlay(RoundedRectangle(cornerRadius: 32, style: .continuous).strokeBorder(P.gold.opacity(0.4), lineWidth: 1))
        .shadow(color: Color(hex: 0x0A2E28, opacity: 0.7), radius: 18, x: 0, y: 28)
    }

    private var comingUp: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(title: "Coming up", right: "All bills")
            VStack(spacing: 0) {
                ListRow(glyph: "checkmark.shield", name: "Car insurance", sub: "Tomorrow • Checking after $3,276", amount: "−$142", gold: true, first: true)
                ListRow(glyph: "doc.text", name: "Spotify", sub: "Sun, Nov 15", amount: "−$12")
                ListRow(glyph: "iphone", name: "Phone", sub: "Tue, Nov 17", amount: "−$58")
            }
            .padding(.horizontal, 24).padding(.top, 2)
            HStack(spacing: 4) {
                Spacer()
                Text("Around $83 a day until payday.").pFont(13.5, .regular, color: P.text2)
                Text("See how").pFont(14.5, .medium, color: P.forest)
            }
            .padding(.horizontal, 24).padding(.top, 4)
        }
    }

    private var november: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text("November").pFont(19, .medium, tracking: -0.02)
                Spacer()
                Text("$36 under plan").pFont(13.5, .regular, color: P.text2)
            }
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("$604").pFont(34, .extraLight, tracking: -0.04)
                Text("of $1,600").pFont(14, .regular, tracking: 0, color: P.text2)
            }
            .padding(.top, 6)
            CushionChart().padding(.top, 16)
            Text("Your cushion against an even pace of $53 a day. Big days on Nov 8 and Nov 12 ate into it. At your current pace it grows to about $90.")
                .pFont(13, .regular, color: P.text2)
                .lineSpacing(13 * 0.45 - 4)
                .padding(.top, 10)
        }
        .padding(.horizontal, 24).padding(.top, 26)
    }

    private var recent: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(title: "Recent", right: "See all", rightAction: { showTransactions = true })
            VStack(spacing: 0) {
                ListRow(glyph: "fork.knife", name: "Starbucks", sub: "Dining • Pending", amount: "−$12.00", first: true)
                ListRow(glyph: "cart", name: "Ralphs", sub: "Groceries • Thu", amount: "−$38.20")
                ListRow(glyph: "fork.knife", name: "Chipotle", sub: "Dining • Wed", amount: "−$18.40")
            }
            .padding(.horizontal, 24).padding(.top, 2)
        }
    }

    private var thisWeek: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text("This week").pFont(19, .medium, tracking: -0.02)
                Spacer()
                Text("Mon to Thu").pFont(13.5, .regular, color: P.text2)
            }
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text("$172").pFont(34, .extraLight, tracking: -0.04)
                Text("$102 less than $274").pFont(14, .regular, color: P.text2)
            }
            .padding(.top, 6)
            GoldRuleNote(text: "Dining drove it. Two meals out, $30, against five, $96. At this pace Dining ends November near $260, under your $300.")
                .padding(.top, 12)
        }
        .padding(.horizontal, 24).padding(.top, 26)
    }
}

#Preview {
    MintPremierHomeView(tab: .constant(0))
}
