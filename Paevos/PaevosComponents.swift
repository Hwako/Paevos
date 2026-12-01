import SwiftUI

// MARK: - Coin (brand mark and Ask tab icon). 24 x 24 grid.

struct CoinMark: View {
    var size: CGFloat = 22
    var body: some View {
        let s = size / 24
        ZStack {
            Ellipse().fill(P.lime).frame(width: 14 * s, height: 6.4 * s).offset(y: -3 * s)
            Ellipse().fill(P.mintCoin).frame(width: 14 * s, height: 6.4 * s).offset(y: 2 * s)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Round white button (menu, back). 40 x 40.

struct RoundButton: View {
    let systemName: String
    var action: () -> Void = {}
    var body: some View {
        Button(action: action) {
            Group {
                if systemName == "line.2.horizontal.decrease" {
                    Path { path in
                        path.move(to: CGPoint(x: 3, y: 6))
                        path.addLine(to: CGPoint(x: 17, y: 6))
                        path.move(to: CGPoint(x: 7, y: 14))
                        path.addLine(to: CGPoint(x: 17, y: 14))
                    }
                    .stroke(style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
                    .frame(width: 20, height: 20)
                } else {
                    Image(systemName: systemName)
                }
            }
                .font(.system(size: 17, weight: .regular))
                .foregroundStyle(P.text)
                .frame(width: 40, height: 40)
                .background(Circle().fill(Color.white))
                .shadow(color: Color(hex: 0x0F2F2A, opacity: 0.30), radius: 7, x: 0, y: 6)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Section header: 19 / 500 / -0.02em, right text 13.5 / 500 forest

struct SectionHeader: View {
    let title: String
    var right: String = ""
    var rightAction: (() -> Void)? = nil
    var top: CGFloat = 26
    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title).pFont(19, .medium, tracking: -0.02)
            Spacer()
            if !right.isEmpty {
                if let rightAction {
                    Button(action: rightAction) { Text(right).pFont(13.5, .medium, color: P.forest) }
                        .buttonStyle(.plain)
                } else {
                    Text(right).pFont(13.5, .medium, color: P.forest)
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, top)
    }
}

// MARK: - List row (icon ring 36, name 16/500, subline 12.5, amount 16)

struct RowGlyph: View {
    let systemName: String
    var gold = false
    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: 15, weight: .light))
            .foregroundStyle(gold ? P.goldText : P.text)
            .frame(width: 36, height: 36)
            .overlay(Circle().strokeBorder(gold ? P.gold : P.hairline, lineWidth: 1))
    }
}

struct ListRow: View {
    let glyph: String
    let name: String
    let sub: String
    let amount: String
    var gold = false
    var first = false
    var body: some View {
        VStack(spacing: 0) {
            if !first { Rectangle().fill(P.hairline).frame(height: 0.5) }
            HStack(spacing: 13) {
                RowGlyph(systemName: glyph, gold: gold)
                VStack(alignment: .leading, spacing: 2) {
                    Text(name).pFont(16, .medium)
                    Text(sub).pFont(12.5, .regular, color: P.text2)
                }
                Spacer(minLength: 8)
                Text(amount).pFont(16, .regular).lineLimit(1)
            }
            .padding(.vertical, 11)
        }
    }
}

// MARK: - Note with gold rule

struct GoldRuleNote: View {
    let text: String
    var size: CGFloat = 14.5
    var color: Color = P.text
    var body: some View {
        Text(text)
            .pFont(size, .regular, color: color)
            .lineSpacing(size * 0.45 - 4) // line height about 1.45
            .padding(.leading, 14)
            .overlay(alignment: .leading) { Rectangle().fill(P.gold).frame(width: 2) }
            .fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: - Ask pill

struct AskPill: View {
    var placeholder = "Ask about this week"
    var height: CGFloat = 52
    var body: some View {
        HStack {
            Text(placeholder).pFont(15, .regular, color: P.placeholder)
            Spacer()
            CoinMark(size: 22)
                .frame(width: 40, height: 40)
                .background(Circle().fill(P.forestGradient))
                .overlay(Circle().strokeBorder(P.gold.opacity(0.5), lineWidth: 1))
        }
        .padding(.leading, 18).padding(.trailing, 6)
        .frame(height: height)
        .background(Capsule().fill(Color.white.opacity(0.6)))
        .overlay(Capsule().strokeBorder(P.hairline, lineWidth: 1))
    }
}

