import SwiftUI
import Charts

// MARK: - Trends View

struct TrendsView: View {
    let allTransactions: [Transaction]

    private var monthlyTotals: [MonthTotal] {
        let cal = Calendar.current
        let today = Date.now
        return (-5...0).compactMap { offset -> MonthTotal? in
            guard let start = cal.date(byAdding: .month, value: offset, to: cal.monthStart(for: today)),
                  let end   = cal.date(byAdding: .month, value: 1,      to: start) else { return nil }
            let total = allTransactions
                .filter { $0.date >= start && $0.date < end && $0.amount > 0 }
                .reduce(Decimal(0)) { $0 + $1.amount }
            return MonthTotal(
                month: start,
                label: start.formatted(.dateTime.month(.abbreviated)),
                total: total
            )
        }
    }

    private var categoryMonthData: [CategoryMonthPoint] {
        let cal = Calendar.current
        let today = Date.now
        let categories = ["Housing", "Food & drink", "Shopping", "Transport", "Bills & other"]
        return (-2...0).flatMap { offset -> [CategoryMonthPoint] in
            guard let start = cal.date(byAdding: .month, value: offset, to: cal.monthStart(for: today)),
                  let end   = cal.date(byAdding: .month, value: 1,      to: start) else { return [] }
            let label = start.formatted(.dateTime.month(.abbreviated))
            return categories.map { cat in
                let total = allTransactions
                    .filter { $0.date >= start && $0.date < end && $0.amount > 0 && $0.primaryCategory == cat }
                    .reduce(Decimal(0)) { $0 + $1.amount }
                return CategoryMonthPoint(month: label, category: cat, total: total.doubleValue)
            }
        }
    }

    var body: some View {
        if allTransactions.isEmpty {
            emptyState
        } else {
            VStack(spacing: 18) {
                monthlyChart
                categoryChart
            }
        }
    }

    // MARK: Monthly bar chart

    private var monthlyChart: some View {
        GlassCard(radius: 28, paddingH: 18, paddingV: 18) {
            VStack(alignment: .leading, spacing: 14) {
                Text("Monthly spending")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color.mistInk2)

                Chart(monthlyTotals) { item in
                    BarMark(
                        x: .value("Month", item.label),
                        y: .value("Spent", item.total.doubleValue)
                    )
                    .foregroundStyle(Color.periwinkle)
                    .cornerRadius(6)
                }
                .frame(height: 160)
                .chartYAxis {
                    AxisMarks(position: .leading) { value in
                        AxisValueLabel {
                            if let v = value.as(Double.self) {
                                Text("$\(Int(v / 1000))k")
                                    .font(.caption2)
                                    .foregroundStyle(Color.mistInk3)
                            }
                        }
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                            .foregroundStyle(Color.mistTrack)
                    }
                }
                .chartXAxis {
                    AxisMarks { _ in
                        AxisValueLabel()
                            .font(.caption2)
                            .foregroundStyle(Color.mistInk3)
                    }
                }
            }
        }
    }

    // MARK: Category stacked chart

    private var categoryChart: some View {
        GlassCard(radius: 28, paddingH: 18, paddingV: 18) {
            VStack(alignment: .leading, spacing: 14) {
                Text("By category — last 3 months")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color.mistInk2)

                Chart(categoryMonthData) { point in
                    BarMark(
                        x: .value("Month",  point.month),
                        y: .value("Spent",  point.total)
                    )
                    .foregroundStyle(by: .value("Category", point.category))
                    .cornerRadius(4)
                }
                .chartForegroundStyleScale([
                    "Housing":       Color.periwinkle,
                    "Food & drink":  Color.rose,
                    "Shopping":      Color.butter,
                    "Transport":     Color.aqua,
                    "Bills & other": Color.mistTrack
                ])
                .chartLegend(.hidden)
                .frame(height: 180)
                .chartYAxis {
                    AxisMarks(position: .leading) { value in
                        AxisValueLabel {
                            if let v = value.as(Double.self) {
                                Text("$\(Int(v / 1000))k")
                                    .font(.caption2)
                                    .foregroundStyle(Color.mistInk3)
                            }
                        }
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                            .foregroundStyle(Color.mistTrack)
                    }
                }
                .chartXAxis {
                    AxisMarks { _ in
                        AxisValueLabel()
                            .font(.caption2)
                            .foregroundStyle(Color.mistInk3)
                    }
                }

                // Manual legend
                LazyVGrid(
                    columns: [GridItem(.flexible()), GridItem(.flexible())],
                    alignment: .leading,
                    spacing: 6
                ) {
                    ForEach(["Housing", "Food & drink", "Shopping", "Transport", "Bills & other"], id: \.self) { cat in
                        HStack(spacing: 6) {
                            RoundedRectangle(cornerRadius: 2)
                                .fill(cat.categoryColor)
                                .frame(width: 12, height: 8)
                            Text(cat)
                                .font(.caption)
                                .foregroundStyle(Color.mistInk2)
                        }
                    }
                }
                .padding(.top, 4)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 36))
                .foregroundStyle(Color.mistInk3)
            Text("Not enough data yet")
                .font(.system(size: 17))
                .foregroundStyle(Color.mistInk3)
        }
        .frame(maxWidth: .infinity, minHeight: 200)
    }
}

// MARK: - Supporting types

struct MonthTotal: Identifiable {
    let id = UUID()
    let month: Date
    let label: String
    let total: Decimal
}

struct CategoryMonthPoint: Identifiable {
    let id = UUID()
    let month: String
    let category: String
    let total: Double
}
