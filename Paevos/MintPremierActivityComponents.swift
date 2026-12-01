import SwiftUI

// Named typography tokens from SPEC.md, shared by the feature compositions.
enum MintActivityType {
    static let smallCaption: CGFloat = 12
    static let caption: CGFloat = 12.5
    static let summary: CGFloat = 13
    static let bodySmall: CGFloat = 13.5
    static let action: CGFloat = 14
    static let link: CGFloat = 14.5
    static let field: CGFloat = 15
    static let cardTitle: CGFloat = 17
    static let sheetTitle: CGFloat = 18
    static let question: CGFloat = 25
    static let entryAmount: CGFloat = 64
}

extension P {
    static let activitySearchFill = Color.white.opacity(0.7)
    static let activitySheetBackground = Color(hex: 0xF6FAF4)
}

// Measurements below are the v5 handoff components 4.1, 4.35 and 4.37.
struct MintActivityHeroSurface: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 34, style: .continuous)
            .fill(P.forestGradient)
            .overlay {
                GeometryReader { geometry in
                    Path { path in
                        path.move(to: CGPoint(x: geometry.size.width * 0.56, y: 20))
                        path.addLine(to: CGPoint(x: geometry.size.width, y: 20))
                        path.addLine(to: CGPoint(x: geometry.size.width, y: geometry.size.height))
                        path.addLine(to: CGPoint(x: geometry.size.width * 0.38, y: geometry.size.height))
                        path.closeSubpath()
                    }.fill(LinearGradient(colors: [.white.opacity(0.07), .clear], startPoint: .top, endPoint: .bottom))
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 34, style: .continuous))
            .shadow(color: P.forest.opacity(0.18), radius: 12, y: 14)
    }
}
struct MintActivityLogoBar: View {
    var body: some View {
        HStack {
            HStack(spacing: 8) {
                CoinMark(size: 22)
                Text("paevos").pFont(21, .medium, tracking: -0.03)
            }
            Spacer()
            Circle().fill(.white).frame(width: 40, height: 40)
                .overlay {
                    Path { path in
                        path.move(to: CGPoint(x: 12, y: 16))
                        path.addLine(to: CGPoint(x: 28, y: 16))
                        path.move(to: CGPoint(x: 16, y: 24))
                        path.addLine(to: CGPoint(x: 28, y: 24))
                    }.stroke(P.text, style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
                }
                .accessibilityLabel("Settings")
        }.padding(.horizontal, 22).padding(.top, 5)
    }
}

struct MintFilterSheet<Content: View>: View {
    @Binding var isPresented: Bool
    @ViewBuilder var content: Content

    var body: some View {
        ZStack(alignment: .bottom) {
            P.text.opacity(0.42).onTapGesture { isPresented = false }
            VStack(spacing: 18) {
                Capsule().fill(P.text.opacity(0.22)).frame(width: 38, height: 5).padding(.top, 10)
                ScrollView { content }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(UnevenRoundedRectangle(topLeadingRadius: 34, topTrailingRadius: 34).fill(P.activitySheetBackground))
            .padding(.top, 150)
            .accessibilityAddTraits(.isModal)
            .accessibilityAction(.escape) { isPresented = false }
        }.ignoresSafeArea()
    }
}

struct MintSheetCloseButton: View {
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark").font(.system(size: 12, weight: .semibold))
                .foregroundStyle(P.text)
                .frame(width: 32, height: 32)
                .background(Circle().fill(P.text.opacity(0.07)))
        }.accessibilityLabel("Close filters")
    }
}

struct MintFilterOptions: View {
    let title: String
    let options: [String]
    @Binding var selection: String
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).pFont(MintActivityType.bodySmall, color: P.text2)
            FlowLayout(spacing: 8) {
                ForEach(options, id: \.self) { option in
                    Button { selection = option } label: {
                        FilterChip(title: option, selected: selection == option)
                    }
                }
            }
        }
    }
}

struct MintRaisePlanChip: View {
    let amount: Int
    var body: some View {
        Text("Raise plan to $\(amount.formatted())")
            .pFont(13.5, color: P.goldText)
            .padding(.horizontal, 14).frame(height: 34)
            .overlay(Capsule().strokeBorder(P.gold, lineWidth: 1))
    }
}

struct MintActivityFootnote: View {
    let text: String
    var body: some View {
        Text(text).pFont(12.5, color: P.text2)
            .padding(.horizontal, 24).padding(.top, 14)
    }
}

struct MintDiningProjection: View {
    let budget: Int
    var body: some View {
        VStack(spacing: 8) {
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule().fill(P.text.opacity(0.08))
                    Capsule().strokeBorder(P.forest.opacity(0.55), lineWidth: 1.3).frame(width: geometry.size.width * min(1, 260 / Double(max(1, budget))))
                    Capsule().fill(P.forest).frame(width: geometry.size.width * min(1, 126 / Double(max(1, budget))))
                }
            }.frame(height: 10).padding(.top, 14)
            HStack {
                Text("$126 now")
                Spacer()
                Text("About $260 by Nov 30")
                Spacer()
                Text("$\(budget)")
            }.pFont(12, color: P.text2)
        }
    }
}

struct MintActivityChart: View {
    let data: MintActivityData
    let plan: Int
    let isDaily: Bool

    var body: some View {
        Canvas { context, size in
            let height: CGFloat = 92
            func label(_ text: String, x: CGFloat, y: CGFloat, color: Color = .white.opacity(0.55), size: CGFloat = 10.5, anchor: UnitPoint = .center) {
                context.draw(Text(text).font(.custom("Outfit", size: size)).foregroundColor(color),
                             at: CGPoint(x: x, y: y), anchor: anchor)
            }
            if isDaily {
                let slot = (size.width - 4) / CGFloat(data.daysInMonth)
                let width = slot * 0.62
                let maximum = max(190, (data.daily.max() ?? 0) * 1.12)
                let pace = Double(plan) / Double(data.daysInMonth)
                let y = { (value: Double) in height - value / maximum * height }
                for day in 0..<data.daysInMonth {
                    let x = CGFloat(day) * slot + (slot - width) / 2
                    let amount = day < data.daily.count ? data.daily[day] : 0
                    let barHeight = day < data.daily.count ? max(0, height - y(amount)) : 2
                    let fill = day >= data.daily.count ? Color.white.opacity(0.18) : amount > pace ? P.lime : P.lime.opacity(0.36)
                    context.fill(Path(roundedRect: CGRect(x: x, y: height - barHeight, width: width, height: barHeight), cornerRadius: 2), with: .color(fill))
                }
                var line = Path()
                line.move(to: CGPoint(x: 0, y: y(pace)))
                line.addLine(to: CGPoint(x: size.width, y: y(pace)))
                context.stroke(line, with: .color(P.gold), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                label("Even pace, \(MintActivityData.money(pace)) a day", x: slot * 13.5, y: y(pace) - 9, color: P.goldLight, size: 10, anchor: .leading)
                if let peak = data.daily.max(), let index = data.daily.firstIndex(of: peak) {
                    label(MintActivityData.money(peak), x: (CGFloat(index) + 0.5) * slot, y: y(peak) - 9, color: .white)
                }
                label(String(data.month.prefix(3)) + " 1", x: 0, y: 108, anchor: .leading)
                label("Today", x: (CGFloat(data.day) - 0.5) * slot, y: 108, color: .white)
                label(String(data.month.prefix(3)) + " \(data.daysInMonth)", x: size.width, y: 108, anchor: .trailing)
            } else {
                context.translateBy(x: 0, y: 8)
                let maximum = max(1800, Double(plan) * 1.125, (data.history.max() ?? 0) * 1.12, data.projection * 1.12)
                let slot = (size.width - 34) / 6
                let y = { (value: Double) in height - value / maximum * height }
                for index in 0..<6 {
                    let x = CGFloat(index) * slot + 15
                    let value = index < data.history.count ? data.history[index] : data.spent
                    let rectangle = CGRect(x: x, y: y(value), width: 28, height: height - y(value))
                    if index == 5 {
                        let projected = CGRect(x: x, y: y(data.projection), width: 28, height: height - y(data.projection))
                        context.stroke(Path(roundedRect: projected, cornerRadius: 4), with: .color(P.lime), style: StrokeStyle(lineWidth: 1.3, dash: [3, 3]))
                        label(Int(data.projection).formatted(), x: x + 14, y: y(data.projection) + 10, color: .white, size: 9.5)
                    }
                    context.fill(Path(roundedRect: rectangle, cornerRadius: 4), with: .color(index == 5 ? P.lime : .white.opacity(0.22)))
                    if index < 5 {
                        label(Int(value).formatted(), x: x + 14, y: y(value) + 10, color: .white.opacity(0.85), size: 9.5)
                    }
                    label(data.monthLabels[index], x: x + 14, y: 108, color: index == 5 ? .white : .white.opacity(0.55))
                }
                var line = Path()
                line.move(to: CGPoint(x: 0, y: y(Double(plan))))
                line.addLine(to: CGPoint(x: size.width, y: y(Double(plan))))
                context.stroke(line, with: .color(P.gold), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                label("Plan \(MintActivityData.money(Double(plan)))", x: size.width, y: y(Double(plan)) - 9, color: P.goldLight, size: 10, anchor: .trailing)
            }
        }.frame(height: isDaily ? 114 : 122)
        .accessibilityLabel(isDaily ? "Daily spending" : "Six months of spending")
        .accessibilityValue("Spent \(MintActivityData.money(data.spent)), projected \(MintActivityData.money(data.projection))")
    }
}

struct MintPurchaseRow: View {
    let purchase: MintActivityData.Purchase
    var first = false
    var body: some View {
        ListRow(glyph: purchase.glyph, name: purchase.merchant,
                sub: purchase.category.rawValue + " • " + (purchase.pending ? "Pending" : "Posted"),
                amount: "−" + purchase.amount.formatted(.currency(code: "USD")),
                first: first)
    }
}

struct MintPurchaseDetail: View {
    let purchase: MintActivityData.Purchase
    let month: String
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        PaevosPage {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    RoundButton(systemName: "chevron.left") { dismiss() }.padding(.horizontal, 22).padding(.top, 5)
                    TabHeader(title: purchase.merchant, sub: "\(month) \(purchase.day) • \(purchase.pending ? "Pending" : "Posted")")
                    BigNumber(value: "−" + purchase.amount.formatted(.currency(code: "USD"))).padding(.horizontal, 24).padding(.top, 18)
                    SectionHeader(title: "Details")
                    VStack(spacing: 0) {
                        KV(label: "Account", value: purchase.account, first: true)
                        KV(label: "Category", value: purchase.category.rawValue)
                        KV(label: "Date", value: "\(month) \(purchase.day)")
                        KV(label: "Status", value: purchase.pending ? "Pending" : "Posted")
                    }.padding(.horizontal, 24)
                }
            }
        }.toolbar(.hidden, for: .navigationBar)
    }
}

struct MintCategoryDetail: View {
    let category: BudgetCategory
    let data: MintActivityData
    let budget: Int
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        PaevosPage {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    RoundButton(systemName: "chevron.left") { dismiss() }.padding(.horizontal, 22).padding(.top, 5)
                    TabHeader(title: category.rawValue, sub: data.month)
                    BigNumber(value: MintActivityData.money(data.categorySpend[category] ?? 0)).padding(.horizontal, 24).padding(.top, 18)
                    SectionHeader(title: data.month)
                    ProgressRow(name: category.rawValue, amount: MintActivityData.money(data.categorySpend[category] ?? 0),
                                ofText: "of $\(budget)", fraction: min(1, (data.categorySpend[category] ?? 0) / Double(max(1, budget))),
                                caption: "Your plan is a guide, not a limit.", first: true).padding(.horizontal, 24)
                    SectionHeader(title: "Purchases")
                    ForEach(data.purchases.filter { $0.category == category }) { purchase in
                        NavigationLink { MintPurchaseDetail(purchase: purchase, month: data.month) } label: {
                            MintPurchaseRow(purchase: purchase)
                        }.padding(.horizontal, 24)
                    }
                }
            }
        }.toolbar(.hidden, for: .navigationBar)
    }
}
