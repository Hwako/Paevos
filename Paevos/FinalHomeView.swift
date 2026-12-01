import SwiftUI

struct FinalHomeView: View {
    @Binding var tab: Int
    @Binding var activitySegment: Int
    let data: MintActivityData
    let ask: MintAskStore
    @State private var day: Int?
    @State private var showsTransactions = false
    @State private var showsBills = false
    @State private var showsAfford = false

    var body: some View {
        NavigationStack {
            PaevosPage {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        FinalHeader()
                        Text(data.dayLabel(data.day)).pFont(V10.label, color: P.text2).padding(.horizontal, 8)
                        FinalCard {
                            VStack(alignment: .leading, spacing: 22) {
                                HStack(alignment: .top) {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Spent this month").pFont(V10.label, color: P.text2)
                                        Text(MintActivityData.money(data.spent)).pFont(V10.number, .extraLight, tracking: -0.045)
                                    }
                                    Spacer(minLength: 4)
                                    if !data.usual.isEmpty {
                                        let difference = data.usual.values.reduce(0, +) - data.spent
                                        FinalBadge(text: MintActivityData.money(abs(difference)) + (difference >= 0 ? " under usual" : " over usual"),
                                                   tint: difference >= 0 ? V10.mint : V10.peach,
                                                   ink: difference >= 0 ? P.forest : V10.over)
                                    }
                                }
                                FinalDayRibbon(data: data) { day = $0 }
                                HStack {
                                    Text("Nov 1")
                                    Spacer()
                                    Text("Each stripe is a day, darker is more")
                                    Spacer()
                                    Text("Nov \(data.daysInMonth)")
                                }.pFont(10, color: P.text2)
                            }
                        }
                        HStack(spacing: 10) {
                            shortcut("Budget", symbol: "slider.horizontal.3", tint: V10.mint) { activitySegment = 1; tab = 2 }
                            shortcut("Ask", symbol: "arrow.up", tint: P.forest) { tab = 1 }
                            shortcut("Afford it", symbol: "dollarsign.circle", tint: V10.sky) { showsAfford = true }
                            shortcut("Bills", symbol: "text.document", tint: V10.peach) { showsBills = true }
                        }
                        FinalSection(title: "Coming up", trailing: "All bills", action: { showsBills = true })
                        HStack(spacing: 10) {
                            ForEach(Array(FinalBill.sample.prefix(2))) { bill in
                                Button { showsBills = true } label: { FinalBillTile(bill: bill) }
                            }
                        }
                        FinalSection(title: "Recent", trailing: "See all", action: { showsTransactions = true })
                        FinalCard(padding: 18) {
                            VStack(spacing: 0) {
                                ForEach(Array(data.purchases.prefix(3))) { purchase in
                                    FinalPurchaseRow(purchase: purchase,
                                                     subtitle: purchase.category.rawValue + (purchase.pending ? ", pending" : ", " + data.dayLabel(purchase.day)))
                                    if purchase.id != data.purchases.prefix(3).last?.id { Divider() }
                                }
                            }
                        }
                        Color.clear.frame(height: 110)
                    }.padding(.horizontal, V10.inset)
                }
            }
            .modifier(FinalScrolledHeader(title: "Home", brand: true))
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $day) { FinalDayDetail(day: $0, data: data) }
            .navigationDestination(isPresented: $showsTransactions) { MintTransactionsView(data: data, tab: $tab) }
            .navigationDestination(isPresented: $showsBills) { FinalBillsView(bills: FinalBill.sample) }
            .sheet(isPresented: $showsAfford) {
                FinalAffordSheet(store: ask) { value in
                    ask.ask("Can I afford a \(MintAskStore.money(value)) purchase?", amount: value)
                    showsAfford = false
                    tab = 1
                }
            }
            .overlay(alignment: .bottom) { PaevosTabBar(selection: $tab).padding(.bottom, MintNavToken.inset) }
        }.buttonStyle(.plain)
    }

    private func shortcut(_ title: String, symbol: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            FinalCard(padding: 10) {
                VStack(spacing: 10) {
                    Image(systemName: symbol).font(.system(size: 20))
                        .foregroundStyle(title == "Ask" ? P.lime : P.forest)
                        .frame(width: 38, height: 38).background(tint, in: Circle())
                    Text(title).pFont(V10.caption, .medium)
                }.frame(maxWidth: .infinity)
            }
        }
    }
}

struct FinalDayRibbon: View {
    let data: MintActivityData
    let select: (Int) -> Void
    var body: some View {
        HStack(spacing: 3) {
            ForEach(1...data.daysInMonth, id: \.self) { day in
                let elapsed = day <= data.day && day <= data.daily.count
                Button { select(day) } label: {
                    Capsule()
                        .fill(elapsed ? V10.heatColor(data.daily[day - 1], maximum: data.daily.max() ?? 1) : .clear)
                        .overlay(Capsule().strokeBorder(elapsed ? .clear : P.hairline, style: StrokeStyle(lineWidth: 1, dash: [3, 2])))
                        .overlay {
                            if day == data.day { Capsule().inset(by: -3).stroke(P.forest, lineWidth: 1.5) }
                        }
                }
                .disabled(!elapsed)
                .accessibilityLabel(data.dayLabel(day))
                .accessibilityValue(elapsed ? MintActivityData.money(data.daily[day - 1]) : "Future day")
            }
        }.frame(height: 64).padding(.vertical, 4)
    }
}

struct FinalBill: Identifiable {
    let id: String
    let name: String
    let amount: Int
    let date: String
    let countdown: String
    static let sample = [
        FinalBill(id: "insurance", name: "Car insurance", amount: 142, date: "Fri 13", countdown: "Tomorrow"),
        FinalBill(id: "spotify", name: "Spotify", amount: 12, date: "Sun 15", countdown: "In 3 days"),
        FinalBill(id: "phone", name: "Phone", amount: 58, date: "Wed 18", countdown: "In 6 days"),
        FinalBill(id: "netflix", name: "Netflix", amount: 15, date: "Sun 22", countdown: "In 10 days"),
        FinalBill(id: "rent", name: "Rent", amount: 1350, date: "Dec 1", countdown: "Next month")
    ]
}

struct FinalBillTile: View {
    let bill: FinalBill
    var body: some View {
        FinalCard(tint: V10.peach, padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(bill.date).pFont(V10.caption, .medium, color: V10.over)
                        .padding(.horizontal, 10).padding(.vertical, 4).background(.white, in: Capsule())
                    Spacer(minLength: 2)
                    Text(bill.countdown).pFont(10, color: V10.over)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(bill.name).pFont(V10.label, .medium)
                    Text(bill.amount.goalMoney).pFont(24, .light)
                }
            }
        }
    }
}

struct FinalBillsView: View {
    let bills: [FinalBill]
    var body: some View {
        PaevosPage {
            ScrollView {
                VStack(spacing: 16) {
                    ForEach(bills) { FinalBillTile(bill: $0) }
                    Text("Sample bills • connect and sync for your own bills.").pFont(V10.caption, color: P.text2)
                }.padding(V10.inset)
            }
        }
        .safeAreaInset(edge: .top, spacing: 0) { FinalPushHeader("All bills") }
        .toolbar(.hidden, for: .navigationBar)
    }
}

struct FinalAffordSheet: View {
    let store: MintAskStore
    var initialAmount = ""
    let continueInAsk: (Double) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @FocusState private var focused: Bool
    private var value: Double? { Double(text.replacingOccurrences(of: ",", with: ".")) }
    private var answer: MintAskAnswer? { value.map(store.affordability) }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("Can I afford it?").pFont(V10.section, .medium)
                Spacer()
                RoundButton(systemName: "xmark") { dismiss() }.accessibilityLabel("Close")
            }
            HStack(spacing: 0) {
                Text("$").pFont(V10.number, .extraLight, color: P.text2)
                TextField("0", text: $text).keyboardType(.decimalPad).focused($focused)
                    .pFont(V10.number, .extraLight).tint(P.mintCoin)
                    .accessibilityLabel("Purchase amount")
            }
            HStack(spacing: 8) {
                Text("Quick").pFont(V10.caption, color: P.text2)
                ForEach([50, 100, 250], id: \.self) { amount in
                    Button { text = String(amount) } label: {
                        FinalBadge(text: amount.goalMoney, tint: P.forest.opacity(0.07))
                    }
                }
            }
            if let answer {
                FinalCard(tint: answer.kind == .easy ? V10.mint : V10.peach, padding: 20) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(answer.title).pFont(V10.label, .medium, color: answer.kind == .easy ? P.forest : V10.over)
                        if let daily = answer.dailyAfter, let after = answer.after, after >= 0 {
                            Text("Safe a day falls to " + MintAskStore.money(daily)).pFont(24, .light)
                            Text(MintAskStore.money(after) + " left this month.").pFont(V10.label)
                        } else {
                            Text(answer.explanation).pFont(V10.body)
                        }
                        Text(answer.source).pFont(10, color: P.text2)
                    }
                }
            }
            Button {
                guard let value, value > 0, value.isFinite else { return }
                continueInAsk(value)
            } label: { PrimaryButton(title: "Ask Paevos about it") }
            .disabled(value == nil || (value ?? 0) <= 0)
            Text("Read only. Paevos never moves money.").pFont(V10.caption, color: P.text2)
            Spacer(minLength: 0)
        }
        .padding(24).background(.white)
        .presentationDetents([.large]).presentationDragIndicator(.visible)
        .onAppear { text = initialAmount; focused = true }
    }
}
