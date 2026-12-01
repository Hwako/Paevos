import SwiftUI
import Charts

struct HandoffActivitySummary: View {
    let transactions: [ManualTransaction]
    private var days: [HandoffSpendDay] {
        let calendar = Calendar.current
        let start = calendar.date(from: calendar.dateComponents([.year, .month], from: Handoff.now)) ?? Handoff.now
        let totals = Dictionary(grouping: transactions, by: { calendar.component(.day, from: $0.date) })
        return (1...calendar.component(.day, from: Handoff.now)).map { day in
            HandoffSpendDay(date: calendar.date(byAdding: .day, value: day - 1, to: start) ?? start,
                            amount: totals[day, default: []].reduce(0) { $0 + Double($1.amountCents) / 100 })
        }
    }
    var body: some View {
        let total = transactions.reduce(0) { $0 + Double($1.amountCents) / 100 }
        let peak = days.max { $0.amount < $1.amount }
        let average = total / Double(max(days.count, 1))
        let thisWeek = Calendar.current.dateInterval(of: .weekOfYear, for: Handoff.now)
        let previous = Calendar.current.date(byAdding: .weekOfYear, value: -1, to: Handoff.now) ?? Handoff.now
        let lastWeek = Calendar.current.dateInterval(of: .weekOfYear, for: previous)
        let current = transactions.filter { transaction in thisWeek.map { interval in transaction.date >= interval.start && transaction.date < interval.end } == true }.reduce(0) { $0 + Double($1.amountCents) / 100 }
        let prior = transactions.filter { transaction in lastWeek.map { interval in transaction.date >= interval.start && transaction.date < interval.end } == true }.reduce(0) { $0 + Double($1.amountCents) / 100 }
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                HandoffLabel(title: "SPENT SO FAR")
                Spacer()
                if Handoff.fixtures { Text("$12 pending").font(Handoff.caption.weight(.semibold)).foregroundStyle(Handoff.pendingInk).padding(.horizontal, 10).padding(.vertical, 5).background(Handoff.pendingFill, in: Capsule()) }
            }.frame(minHeight: 25)
            HandoffMoney(amount: total).padding(.top, 10)
            Text("Everyday purchases only").font(Handoff.body).foregroundStyle(Handoff.secondary).padding(.top, 8)
            if transactions.isEmpty {
                Text("Your spending chart appears as transactions are added.").font(Handoff.body).foregroundStyle(Handoff.muted).frame(height: 96).padding(.top, 16)
            } else {
                Chart {
                    ForEach(days) { day in
                        BarMark(x: .value("Day", day.date, unit: .day), y: .value("Spent", max(day.amount, 3)))
                            .foregroundStyle(day.id == peak?.id ? Handoff.goalRing : Handoff.ink.opacity(0.28)).cornerRadius(4)
                    }
                    RuleMark(y: .value("Average", average)).foregroundStyle(Handoff.averageLine).lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 2]))
                        .annotation(position: .top, alignment: .trailing) {
                            Text("avg " + average.formatted(.currency(code: "USD").precision(.fractionLength(0))) + "/day").font(Handoff.caption).foregroundStyle(Handoff.averageLine)
                        }
                }.chartXAxis(.hidden).chartYAxis(.hidden).chartYScale(domain: 0...max(peak?.amount ?? 1, 1)).frame(height: 96).padding(.top, 16)
                HStack(spacing: 2) {
                    Text(Handoff.now.formatted(.dateTime.month(.abbreviated)) + " 1")
                    Spacer(minLength: 0)
                    if let peak { Text(peak.date.formatted(.dateTime.month(.abbreviated).day()) + " · " + peak.amount.formatted(.currency(code: "USD")) + " · highest").foregroundStyle(Handoff.secondary) }
                    Spacer(minLength: 0)
                    Text("Today")
                }.font(Handoff.caption).foregroundStyle(Handoff.muted).padding(.top, 6)
            }
            Rectangle().fill(Handoff.rule).frame(height: 1).padding(.top, 16)
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("This week").font(Handoff.caption).foregroundStyle(Handoff.muted)
                    Text(current, format: .currency(code: "USD").precision(.fractionLength(0))).font(Handoff.weeklyAmount)
                    Text((current >= prior ? "↑ " : "↓ ") + abs(current - prior).formatted(.currency(code: "USD").precision(.fractionLength(0))) + " vs last week")
                        .font(Handoff.caption).foregroundStyle(current > prior ? Handoff.negative : Handoff.secondary)
                }.frame(maxWidth: .infinity, alignment: .leading)
                Rectangle().fill(Handoff.rule).frame(width: 1)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Last week").font(Handoff.caption).foregroundStyle(Handoff.muted)
                    Text(prior, format: .currency(code: "USD").precision(.fractionLength(0))).font(Handoff.weeklyAmount)
                    Text(lastWeek.map { $0.start.formatted(.dateTime.month(.abbreviated).day()) + "–" + (Calendar.current.date(byAdding: .day, value: -1, to: $0.end) ?? $0.end).formatted(.dateTime.day()) } ?? "Previous week").font(Handoff.caption).foregroundStyle(Handoff.muted)
                }.frame(maxWidth: .infinity, alignment: .leading)
            }.fixedSize(horizontal: false, vertical: true).padding(.top, 14)
        }.padding(.horizontal, 20).padding(.top, 20).padding(.bottom, 16)
            .background(Handoff.heroGradient, in: RoundedRectangle(cornerRadius: Handoff.heroRadius))
            .overlay(RoundedRectangle(cornerRadius: Handoff.heroRadius).strokeBorder(Handoff.rule))
    }
}

private struct HandoffSpendDay: Identifiable {
    var id: Date { date }
    let date: Date
    let amount: Double
}

struct HandoffBreakdown: View {
    let transactions: [ManualTransaction]
    private struct Category: Identifiable {
        var id: String { name }
        let name: String
        let amount: Double
        let count: Int
    }
    private var categories: [Category] {
        Dictionary(grouping: transactions, by: \.category).map {
            Category(name: $0.key, amount: $0.value.reduce(0) { $0 + Double($1.amountCents) / 100 }, count: $0.value.count)
        }.sorted { $0.amount > $1.amount }
    }
    var body: some View {
        // Top three categories by amount, with the rest grouped so the ring keeps its size.
        let all = categories
        let entries = all.count <= 4 ? all : Array(all.prefix(3)) + [Category(name: "Everything else", amount: all.dropFirst(3).reduce(0) { $0 + $1.amount }, count: all.dropFirst(3).reduce(0) { $0 + $1.count })]
        let total = entries.reduce(0) { $0 + $1.amount }
        if entries.isEmpty {
            HandoffEmpty(title: "Where it went", detail: "Your category breakdown appears when you add transactions.", icon: "chart.pie")
        } else {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 18) {
                    HandoffDonut(values: entries.map { ($0.name, $0.amount) }, total: total).frame(width: 132, height: 136)
                    HandoffCategoryLegend(names: entries.map(\.name), amounts: entries.map(\.amount), counts: entries.map(\.count))
                }
                VStack(spacing: 18) {
                    HandoffDonut(values: entries.map { ($0.name, $0.amount) }, total: total).frame(height: 160)
                    HandoffCategoryLegend(names: entries.map(\.name), amounts: entries.map(\.amount), counts: entries.map(\.count))
                }
            }.padding(18).handoffSurface()
        }
    }
}

struct HandoffDonut: View {
    let values: [(String, Double)]
    let total: Double
    var body: some View {
        Chart(Array(values.enumerated()), id: \.element.0) { item in
            SectorMark(angle: .value("Spent", item.element.1), innerRadius: .ratio(0.76), angularInset: 0.7)
                .foregroundStyle(Handoff.chartColors[item.offset % Handoff.chartColors.count])
        }.chartLegend(.hidden)
            .chartBackground { _ in
                VStack(spacing: 4) {
                    Text((values.first.map { $0.1 / max(total, 1) } ?? 0).formatted(.percent.precision(.fractionLength(0)))).font(Handoff.weeklyAmount)
                    Text(values.first?.0.lowercased() ?? "").font(Handoff.caption).foregroundStyle(Handoff.muted).lineLimit(1)
                }.frame(width: 90)
            }
    }
}

struct HandoffCategoryLegend: View {
    let names: [String]
    let amounts: [Double]
    let counts: [Int]
    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(names.enumerated()), id: \.element) { index, name in
                HStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 2).fill(Handoff.chartColors[index % Handoff.chartColors.count]).frame(width: 8, height: 8)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(name).font(Handoff.body.weight(.semibold))
                        Text("\(counts[index]) purchases").font(Handoff.caption).foregroundStyle(Handoff.muted)
                    }
                    Spacer(minLength: 4)
                    Text(amounts[index], format: .currency(code: "USD").precision(.fractionLength(0))).font(Handoff.body)
                }.padding(.vertical, 8)
                if index < names.count - 1 { Rectangle().fill(Handoff.rule).frame(height: 1) }
            }
        }
    }
}

struct HandoffMoney: View {
    let amount: Double
    private let baseSize: Double
    @ScaledMetric(relativeTo: .largeTitle) private var scale = 1.0
    private var size: Double { baseSize * scale }
    init(amount: Double, compact: Bool = false, size: Double? = nil) {
        self.amount = amount
        baseSize = size ?? (compact ? 40 : 50)
    }
    var body: some View {
        let roundedCents = Int((abs(amount) * 100).rounded())
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text(amount < 0 ? "−$" : "$").font(.system(size: size * 0.55, weight: .light)).foregroundStyle(Handoff.secondary).baselineOffset(size * 0.31)
            Text((roundedCents / 100).formatted()).font(.system(size: size, weight: .light)).tracking(-size * 0.05)
            Text(String(format: ".%02d", roundedCents % 100)).font(.system(size: size * 0.5, weight: .light)).tracking(-size * 0.02).foregroundStyle(Handoff.cents).baselineOffset(size * 0.37)
        }.fixedSize(horizontal: true, vertical: true).frame(height: size).monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
            .accessibilityElement(children: .ignore).accessibilityLabel(amount.formatted(.currency(code: "USD")))
    }
}
