import SwiftUI

extension Pv {
    enum C4 {
        static let heroTop = Color(hex: 0x0D3338)
        static let heroBottom = Color(hex: 0x0A2A2F)
        static let ivory = Color(hex: 0xF2EFE8)
        static let sheetTop = Color(hex: 0xFFFDFA)
        static let sheetBottom = Color(hex: 0xFBF8F1)
        static let gold = Color(hex: 0xC9A25D)
        static let goldText = Color(hex: 0x9A7633)
        static let goldLight = Color(hex: 0xE7CF98)
        static let goldWash = Color(hex: 0xF6EFDD)
        static let heroText = Color(hex: 0xFFFDFC)
        static let heroText2 = Color(hex: 0xFFFDFC).opacity(0.66)
        static let heroGradient = LinearGradient(colors: [heroTop, heroBottom], startPoint: .top, endPoint: .bottom)
    }
}
