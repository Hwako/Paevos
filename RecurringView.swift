import SwiftUI

// MARK: - Recurring View

struct RecurringView: View {
    let transactions: [Transaction]

    private var streams: [RecurringStream] {
        RecurringDetector.detect(from: transactions)
    }

    private var monthlyTotal: Decimal {
        streams.filter { $0.frequency == .monthly }.reduce(Decimal(0)) { $0 + $1.latestAmount }
    }

    var body: some View {
        if transactions.isEmpty {
            emptyState("No transaction data yet")
        } else if streams.isEmpty {
            emptyState("No recurring charges found")
        } else {
            VStack(spacing: 14) {
                summaryCard
                streamList
            }
        }
    }

    private var summaryCard: some View {
        GlassCard(radius: 28, paddingH: 18, paddingV: 18) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Monthly recurring")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Color.mistInk2)
                    Text(monthlyTotal.asWholeCurrency)
                        .font(.system(size: 44, weight: .light))
                        .monospacedDigit()
                        .foregroundStyle(Color.mistInk)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 6) {
                    Text("\(streams.count) streams")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Color.mistInk2)
                    let changed = streams.filter { $0.amountIncreased }.count
                    if changed > 0 {
                        Text("\(changed) price change\(changed == 1 ? "" : "s")")
                            .font(.caption)
                            .foregroundStyle(Color.tightInk)
                    }
                }
            }
        }
    }

    private var streamList: some View {
        GlassCard(radius: 28, paddingH: 0, paddingV: 0) {
            VStack(spacing: 0) {
                ForEach(Array(streams.enumerated())) { idx, stream in
                    RecurringRow(stream: stream)
                    if idx < streams.count - 1 {
                        Divider().padding(.leading, 66)
                    }
                }
            }
            .padding(.vertical, 4)
        }
    }

    private func emptyState(_ message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "repeat")
                .font(.system(size: 36))
                .foregroundStyle(Color.mistInk3)
            Text(message)
                .font(.system(size: 17))
                .foregroundStyle(Color.mistInk3)
        }
        .frame(maxWidth: .infinity, minHeight: 200)
    }
}

// MARK: - Recurring Row

struct RecurringRow: View {
    let stream: RecurringStream

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle().fill(Color.mistTrack2)
                Image(systemName: "repeat")
                    .font(.system(size: 13))
                    .foregroundStyle(Color.mistInk2)
            }
            .frame(width: 36, height: 36)
            .padding(.leading, 14)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(stream.merchantName)
                        .font(.system(size: 15))
                        .foregroundStyle(Color.mistInk)
                    if stream.amountIncreased {
                        Text("↑ Price change")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Color.tightInk)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.tightFill, in: Capsule())
                    }
                }
                Text("\(stream.frequency.rawValue) · Next \(stream.nextDate.formatted(.dateTime.month(.abbreviated).day()))")
                    .font(.caption)
                    .foregroundStyle(Color.mistInk3)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(alignment: .trailing, spacing: 3) {
                Text(stream.latestAmount.asCurrency)
                    .font(.system(size: 15, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(Color.mistInk)
                if let prev = stream.previousAmount, stream.amountIncreased {
                    Text("was \(prev.asCurrency)")
                        .font(.caption2)
                        .foregroundStyle(Color.mistInk3)
                }
            }
            .padding(.trailing, 14)
        }
        .padding(.vertical, 14)
    }
}

// MARK: - Local Recurring Detection

enum RecurringDetector {
    static func detect(from transactions: [Transaction]) -> [RecurringStream] {
        let outflows = transactions.filter { $0.amount > 0 }
        let grouped = Dictionary(grouping: outflows, by: \.merchantName)
        let cal = Calendar.current
        var streams: [RecurringStream] = []

        for (merchant, txns) in grouped {
            guard txns.count >= 2 else { continue }
            let sorted = txns.sorted { $0.date < $1.date }

            // Require majority of gaps to be roughly monthly (25–40 days)
            var monthlyGaps = 0
            for i in 1..<sorted.count {
                let gap = cal.dateComponents([.day], from: sorted[i-1].date, to: sorted[i].date).day ?? 0
                if gap >= 25 && gap <= 40 { monthlyGaps += 1 }
            }
            let required = sorted.count >= 4 ? sorted.count - 2 : sorted.count - 1
            guard monthlyGaps >= required else { continue }

            let latest = sorted.last!
            let previous = sorted.dropLast().last

            let amountIncreased: Bool
            let prevAmount: Decimal?
            if let prev = previous {
                amountIncreased = latest.amount > prev.amount + Decimal(0.50)
                prevAmount = prev.amount
            } else {
                amountIncreased = false
                prevAmount = nil
            }

            let nextDate = cal.date(byAdding: .day, value: 30, to: latest.date) ?? latest.date

            streams.append(RecurringStream(
                merchantName: merchant,
                latestAmount: latest.amount,
                frequency: .monthly,
                nextDate: nextDate,
                amountIncreased: amountIncreased,
                previousAmount: prevAmount
            ))
        }

        return streams.sorted { $0.latestAmount > $1.latestAmount }
    }
}
