import SwiftUI

/// Final v10 tokens. Feature views use these roles and shared surfaces.
enum V10 {
    static let radius: CGFloat = 24
    static let inset: CGFloat = 18
    static let title: CGFloat = 32
    static let number: CGFloat = 52
    static let section: CGFloat = 18
    static let body: CGFloat = 16
    static let label: CGFloat = 14
    static let caption: CGFloat = 12
    static let mint = Color(hex: 0xD7EBDC)
    static let sky = Color(hex: 0xD6E7EE)
    static let peach = Color(hex: 0xF3E3D3)
    static let lime = Color(hex: 0xE3F1C9)
    static let debt = Color(hex: 0xC4583F)
    static let over = Color(hex: 0x8A5426)
    static let blue = Color(hex: 0x7C9AB5)
    static let green = Color(hex: 0x2BA07E)
    static let surface = Color.white
    static let heat = [Color(hex: 0xE3F2E9), Color(hex: 0xBEE3CF), Color(hex: 0x7CC3A0), Color(hex: 0x399B78), P.forest]

    static func heatColor(_ amount: Double, maximum: Double) -> Color {
        guard amount > 0, maximum > 0 else { return heat[0] }
        return heat[min(4, max(0, Int(ceil(amount / maximum * 4))))]
    }
}

struct FinalCard<Content: View>: View {
    var tint: Color = V10.surface
    var padding: CGFloat = 22
    @ViewBuilder var content: Content
    var body: some View {
        content.padding(padding).frame(maxWidth: .infinity, alignment: .leading)
            .background(tint, in: RoundedRectangle(cornerRadius: V10.radius))
            .overlay(RoundedRectangle(cornerRadius: V10.radius).strokeBorder(P.hairline.opacity(0.5), lineWidth: 0.5))
            .shadow(color: P.forest.opacity(0.09), radius: 12, y: 12)
    }
}

struct FinalHeader: View {
    @State private var settings = false
    var body: some View {
        HStack(spacing: 8) {
            ZStack {
                Ellipse().fill(P.mintCoin).frame(width: 20, height: 9).offset(y: -5)
                Ellipse().fill(P.forest).frame(width: 20, height: 9).offset(y: 5)
            }.frame(width: 30, height: 30)
            Text("paevos").pFont(24, .medium)
            Spacer()
            RoundButton(systemName: "line.2.horizontal.decrease") { settings = true }
                .accessibilityLabel("Settings")
        }
        .padding(.horizontal, 6).padding(.top, 5)
        .fullScreenCover(isPresented: $settings) { FinalSettingsView() }
    }
}

struct FinalPushHeader<Trailing: View>: View {
    let title: String
    @ViewBuilder var trailing: Trailing
    @Environment(\.dismiss) private var dismiss
    init(_ title: String, @ViewBuilder trailing: () -> Trailing = { EmptyView() }) {
        self.title = title
        self.trailing = trailing()
    }
    var body: some View {
        HStack {
            RoundButton(systemName: "chevron.left") { dismiss() }.accessibilityLabel("Back")
            Spacer()
            Text(title).pFont(V10.section, .medium)
            Spacer()
            trailing.frame(minWidth: 40)
        }
        .padding(.horizontal, 24).frame(height: 72)
        .background(.ultraThinMaterial)
    }
}

struct FinalSection: View {
    let title: String
    var trailing = ""
    var action: (() -> Void)? = nil
    var body: some View {
        HStack {
            Text(title).pFont(V10.section, .medium)
            Spacer()
            if let action {
                Button(trailing, action: action).pFont(V10.label, color: P.text2)
            } else {
                Text(trailing).pFont(V10.label, color: P.text2)
            }
        }.padding(.horizontal, 8)
    }
}

struct FinalBadge: View {
    let text: String
    var tint = V10.mint
    var ink = P.forest
    var body: some View {
        Text(text).pFont(V10.caption, .medium, color: ink)
            .padding(.horizontal, 12).padding(.vertical, 8).background(tint, in: Capsule())
    }
}

struct FinalPurchaseRow: View {
    let purchase: MintActivityData.Purchase
    let subtitle: String
    var body: some View {
        HStack(spacing: 12) {
            Text(String(purchase.merchant.prefix(1))).pFont(V10.section, .medium)
                .frame(width: 40, height: 40).background(V10.mint, in: RoundedRectangle(cornerRadius: 14))
            VStack(alignment: .leading, spacing: 3) {
                Text(purchase.merchant).pFont(V10.body, .medium)
                Text(subtitle).pFont(V10.caption, color: P.text2)
            }
            Spacer(minLength: 4)
            Text(purchase.amount.formatted(.currency(code: "USD"))).pFont(V10.body)
        }.padding(.vertical, 10)
    }
}

struct FinalDayDetail: View {
    let day: Int
    let data: MintActivityData
    private var purchases: [MintActivityData.Purchase] { data.purchases.filter { $0.day == day } }
    var body: some View {
        PaevosPage {
            ScrollView {
                VStack(spacing: 20) {
                    FinalCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(data.dayLabel(day)).pFont(V10.label, color: P.text2)
                            Text(MintActivityData.money(data.daily.indices.contains(day - 1) ? data.daily[day - 1] : 0))
                                .pFont(V10.number, .extraLight)
                        }
                    }
                    FinalSection(title: "Purchases", trailing: "\(purchases.count)")
                    FinalCard {
                        VStack(spacing: 0) {
                            if purchases.isEmpty {
                                Text("No purchase details available for this day.").pFont(V10.body, color: P.text2)
                            }
                            ForEach(purchases) { purchase in
                                FinalPurchaseRow(purchase: purchase, subtitle: purchase.category.rawValue)
                            }
                        }
                    }
                }.padding(V10.inset)
            }
        }
        .safeAreaInset(edge: .top, spacing: 0) { FinalPushHeader(data.month + " " + String(day)) }
        .toolbar(.hidden, for: .navigationBar)
    }
}
