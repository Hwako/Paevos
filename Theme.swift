import SwiftUI

extension Color {
    init(hex: UInt32) {
        let red = Double((hex >> 16) & 0xFF) / 255
        let green = Double((hex >> 8) & 0xFF) / 255
        let blue = Double(hex & 0xFF) / 255
        self.init(red: red, green: green, blue: blue)
    }

    static let eluxGround = Color(hex: 0xF3F1EB)
    static let eluxInk = Color(hex: 0x102A30)
    static let eluxMuted = Color(hex: 0x68777B)
    static let eluxLine = Color(hex: 0xD9DED8)
    static let eluxSelected = Color(hex: 0xE8ECE8)
    static let eluxBlue = Color(hex: 0x087E8B)
    static let eluxBlueBright = Color(hex: 0x159BA1)
    static let eluxCyan = Color(hex: 0x53C6A2)
    static let eluxGreen = Color(hex: 0x168A61)
    static let eluxOrange = Color(hex: 0xD95C4F)
    static let eluxLavender = Color(hex: 0xE5EFEA)

    static let mistGround = eluxGround
    static let mistInk = eluxInk
    static let mistInk2 = Color(hex: 0x334B50)
    static let mistInk3 = eluxMuted
    static let mistAccent = eluxBlue
    static let mistAccentDeep = Color(hex: 0x075B63)
    static let periwinkle = Color(hex: 0x3699A0)
    static let darkSurface = eluxInk
    static let cardBorder = eluxLine
    static let rose = eluxOrange
    static let aqua = eluxGreen
    static let butter = Color(hex: 0xD69A2D)
    static let mistTrack = Color(hex: 0xD9DED8)
    static let mistTrack2 = Color(hex: 0xEEF1ED)
    static let runwayInk = eluxBlue
    static let paceInk = eluxOrange
    static let billsInk = eluxGreen
    static let savingsInk = Color(hex: 0xB77B16)
    static let fitsInk = Color(hex: 0x168A61)
    static let fitsFill = Color(hex: 0xDDF3E9)
    static let tightInk = Color(hex: 0xB77B16)
    static let tightFill = Color(hex: 0xF8EDCF)
    static let overInk = Color(hex: 0xB9473F)
    static let overFill = Color(hex: 0xF7E2DE)
}

struct MistBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(hex: 0xD7EAE3),
                    Color(hex: 0xE5EEE7),
                    Color(hex: 0xF0EADF)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            RadialGradient(
                colors: [Color.eluxCyan.opacity(0.20), Color.clear],
                center: .topTrailing,
                startRadius: 20,
                endRadius: 330
            )

            RadialGradient(
                colors: [Color.mistAccentDeep.opacity(0.10), Color.clear],
                center: .bottomLeading,
                startRadius: 10,
                endRadius: 390
            )
        }
        .ignoresSafeArea()
    }
}

extension View {
    func eluxCard(radius: CGFloat = 24) -> some View {
        background(Color(hex: 0xFFFDFC), in: RoundedRectangle(cornerRadius: radius))
            .overlay { RoundedRectangle(cornerRadius: radius).strokeBorder(Color.eluxLine, lineWidth: 1) }
    }
    func cardStyle(radius: CGFloat = 20) -> some View { eluxCard(radius: radius) }
    func sectionLabel() -> some View {
        font(.caption.weight(.medium)).foregroundStyle(Color.eluxMuted)
    }
}

struct GlassCard<Content: View>: View {
    var radius: CGFloat = 20
    var paddingH: CGFloat = 18
    var paddingV: CGFloat = 16
    @ViewBuilder var content: () -> Content

    var body: some View {
        content().padding(.horizontal, paddingH).padding(.vertical, paddingV).eluxCard(radius: radius)
    }
}

extension Decimal {
    var doubleValue: Double { (self as NSDecimalNumber).doubleValue }
    var asCurrency: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = .current
        return formatter.string(from: self as NSDecimalNumber) ?? "$\(self)"
    }
    var asWholeCurrency: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.maximumFractionDigits = 0
        formatter.minimumFractionDigits = 0
        return formatter.string(from: self as NSDecimalNumber) ?? "$\(self)"
    }
    var dollarsInt: Int { Int(doubleValue) }
    var centsString: String {
        let cents = Int(abs(doubleValue.truncatingRemainder(dividingBy: 1)) * 100)
        return String(format: ".%02d", cents)
    }
}
