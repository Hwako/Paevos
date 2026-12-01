import SwiftUI
import Charts

enum MintAskToken {
    static let title: CGFloat = 25
    static let body: CGFloat = 16
    static let subtitle: CGFloat = 15
    static let caption: CGFloat = 12
    static let amount: CGFloat = 28
    static let cardRadius: CGFloat = 24
    static let padding: CGFloat = 18
}

struct MintAskCard<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        content.padding(MintAskToken.padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.white, in: RoundedRectangle(cornerRadius: MintAskToken.cardRadius))
            .overlay(RoundedRectangle(cornerRadius: MintAskToken.cardRadius).strokeBorder(.white, lineWidth: 0.5))
            .shadow(color: P.forest.opacity(0.10), radius: 15, y: 12)
    }
}

struct MintAskComposer: View {
    @Binding var text: String
    let isFollowUp: Bool
    let send: () -> Void
    var body: some View {
        HStack(spacing: 10) {
            TextField(isFollowUp ? "Ask a follow-up" : "Ask anything", text: $text, axis: .vertical)
                .lineLimit(1...3).pFont(MintAskToken.body)
                .submitLabel(.send).onSubmit(send)
                .accessibilityIdentifier("ask-message")
            Button(action: send) {
                Image(systemName: "arrow.up").font(.system(size: 20, weight: .medium))
                    .foregroundStyle(.white).frame(width: 44, height: 44)
                    .background(P.forest, in: Circle())
            }
            .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .accessibilityLabel("Send question").accessibilityIdentifier("send-question")
        }
        .padding(.leading, 18).padding(.trailing, 8).padding(.vertical, 8)
        .background(.white.opacity(0.94), in: Capsule())
        .overlay(Capsule().strokeBorder(P.hairline, lineWidth: 0.5))
        .shadow(color: P.forest.opacity(0.12), radius: 10, y: 10)
    }
}

struct MintAskAnswerCard: View {
    let answer: MintAskAnswer
    var body: some View {
        MintAskCard {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 8) {
                    CoinMark(size: 24)
                    Text("Paevos").pFont(MintAskToken.caption, color: P.text2)
                }
                HStack(spacing: 12) {
                    if answer.kind != .insight {
                        Image(systemName: answer.kind == .over ? "xmark" : answer.kind == .unavailable ? "questionmark" : "checkmark")
                            .font(.system(size: 22, weight: .medium))
                            .foregroundStyle(answer.kind == .over ? .white : P.forest)
                            .frame(width: 38, height: 38)
                            .background(answer.kind == .over ? P.destructive : P.lime, in: Circle())
                    }
                    Text(answer.title).pFont(MintAskToken.title, .light)
                }
                Text(answer.explanation).pFont(MintAskToken.body).lineSpacing(5)
                if let before = answer.before, let after = answer.after {
                    HStack(spacing: 10) {
                        MintAskNumberTile(title: "Left this month", before: before, after: answer.kind == .over ? nil : after)
                        if answer.kind == .over {
                            MintAskNumberTile(title: "Short by", before: -after, warning: true)
                        } else if let dailyBefore = answer.dailyBefore, let dailyAfter = answer.dailyAfter {
                            MintAskNumberTile(title: "Safe a day", before: dailyBefore, after: dailyAfter)
                        }
                    }
                }
                if !answer.daily.isEmpty {
                    MintAskInsightChart(answer: answer)
                }
                ForEach(answer.purchases) { purchase in
                    VStack(spacing: 10) {
                        Divider()
                        HStack(spacing: 12) {
                            Image(systemName: purchase.glyph).foregroundStyle(P.forest)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(purchase.merchant).pFont(MintAskToken.body, .medium)
                                Text(purchase.account).pFont(MintAskToken.caption, color: P.text2)
                            }
                            Spacer(minLength: 4)
                            Text(MintAskStore.money(purchase.amount)).pFont(MintAskToken.body)
                        }
                    }
                }
                Label(answer.source, systemImage: "building.columns")
                    .pFont(MintAskToken.caption, color: P.text2)
            }
        }
    }
}

struct MintAskNumberTile: View {
    let title: String
    let before: Double
    var after: Double? = nil
    var warning = false
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).pFont(MintAskToken.caption, color: P.text2)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 3) { values }
                VStack(alignment: .leading, spacing: 3) { values }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(14)
        .background(P.forest.opacity(0.05), in: RoundedRectangle(cornerRadius: 22))
    }

    @ViewBuilder private var values: some View {
        Text(MintAskStore.money(before)).pFont(18, color: warning ? P.destructive : P.text)
        if let after {
            Image(systemName: "arrow.right").foregroundStyle(P.goldText)
            Text(MintAskStore.money(after)).pFont(18)
        }
    }
}

struct MintAskInsightChart: View {
    let answer: MintAskAnswer
    private var points: [Point] {
        answer.daily.enumerated().map { Point(id: $0.offset + 1, amount: $0.element) }
    }
    var body: some View {
        Chart {
            ForEach(points) { point in
                BarMark(x: .value("Day", point.id), y: .value("Spent", point.amount))
                    .foregroundStyle(point.id == answer.highlightedDay ? P.forest : P.forest.opacity(0.22))
                    .cornerRadius(3)
            }
            if let pace = answer.pace {
                RuleMark(y: .value("Even pace", pace))
                    .foregroundStyle(P.gold).lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 3]))
                    .annotation(position: .top, alignment: .trailing) {
                        Text("Even pace " + MintAskStore.money(pace)).pFont(10, .medium, color: P.goldText)
                    }
            }
        }
        .chartYAxis(.hidden)
        .chartXAxis { AxisMarks(values: [1, answer.highlightedDay ?? 1, answer.daily.count]) }
        .frame(height: 130)
    }

    private struct Point: Identifiable {
        let id: Int
        let amount: Double
    }
}
