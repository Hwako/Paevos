import SwiftUI

// MARK: - Spending View

struct SpendingView: View {
    let transactions: [Transaction]

    private var categoryRows: [CategorySummary] {
        let outflows = transactions.filter { $0.amount > 0 }
        let grand = outflows.reduce(Decimal(0)) { $0 + $1.amount }
        let grouped = Dictionary(grouping: outflows, by: \.primaryCategory)
        return grouped
            .map { key, txns in
                CategorySummary(
                    name: key,
                    total: txns.reduce(Decimal(0)) { $0 + $1.amount },
                    grandTotal: grand
                )
            }
            .sorted { $0.total > $1.total }
    }

    private var grandTotal: Decimal {
        transactions.filter { $0.amount > 0 }.reduce(Decimal(0)) { $0 + $1.amount }
    }

    var body: some View {
        if transactions.isEmpty {
            emptyState
        } else {
            VStack(spacing: 14) {
                totalCard
                categoryList
            }
        }
    }

    private var totalCard: some View {
        GlassCard(radius: 28, paddingH: 18, paddingV: 18) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Total spent")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color.mistInk2)
                Text(grandTotal.asWholeCurrency)
                    .font(.system(size: 44, weight: .light))
                    .monospacedDigit()
                    .foregroundStyle(Color.mistInk)
                MultiColorBar(
                    segments: categoryRows.map { ($0.name.categoryColor, $0.total) },
                    total: grandTotal
                )
                .frame(height: 14)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var categoryList: some View {
        GlassCard(radius: 28, paddingH: 0, paddingV: 0) {
            VStack(spacing: 0) {
                ForEach(Array(categoryRows.enumerated()), id: \.element.name) { idx, row in
                    NavigationLink(destination: MerchantListView(
                        category: row.name,
                        transactions: transactions.filter { $0.primaryCategory == row.name }
                    )) {
                        SpendingCategoryRow(row: row)
                    }
                    if idx < categoryRows.count - 1 {
                        Divider().padding(.leading, 48)
                    }
                }
            }
            .padding(.vertical, 4)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "chart.pie")
                .font(.system(size: 36))
                .foregroundStyle(Color.mistInk3)
            Text("No transactions this month")
                .font(.system(size: 17))
                .foregroundStyle(Color.mistInk3)
        }
        .frame(maxWidth: .infinity, minHeight: 200)
    }
}

// MARK: - Category Row

struct SpendingCategoryRow: View {
    let row: CategorySummary

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(row.name.categoryColor)
                .frame(width: 12, height: 12)
                .padding(.leading, 18)
            Text(row.name)
                .font(.system(size: 15))
                .foregroundStyle(Color.mistInk)
                .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .trailing, spacing: 2) {
                Text(row.total.asWholeCurrency)
                    .font(.system(size: 15, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(Color.mistInk)
                Text("\(row.percent)%")
                    .font(.caption2)
                    .foregroundStyle(Color.mistInk3)
            }
            .padding(.trailing, 4)
            Image(systemName: "chevron.right")
                .font(.system(size: 12))
                .foregroundStyle(Color.mistInk3)
                .padding(.trailing, 18)
        }
        .padding(.vertical, 14)
        .contentShape(Rectangle())
    }
}

// MARK: - Merchant List

struct MerchantListView: View {
    let category: String
    let transactions: [Transaction]

    private var merchantRows: [(name: String, total: Decimal, count: Int)] {
        let grouped = Dictionary(grouping: transactions, by: \.merchantName)
        return grouped
            .map { (name: $0.key, total: $0.value.reduce(Decimal(0)) { $0 + $1.amount }, count: $0.value.count) }
            .sorted { $0.total > $1.total }
    }

    var body: some View {
        ZStack {
            MistBackground()
            ScrollView {
                VStack(spacing: 0) {
                    GlassCard(radius: 28, paddingH: 0, paddingV: 0) {
                        VStack(spacing: 0) {
                            ForEach(Array(merchantRows.enumerated()), id: \.element.name) { idx, row in
                                NavigationLink(destination: MerchantTransactionsView(
                                    merchant: row.name,
                                    transactions: transactions.filter { $0.merchantName == row.name }
                                )) {
                                    MerchantRow(name: row.name, total: row.total, count: row.count)
                                }
                                if idx < merchantRows.count - 1 {
                                    Divider().padding(.leading, 52)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 120)
            }
        }
        .navigationTitle(category)
        .navigationBarTitleDisplayMode(.large)
    }
}

struct MerchantRow: View {
    let name: String
    let total: Decimal
    let count: Int

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(Color.mistTrack2)
                Text(String(name.prefix(1)))
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color.mistInk2)
            }
            .frame(width: 36, height: 36)
            .padding(.leading, 14)
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.system(size: 15))
                    .foregroundStyle(Color.mistInk)
                Text("\(count) transaction\(count == 1 ? "" : "s")")
                    .font(.caption)
                    .foregroundStyle(Color.mistInk3)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(total.asWholeCurrency)
                .font(.system(size: 15, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(Color.mistInk)
                .padding(.trailing, 4)
            Image(systemName: "chevron.right")
                .font(.system(size: 12))
                .foregroundStyle(Color.mistInk3)
                .padding(.trailing, 14)
        }
        .padding(.vertical, 12)
        .contentShape(Rectangle())
    }
}

// MARK: - Merchant Transactions

struct MerchantTransactionsView: View {
    let merchant: String
    let transactions: [Transaction]

    var body: some View {
        ZStack {
            MistBackground()
            ScrollView {
                GlassCard(radius: 28, paddingH: 0, paddingV: 0) {
                    VStack(spacing: 0) {
                        ForEach(Array(transactions.enumerated()), id: \.offset) { idx, txn in
                            TxnRow(txn: txn)
                            if idx < transactions.count - 1 {
                                Divider().padding(.leading, 18)
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 120)
            }
        }
        .navigationTitle(merchant)
        .navigationBarTitleDisplayMode(.large)
    }
}

// MARK: - Shared Transaction Row

struct TxnRow: View {
    let txn: Transaction

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(txn.merchantName)
                    .font(.system(size: 15))
                    .foregroundStyle(Color.mistInk)
                Text(txn.date, format: .dateTime.month(.abbreviated).day().year())
                    .font(.caption)
                    .foregroundStyle(Color.mistInk3)
            }
            .padding(.leading, 18)
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(txn.amount.asCurrency)
                .font(.system(size: 15, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(Color.mistInk)
                .padding(.trailing, 18)
        }
        .padding(.vertical, 12)
    }
}

// MARK: - Multi-color Bar

struct MultiColorBar: View {
    let segments: [(Color, Decimal)]
    let total: Decimal

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width - CGFloat(max(0, segments.count - 1)) * 3
            HStack(spacing: 3) {
                ForEach(segments.indices, id: \.self) { i in
                    let proportion = total > 0 ? CGFloat((segments[i].1 / total).doubleValue) : 0
                    Capsule()
                        .fill(segments[i].0)
                        .frame(width: max(0, proportion * w))
                }
            }
        }
    }
}

// MARK: - Category Summary

struct CategorySummary {
    let name: String
    let total: Decimal
    let grandTotal: Decimal

    var percent: Int {
        guard grandTotal > 0 else { return 0 }
        return Int(((total / grandTotal).doubleValue * 100).rounded())
    }
}
