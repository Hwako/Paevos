import SwiftUI

struct MoneyText: View {
    let value: Double
    var size: CGFloat
    var color: Color = Pv.C.ink
    var centsColor: Color = Pv.C.tertiary

    var body: some View {
        let whole = Int(abs(value).rounded(.down))
        let cents = Int((abs(value) * 100).rounded()) % 100
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text("\(value < 0 ? "−" : "")$\(whole.formatted())")
                .font(.pv(size, .semibold))
                .tracking(-size * 0.055)
                .foregroundStyle(color)
                .contentTransition(.numericText(value: value))
            Text(String(format: ".%02d", cents))
                .font(.pv(size * 0.375, .semibold))
                .foregroundStyle(centsColor)
        }
        .monospacedDigit()
    }
}

struct PvCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Pv.C.surface, in: .rect(cornerRadius: Pv.R.card))
            .overlay(
                RoundedRectangle(cornerRadius: Pv.R.card)
                    .strokeBorder(Pv.C.surfaceBorder, lineWidth: 1)
            )
    }
}

struct HeroBlock<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .foregroundStyle(Pv.C.bg)
            .background(Pv.C.hero, in: .rect(cornerRadius: Pv.R.hero))
            .overlay(alignment: .top) {
                RoundedRectangle(cornerRadius: Pv.R.hero)
                    .strokeBorder(.white.opacity(0.08), lineWidth: 1)
                    .mask(LinearGradient(colors: [.white, .clear], startPoint: .top, endPoint: .center))
            }
    }
}

struct ScoreRing: View {
    let score: Int
    var diameter: CGFloat = 168
    var lineWidth: CGFloat = 12
    @State private var progress: CGFloat = 0

    var body: some View {
        ZStack {
            Circle().stroke(Pv.C.ringTrack, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(Pv.tone(for: score).fill, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .frame(width: diameter, height: diameter)
        .onAppear {
            withAnimation(.easeOut(duration: 1.2).delay(0.15)) {
                progress = CGFloat(score) / 100
            }
        }
    }
}

struct FactorRow: View {
    let name: String
    let score: Int
    let reason: String
    let isOpen: Bool
    let onTap: () -> Void
    @State private var fill: CGFloat = 0

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text(name).font(.pv(15, .semibold)).foregroundStyle(Pv.C.ink)
                    Spacer()
                    Text("\(score)").font(.pv(15, .bold)).foregroundStyle(Pv.tone(for: score).text)
                    Text("/100").font(.pv(12)).foregroundStyle(Pv.C.tertiary)
                }
                .monospacedDigit()
                GeometryReader { geo in
                    Capsule().fill(Pv.C.divider)
                        .overlay(alignment: .leading) {
                            Capsule().fill(Pv.tone(for: score).fill)
                                .frame(width: geo.size.width * fill)
                        }
                }
                .frame(height: 5)
                if isOpen {
                    Text(reason)
                        .font(.pv(13))
                        .foregroundStyle(Pv.C.bodyMuted)
                        .fixedSize(horizontal: false, vertical: true)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityValue("\(score) out of 100")
        .onAppear {
            withAnimation(.easeOut(duration: 0.8).delay(0.3)) { fill = CGFloat(score) / 100 }
        }
    }
}

struct PressStyle: ButtonStyle {
    var scale: CGFloat = 0.96

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct RiseIn: ViewModifier {
    let delay: Double
    @State private var shown = false

    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .offset(y: shown ? 0 : 8)
            .onAppear {
                withAnimation(.spring(duration: 0.5).delay(delay)) { shown = true }
            }
    }
}

extension View {
    func riseIn(_ delay: Double = 0) -> some View { modifier(RiseIn(delay: delay)) }
}

enum PvTab: CaseIterable, Hashable {
    case home, spending, advisor, plan, more

    var symbol: String {
        switch self {
        case .home: "house"
        case .spending: "creditcard"
        case .advisor: "PaevosMark"
        case .plan: "chart.pie"
        case .more: "square.grid.2x2"
        }
    }

    var label: String {
        switch self {
        case .home: "Home"
        case .spending: "Spending"
        case .advisor: "Ask Paevos"
        case .plan: "Plan"
        case .more: "More"
        }
    }
}

// Icon-only floating glass bar from the mockups. Requires the iOS 26 SDK.
// "PaevosMark" and "PaevosMarkMono" are the coin-stack logo exported to the asset catalog.
struct PvTabBar: View {
    @Binding var selection: PvTab

    var body: some View {
        GlassEffectContainer {
            HStack(spacing: 0) {
                ForEach(PvTab.allCases, id: \.self) { tab in
                    let isOn = selection == tab
                    Button {
                        selection = tab
                    } label: {
                        Group {
                            if tab == .advisor {
                                Image(isOn ? "PaevosMark" : "PaevosMarkMono")
                                    .resizable().scaledToFit().frame(width: 28, height: 20)
                            } else {
                                Image(systemName: tab.symbol)
                                    .font(.system(size: 19, weight: isOn ? .semibold : .regular))
                                    .foregroundStyle(isOn ? Pv.C.ink : Pv.C.iconMuted)
                            }
                        }
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(isOn ? Pv.C.ink.opacity(0.08) : .clear, in: .capsule)
                    }
                    .buttonStyle(PressStyle(scale: 0.92))
                    .accessibilityLabel(tab.label)
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
            .padding(5)
            .frame(width: 300, height: 60)
            .glassEffect(.regular, in: .capsule)
        }
        .sensoryFeedback(.selection, trigger: selection)
    }
}
