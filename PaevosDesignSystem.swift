import SwiftUI

enum Pv {
    enum Mint {
        static let page = Color(hex: 0xE4EFE2)
        static let pageLight = Color(hex: 0xF1F7EE)
        static let pageShade = Color(hex: 0xD6E5D6)
        static let sageSection = Color(hex: 0xE8EFEB)
        static let forest = Color(hex: 0x0E3B33)
        static let forestDeep = Color(hex: 0x08251F)
        static let forestRaised = Color(hex: 0x15493E)
        static let lime = Color(hex: 0xB7DE8A)
        static let limeDeep = Color(hex: 0x9CCB6B)
        static let gold = Color(hex: 0x53C6A2)
        static let ink = Color(hex: 0x0F2F2A)
        static let secondary = Color(hex: 0x6C8079)
        static let groceries = Color(hex: 0x53C6A2)
        static let dining = Color(hex: 0xD95C4F)
        static let transport = Color(hex: 0x087E8B)
        static let fun = Color(hex: 0xD69A2D)
        static let shopping = Color(hex: 0x8FA3A6)
    }
    enum C {
        static let paper = Color(hex: 0xF3F1EB)
        static let card = Color(hex: 0xFFFDFC)
        static let ink = Color(hex: 0x102A30)
        static let ink2 = Color(hex: 0x68777B)
        static let ink3 = Color(hex: 0x9AA7AA)
        static let marine = Color(hex: 0x087E8B)
        static let deepMarine = Color(hex: 0x075B63)
        static let seafoam = Color(hex: 0x53C6A2)
        static let success = Color(hex: 0x168A61)
        static let warning = Color(hex: 0xD69A2D)
        static let coral = Color(hex: 0xD95C4F)
        static let alert = Color(hex: 0xC4493D)
        static let slate = Color(hex: 0x8FA3A6)
        static let highlight = Color(hex: 0xBDE8D6)

        // Compatibility aliases for remaining secondary flows.
        static let page = paper
        static let surface = card
        static let band = paper
        static let sub = ink2
        static let tert = ink3
        static let hairline = ink.opacity(0.08)
        static let green = deepMarine
        static let greenRaised = marine
        static let textOnDark = paper
        static let mutedOnDark = ink2
        static let onGreen = paper
        static let onGreenBody = paper.opacity(0.84)
        static let onGreenSub = paper.opacity(0.68)
        static let onGreenTert = paper.opacity(0.48)
        static let mint = seafoam
        static let mintDeep = deepMarine
        static let goodText = success
        static let link = marine
        static let warnText = warning
        static let warnFill = warning
        static let rust = coral
        static let debt = coral
        static let groceries = seafoam
        static let dining = coral
        static let transport = marine
        static let fun = warning
        static let shopping = slate
        static let flexible = highlight
        static let bills = success
        static let sapphire = deepMarine
        static let activeCash = marine
        static let checking = deepMarine
        static let advantage = marine
        static let frontCard = seafoam
        static let canvas = paper
        static let surfaceDark = ink
        static let surfaceRaised = card
        static let darkDivider = hairline
    }

    static func font(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .custom("Outfit", size: size, relativeTo: .body).weight(weight)
    }
}

struct MintPage: View {
    var body: some View {
        LinearGradient(colors: [Pv.Mint.pageLight, Pv.Mint.page, Pv.Mint.pageShade], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
    }
}

struct MintForestCard<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .background(LinearGradient(colors: [Pv.Mint.forestRaised, Pv.Mint.forest, Pv.Mint.forestDeep], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 27, style: .continuous))
            .overlay { RoundedRectangle(cornerRadius: 27, style: .continuous).stroke(Pv.Mint.gold.opacity(0.35), lineWidth: 1) }
            .shadow(color: Pv.Mint.forestDeep.opacity(0.42), radius: 20, y: 13)
    }
}

struct MintCoin: View {
    var size: CGFloat = 24
    var body: some View {
        ZStack {
            Capsule().fill(Pv.Mint.groceries).frame(width: size, height: size * 0.38).offset(y: size * 0.12)
            Capsule().fill(Pv.Mint.gold).frame(width: size, height: size * 0.38).offset(y: -size * 0.08)
        }
    }
}

struct MintSectionLabel: View {
    let text: String
    var body: some View { Text(text).font(.system(size: 10, weight: .semibold)).tracking(1.45).foregroundStyle(Pv.Mint.gold) }
}

struct PvPaperBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0xD9EBE4), Color(hex: 0xE9EDE6), Color(hex: 0xE3E5DC)], startPoint: .top, endPoint: .bottom)
            RadialGradient(colors: [Color(hex: 0xF7F6F1), .clear], center: .topLeading, startRadius: 10, endRadius: 380)
        }
        .ignoresSafeArea()
    }
}

struct PvRaisedCard<Content: View>: View {
    let radius: CGFloat
    @ViewBuilder let content: () -> Content

    init(radius: CGFloat = 28, @ViewBuilder content: @escaping () -> Content) {
        self.radius = radius
        self.content = content
    }

    var body: some View {
        content()
            .background(Pv.C.card, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(alignment: .top) { RoundedRectangle(cornerRadius: radius, style: .continuous).stroke(.white.opacity(0.9), lineWidth: 1) }
            .shadow(color: Pv.C.ink.opacity(0.30), radius: 15, y: 10)
            .shadow(color: Pv.C.ink.opacity(0.07), radius: 2, y: 1)
    }
}

struct PvWhiteSheet<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .background(Pv.C.card, in: UnevenRoundedRectangle(topLeadingRadius: 34, topTrailingRadius: 34))
            .overlay(alignment: .top) { Rectangle().fill(.white).frame(height: 1) }
            .shadow(color: Pv.C.ink.opacity(0.22), radius: 22, y: -12)
    }
}

struct PvCoinMark: View {
    var size: CGFloat = 28
    var dark = false

    var body: some View {
        Image(systemName: "circle.hexagongrid.fill")
            .font(.system(size: size * 0.72, weight: .semibold))
            .foregroundStyle(dark ? Pv.C.ink : Pv.C.seafoam)
            .frame(width: size, height: size)
            .accessibilityLabel("Paevos")
    }
}

struct PvWaves: View {
    var color: Color
    var lines: Int = 12

    var body: some View {
        Canvas { context, size in
            for index in 0..<lines {
                var path = Path()
                let y = CGFloat(index) * size.height / CGFloat(max(lines - 1, 1))
                path.move(to: CGPoint(x: 0, y: y))
                for x in stride(from: CGFloat(0), through: size.width, by: 8) {
                    path.addLine(to: CGPoint(x: x, y: y + sin(x / size.width * .pi * 4 + Double(index)) * 4))
                }
                context.stroke(path, with: .color(color.opacity(0.13)), lineWidth: 0.7)
            }
        }
        .allowsHitTesting(false)
    }
}

struct PvRoSette: View {
    var color: Color
    var opacity: Double = 0.08
    var body: some View { Circle().stroke(color.opacity(opacity), lineWidth: 1).allowsHitTesting(false) }
}

struct PvAvatar: View {
    var body: some View {
        Text("H").font(Pv.font(15, .semibold)).foregroundStyle(Pv.C.ink)
            .frame(width: 34, height: 34).background(Pv.C.highlight, in: Circle())
            .accessibilityLabel("Hamza, Settings")
    }
}

enum PvTab: Hashable { case home, ask, activity, goals }

extension View {
    func pvV2Screen() -> some View { background(PvPaperBackground()).tint(Pv.C.marine) }
}
