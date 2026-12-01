import SwiftUI

/// Shared roles transcribed from the November 27 forest handoff.
enum Handoff {
    static let margin: CGFloat = 22
    static let cardRadius: CGFloat = 22
    static let heroRadius: CGFloat = 28
    static let cardMargin: CGFloat = 16
    static let homeChartHeight: CGFloat = 96
    static let accountWidth: CGFloat = 280
    static let accountHeight: CGFloat = 180
    static let screenGap: CGFloat = 14
    static let sectionGap: CGFloat = 28
    static let screenHeader = Font.system(size: 17, weight: .semibold)
    static let accountBank = Font.system(size: 13, weight: .semibold)
    static let accountKind = Font.system(size: 10, weight: .medium)
    static let accountFooter = Font.system(size: 10.5)
    static let accountName = Font.system(size: 13, weight: .medium)
    static let statistic = Font.system(size: 24, weight: .light)
    static let weeklyAmount = Font.system(size: 23, weight: .semibold)
    static let negative = adaptive(dark: 0xEF8F73, light: 0xB0472C)
    static let goalGreen = Color(hex: 0x7B9F8B)
    static let goalGray = Color(hex: 0x8F8F8F)
    static let cardGradient = LinearGradient(colors: [Color(hex: 0x1E1E1E), Color(hex: 0x0B0B0B)], startPoint: .topLeading, endPoint: .bottomTrailing)
    static let heroGradient = LinearGradient(colors: [adaptive(dark: 0xFFFFFF, darkAlpha: 0.06, light: 0xFCFCFB), adaptive(dark: 0xFFFFFF, darkAlpha: 0.03, light: 0xFCFCFB, lightAlpha: 0.85)], startPoint: .topLeading, endPoint: .bottomTrailing)
    static let fieldRadius: CGFloat = 14
    static let accountRadius: CGFloat = 20
    static let controlHeight: CGFloat = 54
    static let forest = Color(hex: 0x10251B)
    static let forestBorder = Color(hex: 0x284134)
    static let sage = Color(hex: 0xA4BDB0)
    static let forestInk = Color(hex: 0xC7D8CA)
    static let forestButtonInk = Color(hex: 0x17291E)
    static let warm = adaptive(dark: 0xE9AD79, light: 0xB5602A)
    static let brand = Color(hex: 0x53C6A2)
    static let chartColors = [Color(hex: 0x8EBCA7), Color(hex: 0xD2B17B), Color(hex: 0x8FA9CB), Color(hex: 0xA49BAE), Color(hex: 0xADADAD)]
    static let surface = adaptive(dark: 0xFFFFFF, darkAlpha: 0.055, light: 0xFCFCFB, lightAlpha: 1)
    static let navSurface = adaptive(dark: 0x131313, light: 0xFCFCFB)
    static let rule = adaptive(dark: 0xFFFFFF, darkAlpha: 0.10, light: 0x0E2B23, lightAlpha: 0.09)
    static let selected = Color.primary.opacity(0.12)
    static let ink = adaptive(dark: 0xF5F5F5, light: 0x111814)
    static let muted = adaptive(dark: 0x8C8C8C, light: 0x717873)
    static let secondary = adaptive(dark: 0xB0B0B0, light: 0x434A46)
    static let background = adaptive(dark: 0x000000, light: 0xF4F5F3)

    // "Subtle details" colour plan (green-directions demo, direction=details).
    // Dark: neutral black with a few muted green marks. Light: off-white with Paevos green on
    // buttons, line icons, progress and chart lines, and velvet green account cards.
    static let green = Color(hex: 0x255B3E)
    static let greenInk = Color(hex: 0xEEF3F0)
    static let chartLine = adaptive(dark: 0xF5F5F5, light: 0x2B6447)
    static let chartDot = adaptive(dark: 0x88AB93, light: 0x255B3E)
    static let chartFill = adaptive(dark: 0xFFFFFF, darkAlpha: 0.08, light: 0x255B3E, lightAlpha: 0.10)
    static let cents = adaptive(dark: 0xB0B0B0, light: 0x255B3E)
    static let pendingFill = adaptive(dark: 0xFFFFFF, darkAlpha: 0.12, light: 0xB5602A, lightAlpha: 0.10)
    static let pendingInk = adaptive(dark: 0xF5F5F5, light: 0xA5541F)
    static let averageLine = adaptive(dark: 0x8C8C8C, light: 0x5F8F76)
    static let accentText = adaptive(dark: 0xF5F5F5, light: 0x2B6447)
    static let chipOnFill = adaptive(dark: 0xFFFFFF, darkAlpha: 0, light: 0x255B3E, lightAlpha: 0.10)
    static let chipOnEdge = adaptive(dark: 0xF5F5F5, light: 0x255B3E)
    static let chipOnInk = adaptive(dark: 0xF5F5F5, light: 0x255B3E)
    static let closeFill = adaptive(dark: 0xFFFFFF, darkAlpha: 0.055, light: 0xE6E9E5)
    static let sheetBackground = adaptive(dark: 0x000000, light: 0xECEEEB)
    static let accentLink = adaptive(dark: 0xE5E7E5, light: 0x255B3E)
    static let chipSolidFill = adaptive(dark: 0xE5E7E5, light: 0x255B3E)
    static let chipSolidInk = adaptive(dark: 0x121412, light: 0xEEF3F0)
    static let amberInk = adaptive(dark: 0xE9AD79, light: 0xA5541F)
    static let faint = adaptive(dark: 0x5C5C5C, light: 0xBFC4C0)
    static let coral = adaptive(dark: 0xE7A979, light: 0xC4713F)
    static let coralInk = adaptive(dark: 0xE7A979, light: 0xC0623F)
    static let positive = adaptive(dark: 0x94B5A2, light: 0x2B6447)
    static let gain = adaptive(dark: 0xB0B0B0, light: 0x2B6447)
    static let iconTint = adaptive(dark: 0xB0B0B0, light: 0x2B6447)
    static let iconWash = adaptive(dark: 0xFFFFFF, darkAlpha: 0, light: 0x255B3E, lightAlpha: 0.10)
    static let gear = adaptive(dark: 0xF5F5F5, light: 0x2B6447)
    static let tabOn = adaptive(dark: 0xFFFFFF, darkAlpha: 0.09, light: 0xE2EEE6, lightAlpha: 1)
    static let tabOnInk = adaptive(dark: 0xF2F2F2, light: 0x255B3E)
    static let tabIcon = adaptive(dark: 0x8C8C8C, light: 0x3A6B52)
    static let askFill = adaptive(dark: 0xF0F1EF, light: 0x255B3E)
    static let askInk = adaptive(dark: 0x121412, light: 0xEEF3F0)
    static let affordIcon = adaptive(dark: 0x91B49B, light: 0x255B3E)
    static let affordRing = adaptive(dark: 0x536C5C, light: 0x255B3E, lightAlpha: 0.45)
    static let checkFill = adaptive(dark: 0xEEEFED, light: 0x255B3E)
    static let checkInk = adaptive(dark: 0x151715, light: 0xEEF3F0)
    static let progress = adaptive(dark: 0xE5E7E5, light: 0x255B3E)
    static let calendarUnder = adaptive(dark: 0xFFFFFF, darkAlpha: 0.08, light: 0x255B3E, lightAlpha: 0.08)
    static let calendarUnderInk = adaptive(dark: 0xF5F5F5, light: 0x255B3E)
    static let calendarUnderEdge = adaptive(dark: 0xFFFFFF, darkAlpha: 0.14, light: 0x255B3E, lightAlpha: 0.22)
    static let calendarToday = adaptive(dark: 0x94B5A2, light: 0x255B3E)
    static let calendarKey = adaptive(dark: 0xF5F5F5, light: 0x255B3E)
    static let goalRing = adaptive(dark: 0x7B9F8B, light: 0x255B3E)
    static let goalRingSecond = adaptive(dark: 0x8F8F8F, light: 0x5F8F76)
    static let goalPrimary = adaptive(dark: 0xF5F5F5, light: 0x2B6447)
    static let goalSecondary = adaptive(dark: 0x8F8F8F, light: 0x5F8F76)
    static let tagFill = adaptive(dark: 0xFFFFFF, darkAlpha: 0.055, light: 0x255B3E, lightAlpha: 0.10)
    static let tagInk = adaptive(dark: 0xB0B0B0, light: 0x2B6447)
    static let milestoneInk = adaptive(dark: 0x000000, light: 0xEEF3F0)
    static func adaptive(dark: UInt32, darkAlpha: CGFloat = 1, light: UInt32, lightAlpha: CGFloat = 1) -> Color {
        Color(uiColor: UIColor { traits in
            let isDark = traits.userInterfaceStyle == .dark
            let hex = isDark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 255) / 255, green: CGFloat((hex >> 8) & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: isDark ? darkAlpha : lightAlpha)
        })
    }
    static let title = Font.system(size: 32, weight: .semibold)
    static let headline = Font.system(size: 37, weight: .bold)
    static let askEyebrow = Font.system(size: 10, weight: .semibold)
    static let hero = Font.system(size: 58).weight(.light)
    static let amount = Font.system(size: 48).weight(.light)
    static let detailAmount = Font.system(size: 29, weight: .medium)
    static let section = Font.system(size: 16, weight: .semibold)
    static let body = Font.system(size: 13, weight: .medium)
    static let caption = Font.system(size: 12, weight: .medium)
    static let eyebrow = Font.system(size: 12, weight: .medium)
    static let navLabel = Font.system(size: 11, weight: .semibold)
    static let navIcon = Font.system(size: 20, weight: .regular)

    static var now: Date {
        #if DEBUG
        if fixtures {
            return Calendar.current.date(from: DateComponents(year: 2026, month: 11, day: 12, hour: 12)) ?? Date()
        }
        #endif
        return Date()
    }

    static var fixtures: Bool {
        #if DEBUG
        ProcessInfo.processInfo.arguments.contains("--handoff-fixtures")
        #else
        false
        #endif
    }
}

struct HandoffSurface: ViewModifier {
    var radius = Handoff.cardRadius
    func body(content: Content) -> some View {
        content.background(Handoff.surface, in: RoundedRectangle(cornerRadius: radius))
            .overlay(RoundedRectangle(cornerRadius: radius).strokeBorder(Handoff.rule))
    }
}

extension View {
    func handoffSurface(radius: CGFloat = Handoff.cardRadius) -> some View {
        modifier(HandoffSurface(radius: radius))
    }
}

struct HandoffLabel: View {
    let title: String
    var body: some View {
        Text(title).font(Handoff.eyebrow).tracking(1.3).foregroundStyle(Handoff.muted)
    }
}

struct HandoffMark: View {
    var branded = false
    var ink: Color = Handoff.ink
    var body: some View {
        VStack(spacing: 3) {
            Capsule().fill(branded ? Handoff.brand : ink).frame(width: 12, height: 6).offset(x: 2)
            Capsule().fill(ink).frame(width: 12, height: 6).offset(x: -2)
        }.frame(width: 24, height: 24).accessibilityHidden(true)
    }
}

struct HandoffPrimaryButton: View {
    let title: String
    var action: () -> Void
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        Button(action: action) {
            Text(title).font(Handoff.section)
                .frame(maxWidth: .infinity, minHeight: Handoff.controlHeight)
                .foregroundStyle(Handoff.background)
                .background(Handoff.ink, in: Capsule())
        }.buttonStyle(.plain)
    }
}

struct HandoffEmpty: View {
    let title: String
    let detail: String
    var icon = "tray"
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon).font(.title2).foregroundStyle(.secondary)
            Text(title).font(Handoff.section)
            Text(detail).font(Handoff.body).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(Handoff.margin).handoffSurface()
    }
}

struct HandoffNavigation: View {
    @Binding var selection: Int
    private let tabs = ["Home", "Activity", "Budget", "Goals"]
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        HStack(spacing: 16) {
            HStack(spacing: 0) {
                ForEach(0..<4) { index in
                    Button { selection = index } label: {
                        VStack(spacing: 4) {
                            HandoffTabGlyph(index: index).frame(width: 22, height: 22).foregroundStyle(selection == index ? Handoff.tabOnInk : Handoff.tabIcon)
                            Text(tabs[index]).font(Handoff.navLabel)
                        }
                        .foregroundStyle(selection == index ? Handoff.tabOnInk : Handoff.muted)
                        .frame(maxWidth: .infinity).frame(height: 52)
                        .background(selection == index ? Handoff.tabOn : .clear, in: Capsule())
                        .contentShape(Capsule())
                    }.buttonStyle(.plain)
                        .accessibilityLabel(tabs[index])
                        .accessibilityAddTraits(selection == index ? .isSelected : [])
                }
            }.padding(.horizontal, 5).frame(height: 62)
                .background(Handoff.navSurface, in: Capsule())
                .overlay(Capsule().strokeBorder(Handoff.rule))
            Button { selection = 4 } label: {
                VStack(spacing: 1) {
                    VStack(spacing: 2.5) { Capsule().frame(width: 17, height: 8.5); Capsule().frame(width: 17, height: 8.5) }.foregroundStyle(Handoff.askInk).frame(height: 20).accessibilityHidden(true)
                    Text("Ask").font(Handoff.navLabel)
                }.frame(width: 54, height: 54)
                    .foregroundStyle(Handoff.askInk)
                    .background(Handoff.askFill, in: Circle())
                    .overlay(Circle().inset(by: -3).strokeBorder(selection == 4 ? Handoff.askFill : .clear, lineWidth: 1))
            }.buttonStyle(.plain).accessibilityLabel("Ask").accessibilityAddTraits(selection == 4 ? .isSelected : [])
        }.padding(.horizontal, 14)
    }
}

/// Stroke geometry from the handoff's SVG icons.
struct HandoffTabGlyph: View {
    let index: Int
    var body: some View {
        Canvas { context, size in
            let scale = size.width / 24
            context.scaleBy(x: scale, y: scale)
            var path = Path()
            switch index {
            case 0:
                for origin in [CGPoint(x: 4, y: 4), CGPoint(x: 13, y: 4), CGPoint(x: 4, y: 13), CGPoint(x: 13, y: 13)] {
                    path.addRoundedRect(in: CGRect(origin: origin, size: CGSize(width: 7, height: 7)), cornerSize: CGSize(width: 2, height: 2))
                }
            case 1:
                path.move(to: CGPoint(x: 3, y: 17))
                for point in [CGPoint(x: 8, y: 11), CGPoint(x: 12, y: 14), CGPoint(x: 18, y: 6), CGPoint(x: 21, y: 9)] { path.addLine(to: point) }
            case 2:
                for x in [6.0, 12.0, 18.0] { path.move(to: CGPoint(x: x, y: 4)); path.addLine(to: CGPoint(x: x, y: 20)) }
                for point in [CGPoint(x: 4, y: 9), CGPoint(x: 10, y: 14), CGPoint(x: 16, y: 7)] { path.move(to: point); path.addLine(to: CGPoint(x: point.x + 4, y: point.y)) }
            default:
                path.addEllipse(in: CGRect(x: 4, y: 4, width: 16, height: 16))
                path.addEllipse(in: CGRect(x: 7.5, y: 7.5, width: 9, height: 9))
            }
            context.stroke(path, with: .foreground, style: StrokeStyle(lineWidth: 1.7, lineCap: .round, lineJoin: .round))
        }.accessibilityHidden(true)
    }
}

struct HandoffProgress: View {
    let value: Double
    var color = Handoff.progress
    var height: CGFloat = 5
    var body: some View {
        GeometryReader { geometry in
            Capsule().fill(Handoff.rule)
                .overlay(alignment: .leading) {
                    Capsule().fill(color).frame(width: geometry.size.width * min(max(value, 0), 1))
                }
        }.frame(height: height)
    }
}

struct HandoffSheetHeader: View {
    let title: String
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        HStack {
            Text(title).font(Handoff.section)
            Spacer()
            Button { dismiss() } label: {
                Image(systemName: "xmark").frame(width: 38, height: 38).background(Handoff.closeFill, in: Circle()).overlay(Circle().strokeBorder(Handoff.rule))
            }.accessibilityLabel("Close")
        }
    }
}

struct HandoffFormSheet<Content: View>: View {
    let title: String
    var background = Handoff.background
    @ViewBuilder let content: () -> Content
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HandoffSheetHeader(title: title).padding(.bottom, 8)
                content()
            }.padding(18).padding(.top, 12).padding(.bottom, 12)
        }.scrollDismissesKeyboard(.interactively)
            .background(background.ignoresSafeArea())
            .foregroundStyle(Handoff.ink)
            .presentationBackground(background)
            .presentationCornerRadius(28)
            .presentationDragIndicator(.visible)
    }
}

struct HandoffField: View {
    let title: String
    var placeholder = ""
    @Binding var text: String
    var currency = false
    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(title).font(Handoff.body).foregroundStyle(Handoff.muted).padding(.leading, 2)
            HStack(spacing: 4) {
                if currency { Text("$").foregroundStyle(Handoff.muted) }
                TextField(placeholder, text: $text).keyboardType(currency ? .decimalPad : .default)
            }.font(Handoff.section).padding(.horizontal, 14).frame(minHeight: 48).handoffSurface(radius: Handoff.fieldRadius)
        }
    }
}

/// Round merchant logos, drawn the way the design draws them (white circle, logo filled or padded).
struct HandoffMerchantMark: View {
    let name: String
    var size: CGFloat = 38
    private static let logos = ["starbucks": "LogoStarbucks", "metro pass": "LogoMetro", "blue bottle": "LogoBlueBottle", "sweetgreen": "LogoSweetgreen", "whole foods": "LogoWholeFoods", "uber": "LogoUber", "ralphs": "LogoRalphs", "target": "LogoTarget", "bavel": "LogoBavel", "jon & vinny’s": "LogoJonVinnys", "dayglow": "LogoDayglow", "trader joe’s": "LogoTraderJoes", "gjusta": "LogoGjusta", "shell": "LogoShell", "spotify": "MerchantSpotify", "netflix": "MerchantNetflix"]
    /// Square brand marks, shown padded inside a white circle.
    private static let padded = ["amazon": "MerchantAmazon", "apple": "MerchantApple", "cvs": "MerchantCVS", "chipotle": "MerchantChipotle", "domino’s": "MerchantDominos", "h&m": "MerchantHM", "lyft": "MerchantLyft", "uber eats": "MerchantUberEats", "zara": "MerchantZara"]
    var body: some View {
        Group {
            if let asset = Self.logos[name.lowercased()] { Image(asset).resizable().scaledToFill() }
            else if let asset = Self.padded[name.lowercased()] { Image(asset).resizable().scaledToFit().padding(size * 0.16).frame(maxWidth: .infinity, maxHeight: .infinity).background(.white) }
            else { Text(String(name.prefix(1)).uppercased()).font(.system(size: size * 0.37, weight: .bold)).foregroundStyle(.white).frame(maxWidth: .infinity, maxHeight: .infinity).background(Color(hex: 0x7C9086)) }
        }.frame(width: size, height: size).clipShape(Circle()).accessibilityHidden(true)
    }
}
