import SwiftUI

// MARK: - Color

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: opacity)
    }
}

/// Every color, in one place. Values come from tokens.json.
enum P {
    static let text = Color(hex: 0x0F2F2A)
    static let text2 = Color(hex: 0x6C8079)
    static let placeholder = Color(hex: 0x5E726C)
    static let forest = Color(hex: 0x0E3B33)
    static let lime = Color(hex: 0xB7DE8A)
    static let gold = Color(hex: 0x53C6A2)
    static let goldText = Color(hex: 0x0E3B33)
    static let goldLight = Color(hex: 0xB7DE8A)
    static let mintCoin = Color(hex: 0x53C6A2)
    static let chartGreen = Color(hex: 0x2F6B4C)
    static let positive = Color(hex: 0x2F7A55)
    static let hairline = Color(hex: 0x0F2F2A, opacity: 0.14)
    static let track = Color(hex: 0x0F2F2A, opacity: 0.10)
    static let darkHairline = Color.white.opacity(0.16)

    /// 160deg: #15493E 0%, #0B3029 55%, #08251F 100%
    static let forestGradient = LinearGradient(
        stops: [
            .init(color: Color(hex: 0x15493E), location: 0),
            .init(color: Color(hex: 0x0B3029), location: 0.55),
            .init(color: Color(hex: 0x08251F), location: 1)
        ],
        startPoint: UnitPoint(x: 0.3, y: 0),
        endPoint: UnitPoint(x: 0.7, y: 1))
}

// MARK: - Font (Outfit)

enum OutfitWeight {
    case extraLight, light, regular, medium, semiBold
    /// The bundled file is Outfit's variable font. Asking for individual
    /// PostScript faces silently falls back to San Francisco on some devices,
    /// which made otherwise well-spaced screens feel noticeably less refined.
    var systemWeight: Font.Weight {
        switch self {
        case .extraLight: return .ultraLight
        case .light: return .light
        case .regular: return .regular
        case .medium: return .medium
        case .semiBold: return .semibold
        }
    }

    /// Kept as a single family name for chart labels built in `Canvas`.
    var fontName: String { "Outfit" }
}

extension View {
    /// size in pt, tracking in em (default -0.01em), tabular digits on.
    func pFont(_ size: CGFloat,
               _ weight: OutfitWeight = .regular,
               tracking: CGFloat = -0.01,
               color: Color = P.text) -> some View {
        self
            .font(.custom("Outfit", size: size).weight(weight.systemWeight))
            .tracking(tracking * size)
            .monospacedDigit()
            .foregroundStyle(color)
    }
}

// MARK: - Page background (same on every screen)

struct PaevosPage<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        ZStack(alignment: .topLeading) {
            // 170deg: #F1F7EE 0%, #E4EFE2 45%, #D6E5D6 100%
            LinearGradient(
                stops: [
                    .init(color: Color(hex: 0xF2F8EF), location: 0),
                    .init(color: Color(hex: 0xE2EEE1), location: 0.45),
                    .init(color: Color(hex: 0xD4E5D6), location: 1)
                ],
                startPoint: UnitPoint(x: 0.4, y: 0),
                endPoint: UnitPoint(x: 0.6, y: 1))
                .ignoresSafeArea()

            content
        }
        .foregroundStyle(P.text)
    }
}
