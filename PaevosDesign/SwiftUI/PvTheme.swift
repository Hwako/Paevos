import SwiftUI

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}

enum Pv {
    enum C {
        static let bg = Color(hex: 0xF2F1EC)
        static let surface = Color.white
        static let surfaceBorder = Color(hex: 0x102A30, opacity: 0.06)
        static let control = Color(hex: 0xE6E5DF)
        static let divider = Color(hex: 0xEEEDE8)
        static let ringTrack = Color(hex: 0xE3E2DC)

        static let ink = Color(hex: 0x102A30)
        static let secondary = Color(hex: 0x56676B)
        static let tertiary = Color(hex: 0x8A9799)
        static let iconMuted = Color(hex: 0x6B7A7E)
        static let bodyMuted = Color(hex: 0x3F5054)

        static let hero = Color(hex: 0x0E2F31)
        static let heroSecondary = Color(hex: 0x9FBDB6)
        static let heroCents = Color(hex: 0x6F8F88)
        static let heroBody = Color(hex: 0xD7E6E2)

        static let teal = Color(hex: 0x087E8B)
        static let deepTeal = Color(hex: 0x075B63)
        static let seafoam = Color(hex: 0x53C6A2)
        static let barIdle = Color(hex: 0x9DB3AE)

        static let accounts: [Color] = [
            Color(hex: 0x1E4A4F), Color(hex: 0x163E43),
            Color(hex: 0x113438), Color(hex: 0x0E2F31)
        ]
    }

    struct Tone {
        let fill: Color
        let text: Color
    }

    static func tone(for score: Int) -> Tone {
        switch score {
        case 70...: Tone(fill: Color(hex: 0x168A61), text: Color(hex: 0x0E6B4A))
        case 40..<70: Tone(fill: Color(hex: 0xC98A1E), text: Color(hex: 0x8A6212))
        default: Tone(fill: Color(hex: 0xD95C4F), text: Color(hex: 0xA8392D))
        }
    }

    enum R {
        static let hero: CGFloat = 26
        static let card: CGFloat = 22
        static let account: CGFloat = 18
    }

    enum S {
        static let cardMargin: CGFloat = 16
        static let headerMargin: CGFloat = 20
        static let cardPadding: CGFloat = 16
        static let sectionGap: CGFloat = 20
    }
}

extension Font {
    static func pv(_ size: CGFloat, _ weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight)
    }
}
