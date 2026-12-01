import SwiftUI

struct HandoffCalendar: View {
    let transactions: [ManualTransaction]
    let monthlyBudget: Double
    @State private var selectedDay: Int?
    private let calendar = Calendar.current
    private var days: [Int] { Array(calendar.range(of: .day, in: .month, for: Handoff.now) ?? 1..<31) }
    private var firstOffset: Int {
        let start = calendar.date(from: calendar.dateComponents([.year, .month], from: Handoff.now)) ?? Handoff.now
        return (calendar.component(.weekday, from: start) - calendar.firstWeekday + 7) % 7
    }
    private var totals: [Int: Double] {
        Dictionary(grouping: transactions, by: { calendar.component(.day, from: $0.date) })
            .mapValues { $0.reduce(0) { $0 + Double($1.amountCents) / 100 } }
    }
    var body: some View {
        let today = calendar.component(.day, from: Handoff.now)
        let daily = monthlyBudget / Double(max(days.count, 1))
        VStack(spacing: 12) {
            HStack {
                ForEach(0..<7) { index in
                    Text(calendar.veryShortStandaloneWeekdaySymbols[(index + calendar.firstWeekday - 1) % 7])
                        .font(Handoff.caption).foregroundStyle(Handoff.muted).frame(maxWidth: .infinity)
                }
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 7), spacing: 7) {
                ForEach(0..<firstOffset, id: \.self) { _ in Color.clear.frame(height: 38) }
                ForEach(days, id: \.self) { day in
                    let over = daily > 0 && (totals[day] ?? 0) > daily
                    Button { selectedDay = day } label: {
                        Text(day.formatted()).font(Handoff.body.weight(.medium))
                            .foregroundStyle(over ? Handoff.warm : day > today ? Handoff.muted : Handoff.calendarUnderInk)
                            .frame(maxWidth: .infinity, minHeight: 40)
                            .background(over ? Handoff.warm.opacity(0.13) : day > today ? .clear : Handoff.calendarUnder, in: RoundedRectangle(cornerRadius: 11))
                            .overlay(RoundedRectangle(cornerRadius: 11).strokeBorder(day == today ? Handoff.calendarToday : over ? Handoff.warm.opacity(0.4) : day > today ? Handoff.rule : Handoff.calendarUnderEdge, lineWidth: day == today ? 2 : 1))
                    }.buttonStyle(.plain)
                        .accessibilityLabel("Day \(day), \((totals[day] ?? 0).formatted(.currency(code: "USD"))) spent")
                }
            }
            Divider().padding(.top, 2)
            HStack {
                RoundedRectangle(cornerRadius: 3).fill(Handoff.calendarKey).frame(width: 9, height: 9)
                Text(monthlyBudget > 0 ? "Under " + daily.formatted(.currency(code: "USD").precision(.fractionLength(0))) : "No daily guide")
                RoundedRectangle(cornerRadius: 3).fill(Handoff.warm).frame(width: 9, height: 9)
                Text("Over")
                Spacer()
                Text("\((1...today).filter { (totals[$0] ?? 0) <= daily }.count) of \(today) days under").foregroundStyle(Handoff.ink)
            }.font(Handoff.caption).foregroundStyle(Handoff.muted)
            if let selectedDay {
                HStack {
                    Text("Day \(selectedDay)")
                    Spacer()
                    Text(totals[selectedDay] ?? 0, format: .currency(code: "USD"))
                }.font(Handoff.body)
            }
        }
    }
}

struct HandoffPayoffs: View {
    let ledger: HandoffLedger
    @State private var adding = false
    @State private var selected: HandoffPayoff?
    /// Months to clear a balance at its APR and monthly payment; nil when the payment never covers interest.
    private func months(_ payoff: HandoffPayoff) -> Int? {
        let rate = payoff.apr / 1200
        guard payoff.monthly > 0 else { return nil }
        if rate == 0 { return Int(ceil(payoff.balance / payoff.monthly)) }
        let inner = 1 - rate * payoff.balance / payoff.monthly
        guard inner > 0 else { return nil }
        return Int(ceil(-log(inner) / log(1 + rate)))
    }
    private func monthLabel(_ months: Int) -> String {
        (Calendar.current.date(byAdding: .month, value: months, to: Handoff.now) ?? Handoff.now).formatted(.dateTime.month(.abbreviated).year())
    }
    var body: some View {
        let plan = ledger.payoffs.map { (payoff: $0, months: months($0)) }.sorted { ($0.months ?? .max) < ($1.months ?? .max) }
        let highest = ledger.payoffs.max { $0.apr < $1.apr }?.id
        let last = plan.compactMap(\.months).max()
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                HandoffLabel(title: "PAYING DOWN")
                Spacer()
                Text(ledger.payoffs.reduce(0) { $0 + $1.balance }, format: .currency(code: "USD")).font(Handoff.caption).foregroundStyle(Handoff.secondary)
            }.padding(.bottom, 14)
            if let last, !plan.isEmpty, plan.allSatisfy({ $0.months != nil }) {
                (Text("You’ll be debt-free by ") + Text(monthLabel(last)).fontWeight(.semibold).foregroundColor(Handoff.ink)
                 + Text(" if you keep paying ") + Text(ledger.payoffs.reduce(0) { $0 + $1.monthly }.formatted(.currency(code: "USD").precision(.fractionLength(0)))).fontWeight(.semibold).foregroundColor(Handoff.ink) + Text(" a month."))
                    .font(.system(size: 14, weight: .medium)).lineSpacing(3).foregroundStyle(Handoff.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 16).padding(.vertical, 14)
                    .background(Handoff.surface, in: RoundedRectangle(cornerRadius: 18)).overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(Handoff.rule))
                    .padding(.horizontal, -6).padding(.bottom, 14)
            }
            if ledger.payoffs.isEmpty { Text("Add a payoff to track a debt you’re working on.").font(Handoff.body).foregroundStyle(Handoff.muted).padding(.bottom, 12) }
            VStack(spacing: 0) {
                ForEach(Array(plan.enumerated()), id: \.element.payoff.id) { index, item in
                    Button { selected = item.payoff } label: { row(item.payoff, months: item.months, next: index == 0, first: item.payoff.id == highest && ledger.payoffs.count > 1) }.buttonStyle(.plain)
                }
                HStack(alignment: .top, spacing: 14) {
                    Circle().strokeBorder(Handoff.muted).background(Handoff.background, in: Circle()).frame(width: 8, height: 8).frame(width: 14).padding(.top, 8)
                    Button("+ Add a payoff") { adding = true }.font(.system(size: 13, weight: .medium)).foregroundStyle(Handoff.secondary).frame(minHeight: 28)
                    Spacer()
                }.padding(.bottom, 22)
                if !plan.isEmpty {
                    HStack(spacing: 14) {
                        Circle().fill(Handoff.positive).frame(width: 12, height: 12).frame(width: 14)
                        Text("Debt-free").font(.system(size: 12.5, weight: .semibold)).foregroundStyle(Handoff.positive)
                        Spacer()
                    }
                }
            }.background(alignment: .topLeading) { Rectangle().fill(Handoff.rule).frame(width: 2).padding(.leading, 6).padding(.top, 8).padding(.bottom, 8) }
        }
        .sheet(isPresented: $adding) { HandoffPayoffEditor(ledger: ledger) }
        .sheet(item: $selected) { HandoffPayoffDetail(ledger: ledger, payoffID: $0.id) }
    }
    private func row(_ payoff: HandoffPayoff, months: Int?, next: Bool, first: Bool) -> some View {
        let paid = max(0, min(1, 1 - payoff.balance / max(payoff.original, 1)))
        return HStack(alignment: .top, spacing: 14) {
            Circle().fill(next ? Handoff.coral : Handoff.background).overlay(Circle().strokeBorder(next ? Handoff.coral : Handoff.faint, lineWidth: 2)).frame(width: 12, height: 12).frame(width: 14).padding(.top, 4)
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Text(months.map { "Paid off " + monthLabel($0) } ?? "Payment too low").font(.system(size: 12.5, weight: .semibold)).foregroundStyle(Handoff.muted)
                    Spacer(minLength: 4)
                    if first { Text("PAY FIRST · HIGHEST APR").font(.system(size: 9, weight: .semibold)).tracking(0.4).foregroundStyle(Handoff.coralInk).padding(.horizontal, 7).padding(.vertical, 3).background(Handoff.coral.opacity(0.15), in: Capsule()) }
                }
                HStack(spacing: 9) {
                    Image(systemName: payoff.icon ?? "creditcard").font(.system(size: 15, weight: .regular)).foregroundStyle(Handoff.coral)
                        .frame(width: 38, height: 38).background(Handoff.surface, in: RoundedRectangle(cornerRadius: 12)).overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Handoff.rule))
                    VStack(alignment: .leading, spacing: 0) {
                        HStack { Text(payoff.name); Spacer(); Text(payoff.balance.rounded(.toNearestOrAwayFromZero).formatted(.currency(code: "USD").precision(.fractionLength(0)))) }.font(.system(size: 15, weight: .semibold))
                        HandoffProgress(value: paid, color: Handoff.coral).padding(.top, 8).padding(.bottom, 6)
                        HStack {
                            Text(payoff.apr.formatted(.number.precision(.fractionLength(0...2))) + "% APR · " + payoff.monthly.formatted(.currency(code: "USD").precision(.fractionLength(0))) + "/mo")
                            Spacer()
                            Text("\(Int((paid * 100).rounded()))% paid")
                        }.font(.system(size: 11, weight: .medium)).foregroundStyle(Handoff.muted)
                    }
                }
            }.padding(.bottom, 18)
        }.contentShape(Rectangle())
    }
}

struct HandoffPayoffEditor: View {
    let ledger: HandoffLedger
    var payoff: HandoffPayoff?
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var balance = ""
    @State private var monthly = ""
    @State private var apr = ""
    @State private var delete = false
    private var valid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        (Double(balance) ?? -1) >= 0 && (Double(balance) ?? .infinity) <= 1_000_000_000 &&
        (Double(monthly) ?? -1) >= 0 && (Double(monthly) ?? .infinity) <= 1_000_000_000 &&
        (Double(apr) ?? -1) >= 0 && (Double(apr) ?? .infinity) <= 100
    }
    var body: some View {
        HandoffFormSheet(title: payoff == nil ? "Add payoff" : "Edit payoff") {
            HandoffField(title: "What are you paying down?", placeholder: "e.g. Credit card", text: $name)
            HandoffField(title: "Balance remaining", placeholder: "0", text: $balance, currency: true)
            HandoffField(title: "Monthly payment", placeholder: "0", text: $monthly, currency: true)
            HandoffField(title: "Interest rate (APR %)", placeholder: "0", text: $apr)
            Text("Manually tracked. Updating a balance does not make a payment.").font(Handoff.caption).foregroundStyle(Handoff.muted)
            if let balance = Double(balance), let payment = Double(monthly), let apr = Double(apr), payment <= balance * apr / 1200 {
                Text("This payment does not cover the estimated monthly interest.").font(Handoff.caption).foregroundStyle(Handoff.warm)
            }
            HandoffPrimaryButton(title: "Save payoff") {
                guard valid, let balance = Double(balance), let monthly = Double(monthly), let apr = Double(apr) else { return }
                let value = HandoffPayoff(id: payoff?.id ?? UUID(), name: name, balance: balance, original: max(payoff?.original ?? balance, balance), monthly: monthly, apr: apr)
                if let index = ledger.payoffs.firstIndex(where: { $0.id == value.id }) { ledger.payoffs[index] = value }
                else { ledger.payoffs.append(value) }
                ledger.save(); dismiss()
            }.disabled(!valid)
            if payoff != nil { Button("Delete payoff") { delete = true }.font(Handoff.body).foregroundStyle(Handoff.negative).padding(.vertical, 8) }
        }.onAppear {
            if let payoff { name = payoff.name; balance = String(payoff.balance); monthly = String(payoff.monthly); apr = String(payoff.apr) }
        }.alert("Delete payoff?", isPresented: $delete) {
            Button("Delete", role: .destructive) { ledger.payoffs.removeAll { $0.id == payoff?.id }; ledger.save(); dismiss() }
        }
    }
}

struct HandoffAsk: View {
    let spending: Double?
    let bills: Double?
    let progress: Double?
    @Binding var question: String
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                // Four short strokes around an open centre, as in the design's Ask badge.
                Canvas { context, size in
                    let c = CGPoint(x: size.width / 2, y: size.height / 2)
                    var path = Path()
                    for (dx, dy) in [(0.0, -1.0), (0.0, 1.0), (-1.0, 0.0), (1.0, 0.0)] {
                        path.move(to: CGPoint(x: c.x + dx * 2.5, y: c.y + dy * 2.5)); path.addLine(to: CGPoint(x: c.x + dx * 6, y: c.y + dy * 6))
                    }
                    context.stroke(path, with: .color(Handoff.affordIcon), style: StrokeStyle(lineWidth: 1.4, lineCap: .round))
                }.frame(width: 14, height: 14).accessibilityHidden(true)
                Text(Handoff.fixtures ? "Ask about your money · Demo" : "Ask about your money").font(Handoff.body.weight(.semibold))
            }.padding(.horizontal, 12).frame(height: 32).handoffSurface(radius: 30)
            VStack(alignment: .leading, spacing: 0) {
                Text("What’s on").fixedSize(horizontal: false, vertical: true).frame(height: 38.5)
                Text("your mind?").fixedSize(horizontal: false, vertical: true).frame(height: 38.5)
            }.font(Handoff.headline).tracking(-1.65).padding(.top, 40)
            Text("Your money, a little clearer.").font(.system(size: 14)).foregroundStyle(Handoff.muted).padding(.top, 10)
            Text("A LOOK AT YOUR MONEY").font(Handoff.askEyebrow).tracking(1.3).foregroundStyle(Handoff.muted).padding(.top, 34)
            HStack(alignment: .top, spacing: 10) {
                HandoffAskStat(value: spending?.formatted(.currency(code: "USD").precision(.fractionLength(0))) ?? "—", label: "Spent this month")
                HandoffAskStat(value: bills?.formatted(.currency(code: "USD").precision(.fractionLength(0))) ?? "—", label: "Bills ahead")
                HandoffAskStat(value: progress.map { $0.formatted(.percent.precision(.fractionLength(0))) } ?? "—", label: "Emergency fund")
            }.padding(.top, 14)
            Text("ASK ABOUT").font(Handoff.askEyebrow).tracking(1.3).foregroundStyle(Handoff.muted).padding(.top, 26)
            VStack(spacing: 0) {
                ForEach(["Could I spend $150 this weekend?", "What bills are coming up?", "Where could I cut back?"], id: \.self) { prompt in
                    Button { question = prompt } label: {
                        HStack { Text(prompt); Spacer(); Image(systemName: "chevron.right").foregroundStyle(Handoff.muted) }
                            .font(Handoff.body).frame(minHeight: 45)
                    }.buttonStyle(.plain)
                    if prompt != "Where could I cut back?" { Rectangle().fill(Handoff.rule).frame(height: 1) }
                }
            }.padding(.top, 8)
        }
    }
}

struct HandoffAskStat: View {
    let value: String
    let label: String
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(value).font(Handoff.statistic).tracking(-1).monospacedDigit().minimumScaleFactor(0.6).lineLimit(1)
            Text(label).font(Handoff.accountKind).foregroundStyle(Handoff.muted).lineLimit(1)
            Rectangle().fill(Handoff.rule).frame(height: 1).padding(.top, 8)
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
}
