import SwiftUI

struct FinalAskLanding: View {
    let store: MintAskStore
    @Binding var message: String
    let history: () -> Void
    let send: () -> Void
    let afford: (String) -> Void
    @State private var amount = "250"

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            FinalHeader()
            HStack {
                Text("Ask Paevos").pFont(V10.title, .extraLight)
                Spacer()
                RoundButton(systemName: "clock", action: history).accessibilityLabel("Recent questions")
            }.padding(.horizontal, 6)
            Text("Plain answers about your money.").pFont(V10.label, color: P.text2).padding(.horizontal, 6)
            MintAskComposer(text: $message, isFollowUp: false, send: send)
            FinalCard(tint: V10.mint, padding: 20) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Can I afford it?").pFont(V10.body, .medium)
                    HStack(spacing: 10) {
                        HStack(spacing: 4) {
                            Text("$").pFont(V10.section, color: P.text2)
                            TextField("250", text: $amount).keyboardType(.decimalPad).pFont(V10.section)
                                .accessibilityLabel("Purchase amount")
                        }
                        .padding(.horizontal, 16).frame(height: 44).background(.white, in: Capsule())
                        Button { afford(amount) } label: {
                            Text("Check").pFont(V10.body, .medium, color: .white)
                                .padding(.horizontal, 22).frame(height: 44).background(P.forest, in: Capsule())
                        }
                    }
                }
            }
            FinalSection(title: "For you today")
            FinalCard(padding: 16) {
                VStack(spacing: 0) {
                    if let context = store.context {
                        let peak = context.activity.daily.enumerated().max { $0.element < $1.element }
                        if let peak {
                            suggestion("Why was \(context.activity.month.prefix(3)) \(peak.offset + 1) so high?",
                                       detail: "Spent " + MintAskStore.money(peak.element), symbol: "chart.xyaxis.line", tint: V10.mint)
                            Divider()
                        }
                        suggestion("How are my groceries?", detail: "See your purchases this month", symbol: "cart", tint: V10.peach)
                        Divider()
                        suggestion("What did I spend on weekends?", detail: "Understand your weekend pace", symbol: "target", tint: V10.sky)
                    } else {
                        Text("Suggestions appear after your account activity syncs.")
                            .pFont(V10.body, color: P.text2).padding(.vertical, 16)
                    }
                }
            }
        }
    }

    private func suggestion(_ question: String, detail: String, symbol: String, tint: Color) -> some View {
        Button { store.ask(question) } label: {
            HStack(spacing: 14) {
                Image(systemName: symbol).foregroundStyle(P.forest)
                    .frame(width: 40, height: 40).background(tint, in: RoundedRectangle(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 4) {
                    Text(question).pFont(V10.body, .medium)
                    Text(detail).pFont(V10.caption, color: P.text2)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").foregroundStyle(P.text2)
            }.padding(.vertical, 14)
        }
    }
}

struct FinalRecentQuestions: View {
    let store: MintAskStore
    let reopen: (MintAskExchange) -> Void
    @State private var search = ""
    @State private var clear = false

    private func matching(_ group: Int) -> [MintAskExchange] {
        store.history.filter {
            let calendar = Calendar.current
            let bucket = calendar.isDateInToday($0.date) ? 0 : calendar.isDateInYesterday($0.date) ? 1 : 2
            return bucket == group && (search.isEmpty || $0.question.localizedCaseInsensitiveContains(search) ||
                                       $0.answer.explanation.localizedCaseInsensitiveContains(search))
        }
    }

    var body: some View {
        PaevosPage {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass").foregroundStyle(P.text2)
                        TextField("Search questions", text: $search).pFont(V10.body)
                    }
                    .padding(16).background(P.forest.opacity(0.07), in: Capsule())
                    ForEach(0..<3, id: \.self) { group in
                        let rows = matching(group)
                        if !rows.isEmpty {
                            FinalSection(title: ["Today", "Yesterday", "Earlier"][group])
                            FinalCard(padding: 18) {
                                VStack(spacing: 0) {
                                    ForEach(rows) { exchange in
                                        Button { reopen(exchange) } label: { row(exchange) }
                                        if exchange.id != rows.last?.id { Divider() }
                                    }
                                }
                            }
                        }
                    }
                    if store.history.isEmpty {
                        Text("Your questions will appear here.").pFont(V10.body, color: P.text2).padding(8)
                    } else if (0..<3).allSatisfy({ matching($0).isEmpty }) {
                        Text("No matching questions.").pFont(V10.body, color: P.text2).padding(8)
                    }
                }.padding(V10.inset)
            }
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            FinalPushHeader("Recent questions") {
                Button("Clear") { clear = true }.pFont(V10.body, .medium).disabled(store.history.isEmpty)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .confirmationDialog("Clear recent questions?", isPresented: $clear, titleVisibility: .visible) {
            Button("Clear history", role: .destructive) { store.clearHistory() }
        } message: { Text("This removes your saved question history from this device.") }
    }

    private func row(_ exchange: MintAskExchange) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                Text(exchange.question).pFont(V10.body, .medium).multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                Text(exchange.date.formatted(date: .omitted, time: .shortened)).pFont(10, color: P.text2)
            }
            HStack(spacing: 10) {
                FinalBadge(text: verdict(exchange.answer.kind), tint: exchange.answer.kind == .over || exchange.answer.kind == .shifts ? V10.peach : V10.mint)
                Text(exchange.answer.explanation).pFont(V10.caption, color: P.text2).lineLimit(1)
            }
        }.padding(.vertical, 16)
    }

    private func verdict(_ kind: MintAskAnswer.Kind) -> String {
        switch kind {
        case .easy: "Fits"
        case .shifts: "Tight"
        case .over: "Not this month"
        case .insight: "Explained"
        case .unavailable: "Needs data"
        }
    }
}
