import SwiftUI

/// Measurements and colors from FinalV13/README.md.
enum MintNavToken {
    static let pillWidth: CGFloat = 300
    static let height: CGFloat = 58
    static let radius: CGFloat = 29
    static let inset: CGFloat = 18
    static let icon: CGFloat = 22
    static let dot: CGFloat = 4
    static let inactive = Color(hex: 0x8FA39B)
}

/// A single, persistent white pill. Destination IDs retain the app's existing
/// bindings while display order follows Home, Activity, Goals, Ask.
struct PaevosTabBar: View {
    @Binding var selection: Int
    private let tabs = [
        Item(id: 0, title: "Home", symbol: "house"),
        Item(id: 2, title: "Activity", symbol: "text.alignleft"),
        Item(id: 3, title: "Goals", symbol: "target"),
        Item(id: 1, title: "Ask Paevos", symbol: nil)
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs) { item in
                Button { selection = item.id } label: {
                    ZStack {
                        if let symbol = item.symbol {
                            Image(systemName: symbol)
                                .font(.system(size: MintNavToken.icon, weight: .regular))
                                .foregroundStyle(selection == item.id ? P.forest : MintNavToken.inactive)
                        } else {
                            VStack(spacing: 0) {
                                Ellipse().fill(P.mintCoin).frame(width: 19, height: 9)
                                Ellipse().fill(P.forest).frame(width: 19, height: 9)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: MintNavToken.height)
                    .overlay(alignment: .bottom) {
                        Circle()
                            .fill(selection == item.id ? P.forest : .clear)
                            .frame(width: MintNavToken.dot, height: MintNavToken.dot)
                            .padding(.bottom, 6)
                    }
                    .contentShape(Rectangle())
                }
                .accessibilityLabel(item.title)
                .accessibilityAddTraits(selection == item.id ? [.isSelected] : [])
                .accessibilityIdentifier(item.id == 1 ? "tab-ask" : "tab-" + item.title.lowercased())
            }
        }
        .padding(.horizontal, 8)
        .frame(width: MintNavToken.pillWidth, height: MintNavToken.height)
        .background(.white, in: RoundedRectangle(cornerRadius: MintNavToken.radius))
        .overlay(RoundedRectangle(cornerRadius: MintNavToken.radius).strokeBorder(P.hairline.opacity(0.4), lineWidth: 0.5))
        .shadow(color: P.forest.opacity(0.16), radius: 12, y: 10)
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: selection)
    }

    private struct Item: Identifiable {
        let id: Int
        let title: String
        let symbol: String?
    }
}

#Preview("V13 navigation") {
    PaevosPage {
        VStack(spacing: 24) {
            PaevosTabBar(selection: .constant(0))
            PaevosTabBar(selection: .constant(2))
            PaevosTabBar(selection: .constant(3))
            PaevosTabBar(selection: .constant(1))
        }.frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
