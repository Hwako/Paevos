import SwiftUI

struct AnalyticsView: View {
    @State private var selectedMonthStart: Date = Calendar.current.monthStart(for: .now)

    private let allTransactions: [Transaction] = .mock

    private var availableMonths: [Date] {
        let cal = Calendar.current
        let today = Date.now
        return (-5...0).compactMap { offset in
            cal.date(byAdding: .month, value: offset, to: cal.monthStart(for: today))
        }.reversed()
    }

    private var filteredTransactions: [Transaction] {
        let cal = Calendar.current
        let monthEnd = cal.monthEnd(for: selectedMonthStart)
        return allTransactions.filter {
            $0.date >= selectedMonthStart && $0.date <= monthEnd
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                MistBackground()
                VStack(spacing: 0) {
                    filterRow
                        .padding(.horizontal, 20)
                        .padding(.bottom, 12)

                    ScrollView {
                        VStack(spacing: 28) {
                            analyticsSection("Spending") {
                                SpendingView(transactions: filteredTransactions)
                            }
                            analyticsSection("Trends") {
                                TrendsView(allTransactions: allTransactions)
                            }
                            analyticsSection("Recurring") {
                                RecurringView(transactions: allTransactions)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 4)
                        .padding(.bottom, 120)
                    }
                }
            }
            .navigationTitle("Analytics")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - Filter Row

    private var filterRow: some View {
        HStack(spacing: 10) {
            Menu {
                ForEach(availableMonths, id: \.self) { month in
                    Button(month.formatted(.dateTime.month(.wide).year())) {
                        selectedMonthStart = month
                    }
                }
            } label: {
                HStack(spacing: 4) {
                    Text(selectedMonthStart.formatted(.dateTime.month(.wide)))
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color.mistInk2)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color.mistInk3)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .glassEffect(.regular, in: .capsule)
                .overlay(Capsule().strokeBorder(.white.opacity(0.85), lineWidth: 1))
            }
            Spacer()
        }
    }

    @ViewBuilder
    private func analyticsSection<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.system(size: 19, weight: .bold))
                .foregroundStyle(Color.mistInk)
            content()
        }
    }
}

#Preview {
    AnalyticsView()
}
