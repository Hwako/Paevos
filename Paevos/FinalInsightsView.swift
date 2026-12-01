import SwiftUI
import Charts

struct FinalInsightsContent: View {
    let data: MintActivityData
    let budgets: BudgetsModel
    @State private var day: Int?
    @State private var category: BudgetCategory?

    var body: some View {
        VStack(spacing: 20) {
            FinalSpendChart(data: data)
            FinalCalendar(data: data) { day = $0 }
            FinalSection(title: "Where it went", trailing: MintActivityData.money(data.spent))
            FinalTreemap(data: data) { category = $0 }
            FinalSection(title: "Month by month", trailing: "Includes this month's projection")
            FinalMonthChart(data: data)
        }
        .padding(.horizontal, V10.inset).padding(.top, 16)
        .navigationDestination(item: $day) { FinalDayDetail(day: $0, data: data) }
        .navigationDestination(item: $category) { category in
            FinalCategoryDetail(category: category, data: data,
                                budget: budgets.rows.first { $0.category == category }?.budget ?? 0)
        }
    }
}

struct FinalSpendChart: View {
    let data: MintActivityData
    @State private var selection: Int?
    private var points: [FinalSpendPoint] {
        var total = 0.0
        return data.daily.enumerated().map { index, value in
            total += value
            return .init(id: index + 1, spent: total, comparison: data.usual.isEmpty ? nil : data.usual.values.reduce(0, +) * Double(index + 1) / Double(max(1, data.day)))
        }
    }
    private var selected: FinalSpendPoint? { points.first { $0.id == selection } }

    var body: some View {
        FinalCard {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Spent vs usual").pFont(V10.label, color: P.text2)
                    Spacer()
                    Text("━ This month   ┄ Usual").pFont(10, color: P.text2)
                }
                if !data.usual.isEmpty {
                    let delta = data.usual.values.reduce(0, +) - data.spent
                    Text(MintActivityData.money(abs(delta)) + (delta >= 0 ? " under" : " over"))
                        .pFont(36, .extraLight)
                } else {
                    Text("Building your usual").pFont(28, .light)
                }
                if let selected {
                    FinalBadge(text: "\(data.month.prefix(3)) \(selected.id) · \(MintActivityData.money(selected.spent))" +
                               (selected.comparison.map { " vs " + MintActivityData.money($0) + " usual" } ?? ""),
                               tint: P.forest, ink: .white)
                }
                Chart {
                    ForEach(points) { point in
                        if let comparison = point.comparison {
                            AreaMark(x: .value("Day", point.id), yStart: .value("Spent", point.spent), yEnd: .value("Usual", comparison))
                                .foregroundStyle(V10.mint.opacity(0.7))
                            LineMark(x: .value("Day", point.id), y: .value("Usual", comparison), series: .value("Series", "Usual"))
                                .foregroundStyle(V10.blue).lineStyle(StrokeStyle(lineWidth: 2, dash: [4, 4]))
                        }
                        LineMark(x: .value("Day", point.id), y: .value("Spent", point.spent), series: .value("Series", "Spent"))
                            .foregroundStyle(P.forest).lineStyle(StrokeStyle(lineWidth: 3))
                    }
                    if let selected {
                        RuleMark(x: .value("Day", selected.id)).foregroundStyle(P.text2.opacity(0.4))
                        PointMark(x: .value("Day", selected.id), y: .value("Spent", selected.spent))
                            .foregroundStyle(P.forest).symbolSize(80)
                    }
                }
                .chartXSelection(value: $selection)
                .chartXAxis { AxisMarks(values: [1, 4, 8, data.day]) }
                .chartYAxis { AxisMarks(position: .leading) }
                .frame(height: 150)
                .accessibilityLabel("Cumulative spending compared with usual. Drag to inspect a day.")
            }
        }
    }
}

struct FinalSpendPoint: Identifiable {
    let id: Int
    let spent: Double
    var comparison: Double?
}

struct FinalCalendar: View {
    let data: MintActivityData
    let select: (Int) -> Void
    private var offset: Int {
        let date = Calendar.current.date(from: DateComponents(year: data.year, month: data.monthNumber, day: 1)) ?? .now
        return Calendar.current.component(.weekday, from: date) - 1
    }
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)
    var body: some View {
        FinalCard {
            VStack(spacing: 12) {
                HStack {
                    Text("Every day").pFont(V10.section, .medium)
                    Spacer()
                    Text("Less").pFont(10, color: P.text2)
                    ForEach(0..<5, id: \.self) { index in
                        RoundedRectangle(cornerRadius: 3).fill(V10.heat[index]).frame(width: 12, height: 12)
                    }
                    Text("More").pFont(10, color: P.text2)
                }
                LazyVGrid(columns: columns, spacing: 6) {
                    ForEach(Array(["S", "M", "T", "W", "T", "F", "S"].enumerated()), id: \.offset) { _, label in
                        Text(label).pFont(11, color: P.text2)
                    }
                    ForEach(0..<offset, id: \.self) { _ in Color.clear.frame(height: 36) }
                    ForEach(1...data.daysInMonth, id: \.self) { day in
                        let elapsed = day <= data.daily.count
                        let amount = elapsed ? data.daily[day - 1] : 0
                        Button { select(day) } label: {
                            Text(String(day)).pFont(V10.caption, .medium, color: elapsed && amount >= (data.daily.max() ?? 1) * 0.75 ? .white : P.text2)
                                .frame(maxWidth: .infinity).frame(height: 36)
                                .background(elapsed ? V10.heatColor(amount, maximum: data.daily.max() ?? 1) : .clear,
                                            in: RoundedRectangle(cornerRadius: 12))
                                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(elapsed ? .clear : P.hairline,
                                                                                     style: StrokeStyle(lineWidth: 1, dash: [3, 2])))
                        }
                        .disabled(!elapsed)
                        .accessibilityLabel(data.dayLabel(day) + (elapsed ? ", " + MintActivityData.money(amount) : ", future"))
                    }
                }
            }
        }
    }
}

struct FinalTreemap: View {
    let data: MintActivityData
    let select: (BudgetCategory) -> Void
    private var left: Double { (data.categorySpend[.groceries] ?? 0) + (data.categorySpend[.other] ?? 0) }
    private var right: Double { max(0, data.spent - left) }
    var body: some View {
        FinalCard(padding: 18) {
            GeometryReader { geometry in
                HStack(spacing: 3) {
                    VStack(spacing: 3) {
                        tile(.groceries, tint: P.forest, white: true)
                            .frame(height: max(44, (geometry.size.height - 3) * CGFloat((data.categorySpend[.groceries] ?? 0) / max(1, left))))
                        tile(.other, tint: V10.mint)
                    }.frame(width: max(80, (geometry.size.width - 3) * CGFloat(left / max(1, data.spent))))
                    VStack(spacing: 3) {
                        tile(.dining, tint: V10.green, white: true)
                            .frame(height: max(40, (geometry.size.height - 6) * CGFloat((data.categorySpend[.dining] ?? 0) / max(1, right))))
                        tile(.shopping, tint: BudgetCategory.dining.color)
                        tile(.transport, tint: V10.mint).frame(height: 34)
                    }
                }
            }.frame(height: 190)
        }
    }

    private func tile(_ category: BudgetCategory, tint: Color, white: Bool = false) -> some View {
        Button { select(category) } label: {
            VStack(alignment: .leading, spacing: 6) {
                Text(category.rawValue + " " + MintActivityData.money(data.categorySpend[category] ?? 0))
                    .pFont(V10.label, .medium, color: white ? .white : P.text)
                if let usual = data.usual[category], let spent = data.categorySpend[category], spent > usual {
                    Text("+" + MintActivityData.money(spent - usual) + " over usual").pFont(V10.caption, color: V10.peach)
                }
                Spacer(minLength: 0)
            }
            .padding(12).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(tint, in: RoundedRectangle(cornerRadius: 16))
        }
    }
}

struct FinalMonthChart: View {
    let data: MintActivityData
    private var points: [FinalSpendPoint] {
        (data.history + [data.projection]).enumerated().map { .init(id: $0.offset, spent: $0.element) }
    }
    var body: some View {
        FinalCard {
            Chart {
                ForEach(points) { point in
                    if point.id < data.history.count {
                        LineMark(x: .value("Month", point.id), y: .value("Spent", point.spent), series: .value("Series", "History"))
                            .foregroundStyle(P.forest).lineStyle(StrokeStyle(lineWidth: 2.5))
                    }
                    if point.id >= max(0, data.history.count - 1) {
                        LineMark(x: .value("Month", point.id), y: .value("Spent", point.spent), series: .value("Series", "Projection"))
                            .foregroundStyle(P.mintCoin).lineStyle(StrokeStyle(lineWidth: 2.5, dash: [2, 5]))
                    }
                    PointMark(x: .value("Month", point.id), y: .value("Spent", point.spent))
                        .foregroundStyle(point.id == data.history.count ? P.mintCoin : P.forest).symbolSize(35)
                }
                if !data.history.isEmpty {
                    RuleMark(y: .value("Average", data.history.reduce(0, +) / Double(data.history.count)))
                        .foregroundStyle(V10.blue).lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                }
            }
            .chartYAxis(.hidden)
            .chartXAxis {
                AxisMarks(values: Array(points.map(\.id))) { value in
                    AxisValueLabel {
                        if let index = value.as(Int.self), data.monthLabels.indices.contains(index) { Text(data.monthLabels[index]) }
                    }
                }
            }
            .frame(height: 132)
            Text("Projected " + MintActivityData.money(data.projection)).pFont(V10.caption, color: P.text2)
        }
    }
}

struct FinalCategoryDetail: View {
    let category: BudgetCategory
    let data: MintActivityData
    let budget: Int
    @State private var selectedDay: Int?
    private var purchases: [MintActivityData.Purchase] { data.purchases.filter { $0.category == category }.sorted { $0.day > $1.day } }
    private var points: [FinalSpendPoint] {
        (1...max(1, data.day)).map { day in
            .init(id: day, spent: purchases.filter { $0.day <= day }.reduce(0) { $0 + $1.amount },
                  comparison: Double(budget) * Double(day) / Double(max(1, data.daysInMonth)))
        }
    }

    var body: some View {
        PaevosPage {
            ScrollView {
                VStack(spacing: 20) {
                    FinalCard {
                        VStack(alignment: .leading, spacing: 20) {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text("Spent in " + data.month).pFont(V10.label, color: P.text2)
                                    Text(MintActivityData.money(data.categorySpend[category] ?? 0)).pFont(V10.number, .extraLight)
                                }
                                Spacer()
                                if let usual = data.usual[category] {
                                    let delta = (data.categorySpend[category] ?? 0) - usual
                                    FinalBadge(text: MintActivityData.money(abs(delta)) + (delta > 0 ? " over usual" : " under usual"),
                                               tint: delta > 0 ? V10.peach : V10.mint, ink: delta > 0 ? V10.over : P.forest)
                                }
                            }
                            if let selectedDay {
                                Text(data.dayLabel(selectedDay) + " · " + MintActivityData.money(points.first { $0.id == selectedDay }?.spent ?? 0))
                                    .pFont(V10.caption, .medium)
                            }
                            Chart {
                                ForEach(points) { point in
                                    LineMark(x: .value("Day", point.id), y: .value("Spent", point.spent), series: .value("Line", "Spent"))
                                        .interpolationMethod(.stepEnd).foregroundStyle(P.forest).lineStyle(StrokeStyle(lineWidth: 2.5))
                                    LineMark(x: .value("Day", point.id), y: .value("Pace", point.comparison ?? 0), series: .value("Line", "Pace"))
                                        .foregroundStyle(V10.blue).lineStyle(StrokeStyle(lineWidth: 2, dash: [4, 4]))
                                }
                                ForEach(purchases) { purchase in
                                    PointMark(x: .value("Day", purchase.day), y: .value("Spent", points.first { $0.id == purchase.day }?.spent ?? 0))
                                        .foregroundStyle(P.forest).symbolSize(45)
                                }
                            }
                            .chartXSelection(value: $selectedDay)
                            .chartXAxis { AxisMarks(values: [1, 4, 8, data.day]) }
                            .frame(height: 160)
                            Text("━ Spent     ┄ " + budget.goalMoney + " budget pace").pFont(V10.caption, color: P.text2)
                        }
                    }
                    FinalCard(tint: V10.peach) {
                        let left = max(0, Double(budget) - (data.categorySpend[category] ?? 0))
                        Text("Keep to about " + MintActivityData.money(left / Double(max(1, data.daysInMonth - data.day))) + " a day to stay inside " + budget.goalMoney + ".")
                            .pFont(V10.body)
                    }
                    FinalSection(title: "Purchases", trailing: "\(purchases.count) this month")
                    FinalCard {
                        VStack(spacing: 0) {
                            ForEach(purchases) { purchase in
                                FinalPurchaseRow(purchase: purchase, subtitle: data.dayLabel(purchase.day))
                                if purchase.id != purchases.last?.id { Divider() }
                            }
                        }
                    }
                }.padding(V10.inset)
            }
        }
        .safeAreaInset(edge: .top, spacing: 0) { FinalPushHeader(category.rawValue) }
        .toolbar(.hidden, for: .navigationBar)
    }
}
