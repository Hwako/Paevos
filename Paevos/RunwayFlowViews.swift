import SwiftUI

// MARK: - Shared motion

struct RunwayPressStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.94 : 1)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.975 : 1)
            .animation(.spring(response: 0.14, dampingFraction: 0.9), value: configuration.isPressed)
    }
}

struct RunwayReveal: ViewModifier {
    let order: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var visible = false

    func body(content: Content) -> some View {
        content
            .opacity(visible ? 1 : 0)
            .offset(y: visible || reduceMotion ? 0 : 8)
            .onAppear {
                withAnimation(reduceMotion ? .easeOut(duration: 0.16) : .spring(response: 0.5, dampingFraction: 0.86).delay(Double(order) * 0.05)) {
                    visible = true
                }
            }
    }
}

extension View {
    func runwayReveal(_ order: Int) -> some View { modifier(RunwayReveal(order: order)) }
}

// MARK: - Runway home

struct RunwayHomeScreen: View {
    @Binding var selectedTab: PvTab
    @State private var balanceHistory = false
    @State private var guide = false
    @State private var payment = false
    @State private var week = false
    @State private var settings = false

    var body: some View {
        NavigationStack {
            PaevosPage {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(spacing: 8) {
                            CoinMark(size: 23)
                            Text("paevos").pFont(22, .semiBold)
                            Spacer()
                            Button { settings = true } label: { Image(systemName: "line.3.horizontal").font(.system(size: 17, weight: .medium)).frame(width: 40, height: 40).background(Color.white, in: Circle()) }
                                .buttonStyle(RunwayPressStyle()).accessibilityLabel("Settings")
                        }.runwayReveal(0)
                        Text("THURSDAY, NOV 12").pFont(13, .medium, tracking: 0.08, color: P.text2).padding(.top, 28).runwayReveal(1)
                        Text("Your runway.").pFont(43, .extraLight, tracking: -0.035).padding(.top, 8).runwayReveal(2)
                        Button { balanceHistory = true } label: { runwayHero }.buttonStyle(RunwayPressStyle()).padding(.top, 22).runwayReveal(3)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("This week").pFont(27, .semiBold)
                            Text("Nothing needs your attention today.").pFont(16, .regular, color: P.text2)
                        }.padding(.top, 30).runwayReveal(4)
                        VStack(alignment: .leading, spacing: 0) {
                            HStack { Text("Next up").pFont(27, .semiBold); Spacer(); Text("See all").pFont(14, .medium, color: P.forest) }
                            Button { payment = true } label: { RunwayOpenRow(symbol: "car", title: "Car insurance", detail: "Tomorrow, Nov 13 · Checking after $3,276", amount: "−$142") }.buttonStyle(RunwayPressStyle())
                            Divider().overlay(P.hairline)
                            RunwayOpenRow(symbol: "calendar", title: "Rent", detail: "Thu, Nov 20 · Keeps housing on track", amount: "−$915")
                            Divider().overlay(P.hairline)
                            RunwayOpenRow(symbol: "creditcard", title: "Payday", detail: "Tue, Dec 2 · Income to rebuild your cushion", amount: "+$2,464", positive: true)
                        }.padding(.top, 28).runwayReveal(5)
                        Button { week = true } label: { VStack(alignment: .leading, spacing: 10) {
                            Text("Your cushion").pFont(25, .semiBold)
                            HStack(alignment: .lastTextBaseline, spacing: 8) { Text("$996").pFont(43, .extraLight); Text("protected").pFont(20, .regular, color: P.text2); Spacer(); RunwayCushionBars() }
                        }.padding(20).frame(maxWidth: .infinity, alignment: .leading).background(Color(hex: 0xDDEFE1), in: RoundedRectangle(cornerRadius: 26)) }.buttonStyle(RunwayPressStyle()).padding(.top, 24).runwayReveal(6)
                        Text("Your plan is keeping the next three weeks covered.").pFont(14, .regular, color: P.text2).frame(maxWidth: .infinity, alignment: .center).padding(.top, 18)
                    }
                    .padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 120)
                }
            }
            .sheet(isPresented: $balanceHistory) { BalanceHistorySheet() }
            .sheet(isPresented: $guide) { DailyGuideSheet() }
            .sheet(isPresented: $settings) { RunwaySettingsSheet() }
            .navigationDestination(isPresented: $payment) { PaymentDetailScreen() }
            .navigationDestination(isPresented: $week) { WeekDetailScreen() }
        }
    }

    private var runwayHero: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("NOVEMBER, IN MOTION").pFont(13, .medium, tracking: 0.11, color: .white.opacity(0.72))
            Text("$1,407").pFont(54, .extraLight, tracking: -0.035, color: .white).padding(.top, 10).monospacedDigit()
            Text("free after bills").pFont(19, .regular, color: .white.opacity(0.66))
            RunwayHeroChart().frame(height: 150).padding(.top, 14)
        }
        .padding(22).frame(maxWidth: .infinity, alignment: .leading)
        .background(P.forestGradient, in: RoundedRectangle(cornerRadius: 30))
        .overlay(RoundedRectangle(cornerRadius: 30).stroke(P.gold.opacity(0.55), lineWidth: 1))
        .shadow(color: P.forest.opacity(0.2), radius: 18, y: 8)
    }
}

private struct RunwayOpenRow: View {
    let symbol: String; let title: String; let detail: String; let amount: String
    var positive = false
    var body: some View { HStack(spacing: 14) { RunwayGlyph(symbol: symbol, size: 42); VStack(alignment: .leading, spacing: 3) { Text(title).pFont(18, .semiBold); Text(detail).pFont(13, .regular, color: P.text2).lineLimit(2) }; Spacer(minLength: 8); Text(amount).pFont(20, .regular, color: positive ? P.positive : P.text).monospacedDigit() }.padding(.vertical, 14) }
}

private struct RunwayCushionBars: View {
    var body: some View { VStack(alignment: .leading, spacing: 6) { Capsule().fill(P.mintCoin.opacity(0.55)).frame(width: 82, height: 12); Capsule().fill(P.chartGreen).frame(width: 126, height: 12); Capsule().fill(P.forest).frame(width: 162, height: 12) } }
}

private struct RunwayHeroChart: View {
    var body: some View { Canvas { context, size in
        let points: [CGFloat] = [0.33, 0.24, 0.41, 0.35, 0.52, 0.61, 0.73]
        var line = Path()
        for (index, value) in points.enumerated() { let point = CGPoint(x: CGFloat(index) / CGFloat(points.count - 1) * size.width, y: (1 - value) * (size.height - 30)); if index == 0 { line.move(to: point) } else { line.addLine(to: point) } }
        context.stroke(line, with: .color(P.lime), style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
        let labels = ["Now", "Car insurance", "Rent", "Payday"]
        for (index, label) in labels.enumerated() { let x = CGFloat(index) / 3 * size.width; context.draw(Text(label).font(.system(size: 11)).foregroundColor(.white.opacity(0.7)), at: CGPoint(x: x, y: size.height - 8), anchor: index == 0 ? .leading : index == labels.count - 1 ? .trailing : .center) }
    }}
}

// MARK: - Root weekly pace screen (matches the approved concept, not a generic analytics tab)

struct RunwayWeekRoot: View {
    @Binding var selectedTab: PvTab
    @State private var dining = false
    @State private var ask = false

    var body: some View {
        NavigationStack {
            PaevosPage {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        HStack { CoinMark(size: 22); Text("paevos").pFont(21, .semiBold); Spacer(); Image(systemName: "line.3.horizontal").frame(width: 40, height: 40).background(Color.white, in: Circle()) }
                        Text("NOV 9 — NOV 12").pFont(13, .medium, tracking: 0.08, color: P.text2).padding(.top, 30)
                        Text("This week.").pFont(43, .extraLight, tracking: -0.035).padding(.top, 8)
                        Text("$284").pFont(54, .extraLight, tracking: -0.035).monospacedDigit().padding(.top, 8)
                        Text("through Thursday").pFont(18, .regular, color: P.text2)
                        VStack(alignment: .leading, spacing: 12) {
                            HStack { Text("YOUR PACE").pFont(12, .medium, tracking: 0.12, color: .white.opacity(0.72)); Spacer(); VStack(alignment: .trailing, spacing: 1) { Text("$236").pFont(30, .extraLight, color: .white); Text("same days last week").pFont(12, .regular, color: .white.opacity(0.62)) } }
                            RunwayWeeklyChart().frame(height: 145)
                            HStack { Text("Mon"); Spacer(); Text("Tue"); Spacer(); Text("Wed"); Spacer(); Text("Thu") }.pFont(12, .regular, color: .white.opacity(0.65))
                        }.padding(20).background(P.forestGradient, in: RoundedRectangle(cornerRadius: 30)).padding(.top, 28)
                        Button { dining = true } label: { VStack(alignment: .leading, spacing: 8) { Text("WHAT CHANGED").pFont(12, .medium, tracking: 0.1, color: P.text2); Text("Dining is up $24.").pFont(29, .extraLight); Text("One dinner accounts for most of the change.").pFont(16, .regular, color: P.text2); Text("Explore dining →").pFont(16, .medium, color: P.forest) }.frame(maxWidth: .infinity, alignment: .leading).padding(20).background(Color(hex: 0xDDEFE1), in: RoundedRectangle(cornerRadius: 24)) }.buttonStyle(RunwayPressStyle()).padding(.top, 24)
                        Text("Where it went").pFont(28, .semiBold).padding(.top, 32)
                        RunwayWeekCategoryRow(symbol: "fork.knife", title: "Dining", amount: "$96", trend: [0.20, 0.55, 0.34, 0.72])
                        RunwayWeekCategoryRow(symbol: "cart", title: "Groceries", amount: "$78", trend: [0.58, 0.29, 0.68, 0.43])
                        RunwayWeekCategoryRow(symbol: "car", title: "Transport", amount: "$38", trend: [0.31, 0.61, 0.44, 0.52])
                        Button { ask = true } label: { Text("Ask Paevos about this week").pFont(17, .medium, color: P.forest).frame(maxWidth: .infinity, minHeight: 54).overlay(Capsule().stroke(P.forest, lineWidth: 1)) }.buttonStyle(RunwayPressStyle()).padding(.top, 24)
                    }.padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 120)
                }
            }
            .navigationDestination(isPresented: $dining) { DiningDetailScreen() }
            .sheet(isPresented: $ask) { DailyGuideSheet() }
        }
    }
}

private struct RunwayWeekCategoryRow: View {
    let symbol: String; let title: String; let amount: String; let trend: [CGFloat]
    var body: some View { HStack(spacing: 14) { RunwayGlyph(symbol: symbol, size: 42); Text(title).pFont(20, .semiBold); Spacer(); Text(amount).pFont(23, .extraLight); RunwayMiniTrend(values: trend).frame(width: 82, height: 28) }.padding(.vertical, 16).overlay(alignment: .bottom) { Rectangle().fill(P.hairline).frame(height: 0.5) } }
}

private struct RunwayMiniTrend: View {
    let values: [CGFloat]
    var body: some View { Canvas { context, size in var path = Path(); for (index, value) in values.enumerated() { let p = CGPoint(x: CGFloat(index) / CGFloat(values.count - 1) * size.width, y: (1 - value) * size.height); index == 0 ? path.move(to: p) : path.addLine(to: p) }; context.stroke(path, with: .color(P.chartGreen.opacity(0.75)), style: StrokeStyle(lineWidth: 1.7, lineCap: .round, lineJoin: .round)) } }
}

// MARK: - Root goals screen (directly follows the approved allocation / rings concept)

struct RunwayGoalsRoot: View {
    @Binding var selectedTab: PvTab
    @State private var detail: GoalRoute?
    enum GoalRoute: Identifiable { case emergency, debt; var id: Int { self == .emergency ? 0 : 1 } }

    var body: some View {
        NavigationStack {
            PaevosPage {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        HStack { CoinMark(size: 22); Text("paevos").pFont(21, .semiBold); Spacer(); Image(systemName: "line.3.horizontal").frame(width: 40, height: 40).background(Color.white, in: Circle()) }
                        Text("SAVING AND PAYING OFF").pFont(13, .medium, tracking: 0.08, color: P.text2).padding(.top, 30)
                        Text("Goals, in motion.").pFont(40, .extraLight, tracking: -0.035).padding(.top, 8)
                        VStack(alignment: .leading, spacing: 14) { Text("THE NEXT YEAR").pFont(12, .medium, tracking: 0.12, color: .white.opacity(0.68)); HStack(alignment: .lastTextBaseline, spacing: 10) { Text("$960").pFont(50, .extraLight, color: .white); Text("a month").pFont(20, .regular, color: .white.opacity(0.62)) }; RunwayAllocation().padding(.top, 6) }.padding(22).background(P.forestGradient, in: RoundedRectangle(cornerRadius: 30)).padding(.top, 26)
                        HStack(spacing: 16) { RunwayGoalMilestone(symbol: "coins", text: "Emergency fund · Oct 2027"); Divider().frame(height: 38); RunwayGoalMilestone(symbol: "creditcard", text: "Debt free · Sep 2030") }.padding(.vertical, 20)
                        Text("Saving").pFont(28, .semiBold)
                        Button { detail = .emergency } label: { RunwayGoalRow(title: "Emergency fund", detail: "$1,850 of $5,000", date: "Oct 2027", progress: 0.37) }.buttonStyle(RunwayPressStyle())
                        Button { detail = .emergency } label: { RunwayGoalRow(title: "Japan trip", detail: "$640 of $2,400", date: "Nov 2027", progress: 0.27) }.buttonStyle(RunwayPressStyle())
                        Text("Paying off").pFont(28, .semiBold).padding(.top, 28)
                        Button { detail = .debt } label: { RunwayGoalRow(title: "Sapphire ••0816", detail: "$142 toward it this month", date: "$1,057 left", progress: 0.68, debt: true) }.buttonStyle(RunwayPressStyle())
                    }.padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 120)
                }
            }
            .sheet(item: $detail) { route in GoalDetailSheet(isDebt: route == .debt) }
        }
    }
}

private struct RunwayAllocation: View { var body: some View { GeometryReader { proxy in HStack(spacing: 3) { ForEach([0.19, 0.13, 0.25, 0.23, 0.08, 0.12], id: \.self) { share in Capsule().fill(.white.opacity(share == 0.19 ? 0.85 : 0.25)).frame(width: proxy.size.width * share - 3) } } }.frame(height: 12) } }
private struct RunwayGoalMilestone: View { let symbol: String; let text: String; var body: some View { HStack(spacing: 8) { Image(systemName: symbol).foregroundStyle(P.chartGreen); Text(text).pFont(13, .medium) }.frame(maxWidth: .infinity, alignment: .leading) } }
private struct RunwayGoalRow: View { let title: String; let detail: String; let date: String; let progress: CGFloat; var debt = false; var body: some View { HStack(spacing: 16) { ZStack { Circle().stroke(P.mintCoin.opacity(0.25), lineWidth: 8); Circle().trim(from: 0, to: progress).stroke(debt ? P.forest : P.chartGreen, style: StrokeStyle(lineWidth: 8, lineCap: .round)).rotationEffect(.degrees(-90)); Text("\(Int(progress * 100))%").pFont(13, .medium) }.frame(width: 62, height: 62); VStack(alignment: .leading, spacing: 4) { Text(title).pFont(20, .semiBold); Text(detail).pFont(15, .regular, color: P.text2) }; Spacer(); Text(date).pFont(16, .medium).multilineTextAlignment(.trailing) }.padding(.vertical, 16).overlay(alignment: .bottom) { Rectangle().fill(P.hairline).frame(height: 0.5) } } }

private struct GoalDetailSheet: View { let isDebt: Bool; @Environment(\.dismiss) private var dismiss; var body: some View { PaevosPage { VStack(alignment: .leading, spacing: 18) { HStack { Text(isDebt ? "Payoff plan" : "Emergency fund").pFont(27, .semiBold); Spacer(); Button { dismiss() } label: { Image(systemName: "xmark").frame(width: 40, height: 40).background(Color.white, in: Circle()) } }; Text(isDebt ? "$1,057 left" : "$1,850 saved").pFont(46, .extraLight); RunwayKeyValueCard(rows: isDebt ? [("Monthly payment", "$142"), ("Projected payoff", "Sep 2030"), ("Interest", "24.99% APR")] : [("Target", "$5,000"), ("Monthly contribution", "$180"), ("Projected finish", "Oct 2027")]); Button(isDebt ? "Adjust payoff" : "Adjust contribution") { }.pFont(16, .medium, color: .white).frame(maxWidth: .infinity, minHeight: 52).background(P.forest, in: Capsule()) }.padding(20) }.presentationDetents([.medium, .large]).presentationDragIndicator(.visible) } }

// MARK: - Balance history

struct BalanceHistorySheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var period = 0
    private let periods = ["7 days", "Month", "3 months"]

    var body: some View {
        NavigationStack {
            PaevosPage {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        HStack {
                            Text("Checking balance").pFont(28, .semiBold)
                            Spacer()
                            Button { dismiss() } label: {
                                Image(systemName: "xmark").font(.system(size: 15, weight: .medium))
                                    .frame(width: 40, height: 40).background(Color.white, in: Circle())
                            }.buttonStyle(RunwayPressStyle()).accessibilityLabel("Close")
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text("$3,418").pFont(46, .extraLight).monospacedDigit()
                            Text("Available now").pFont(15, .regular, color: P.text2)
                        }
                        Picker("Balance period", selection: $period) {
                            ForEach(periods.indices, id: \.self) { Text(periods[$0]).tag($0) }
                        }.pickerStyle(.segmented).sensoryFeedback(.selection, trigger: period)
                        RunwayBalanceChart(period: period).frame(height: 210)
                        HStack(spacing: 10) {
                            Image(systemName: "chart.line.uptrend.xyaxis").foregroundStyle(P.positive)
                            Text("Up $88 over the selected period").pFont(14, .medium)
                        }.padding(15).frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.white.opacity(0.75), in: RoundedRectangle(cornerRadius: 16))
                        RunwayGroupedRows(title: "Latest changes", rows: [
                            ("bag", "Whole Foods", "Groceries • Today", "−$46.20"),
                            ("wave.3.right", "Spotify", "Subscription • Yesterday", "−$11.99"),
                            ("fuelpump", "Shell", "Transport • Yesterday", "−$38.40")
                        ])
                        RunwayKeyValueCard(rows: [("Account", "Chase Checking ••2210"), ("Last updated", "Just now")])
                        Button("View account details") { }
                            .pFont(15, .medium, color: P.forest)
                            .frame(maxWidth: .infinity, minHeight: 52)
                            .overlay(Capsule().stroke(P.forest, lineWidth: 1))
                    }
                    .padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 40)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
}

// MARK: - Payment detail and edit sheet

struct PaymentDetailScreen: View {
    @State private var editing = false
    var body: some View {
        RunwayDetailScaffold(backTitle: "Home") {
            HStack(spacing: 14) {
                RunwayGlyph(symbol: "car", size: 48)
                Text("Car insurance").pFont(28, .semiBold)
            }
            Text("$142").pFont(44, .extraLight).monospacedDigit().padding(.top, 12)
            Text("Expected tomorrow, Friday, Nov 13").pFont(15, .regular, color: P.text2)
            RunwayKeyValueCard(rows: [
                ("Frequency", "Monthly"), ("Expected from", "Checking ••2210"), ("Detected from", "Past activity")
            ]).padding(.top, 18)
            HStack { Text("Checking after this payment").pFont(15, .regular, color: P.text2); Spacer(); Text("$3,276").pFont(17, .medium) }
                .padding(16).background(Color(hex: 0xDDEFE1), in: RoundedRectangle(cornerRadius: 16))
            RunwayGroupedRows(title: "Previous payments", rows: [
                ("calendar", "Oct 13, 2026", "Paid", "$142"), ("calendar", "Sep 13, 2026", "Paid", "$142")
            ])
            Button("Edit details") { editing = true }
                .pFont(16, .medium, color: .white).frame(maxWidth: .infinity, minHeight: 52)
                .background(P.forest, in: Capsule()).buttonStyle(RunwayPressStyle())
            Text("This doesn’t move money at your bank.").pFont(13, .regular, color: P.text2).frame(maxWidth: .infinity)
        }
        .sheet(isPresented: $editing) { EditPaymentSheet() }
    }
}

struct EditPaymentSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name = "Car insurance"
    @State private var amount = "142"
    @State private var include = true

    var body: some View {
        NavigationStack {
            PaevosPage {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack { Button("Cancel") { dismiss() }.pFont(15, .regular, color: P.text2); Spacer(); Text("Edit expected payment").pFont(17, .semiBold); Spacer(); Button("Save") { dismiss() }.pFont(15, .medium, color: P.forest) }
                        RunwayFormField(title: "Name", value: $name)
                        RunwayFormField(title: "Amount", value: $amount, keyboard: .decimalPad)
                        RunwayStaticFormRow(title: "Expected date", value: "Nov 13, 2026", symbol: "calendar")
                        RunwayStaticFormRow(title: "Repeats", value: "Monthly", symbol: "chevron.down")
                        RunwayStaticFormRow(title: "Account", value: "Checking ••2210", symbol: "chevron.down")
                        Toggle(isOn: $include) { VStack(alignment: .leading, spacing: 2) { Text("Include in spending suggestions").pFont(16, .medium); Text("Affects your daily guide only").pFont(12, .regular, color: P.text2) } }
                            .padding(16).background(Color.white.opacity(0.82), in: RoundedRectangle(cornerRadius: 18))
                        Text("This updates your estimate. It doesn’t change the payment at your bank.").pFont(13, .regular, color: P.text2)
                        HStack { Text("After payment").pFont(15, .regular, color: P.text2); Spacer(); Text("$3,276").pFont(18, .medium) }
                            .padding(16).background(Color(hex: 0xDDEFE1), in: RoundedRectangle(cornerRadius: 16))
                        Button("Remove payment") { }.pFont(15, .medium, color: P.forest).frame(maxWidth: .infinity, minHeight: 48)
                    }.padding(20)
                }
            }.toolbar(.hidden, for: .navigationBar)
        }.presentationDetents([.large]).presentationDragIndicator(.visible)
    }
}

// MARK: - Daily guide

struct DailyGuideSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var preferences = false
    var body: some View {
        NavigationStack {
            PaevosPage {
                ScrollView { VStack(alignment: .leading, spacing: 16) {
                    HStack { Text("Today’s guide").pFont(23, .semiBold); Spacer(); Button { dismiss() } label: { Image(systemName: "xmark").frame(width: 40, height: 40).background(Color.white, in: Circle()) }.buttonStyle(RunwayPressStyle()) }
                    Text("$83").pFont(52, .extraLight).monospacedDigit()
                    Text("A guide for today—not a spending limit.").pFont(16, .regular, color: P.text2)
                    RunwayKeyValueCard(rows: [("Available checking", "$3,418"), ("Expected payments", "−$642"), ("Buffer", "−$1,116"), ("Until payday", "$1,660")])
                    HStack { VStack(alignment: .leading) { Text("20 days until payday").pFont(15, .medium); Text("Payday: Dec 2, 2026").pFont(13, .regular, color: P.text2) }; Spacer(); Text("$83\nper day").pFont(20, .semiBold).multilineTextAlignment(.trailing) }
                        .padding(18).background(Color(hex: 0xDDEFE1), in: RoundedRectangle(cornerRadius: 18))
                    Text("Pending activity can change this estimate.").pFont(13, .regular, color: P.text2)
                    Button("Adjust your numbers") { preferences = true }.pFont(16, .medium, color: P.forest).frame(maxWidth: .infinity, minHeight: 52).overlay(Capsule().stroke(P.forest, lineWidth: 1)).buttonStyle(RunwayPressStyle())
                }.padding(20) }
            }.toolbar(.hidden, for: .navigationBar)
        }.sheet(isPresented: $preferences) { GuidePreferencesSheet() }.presentationDetents([.large]).presentationDragIndicator(.visible)
    }
}

struct GuidePreferencesSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var includePayments = true
    var body: some View {
        PaevosPage { VStack(alignment: .leading, spacing: 16) {
            HStack { Button { dismiss() } label: { Image(systemName: "chevron.left") }.frame(width: 44, height: 44); Text("Your numbers").pFont(28, .semiBold) }
            RunwayKeyValueCard(rows: [("Buffer", "$1,116"), ("Next payday", "Dec 2, 2026"), ("Expected income", "$2,450")])
            Toggle("Include expected payments", isOn: $includePayments).pFont(16, .medium).padding(16).background(Color.white.opacity(0.82), in: RoundedRectangle(cornerRadius: 18))
            VStack(alignment: .leading) { Text("Preview").pFont(13, .regular, color: P.text2); Text("$83 suggested today").pFont(20, .semiBold) }.padding(18).frame(maxWidth: .infinity, alignment: .leading).background(Color(hex: 0xDDEFE1), in: RoundedRectangle(cornerRadius: 18))
            Button("Save preferences") { dismiss() }.pFont(16, .medium, color: .white).frame(maxWidth: .infinity, minHeight: 52).background(P.forest, in: Capsule())
        }.padding(20) }.presentationDetents([.large]).presentationDragIndicator(.visible)
    }
}

// MARK: - Weekly spending and dining

struct WeekDetailScreen: View {
    @State private var dining = false
    var body: some View {
        RunwayDetailScaffold(backTitle: "Home") {
            Text("Nov 9 — Nov 12").pFont(13, .medium, color: P.text2)
            Text("This week.").pFont(34, .extraLight)
            Text("$284").pFont(50, .extraLight).monospacedDigit()
            Text("Through Thursday").pFont(16, .regular, color: P.text2)
            RunwayWeeklyChart().frame(height: 210).padding(18).background(P.forest, in: RoundedRectangle(cornerRadius: 26))
            Button { dining = true } label: { VStack(alignment: .leading, spacing: 7) { Text("WHAT CHANGED").pFont(11, .medium, color: P.text2); Text("Dining is up $24.").pFont(22, .semiBold); Text("One dinner accounts for most of the change.").pFont(14, .regular, color: P.text2); Text("Explore dining →").pFont(15, .medium, color: P.forest) }.frame(maxWidth: .infinity, alignment: .leading).padding(18).background(Color(hex: 0xDDEFE1), in: RoundedRectangle(cornerRadius: 22)) }.buttonStyle(RunwayPressStyle())
            RunwayGroupedRows(title: "Where it went", rows: [("fork.knife", "Dining", "Three purchases", "$96"), ("cart", "Groceries", "Four purchases", "$78"), ("car", "Transport", "Two rides", "$38")])
            Button("Ask Paevos about this week") { }.pFont(16, .medium, color: P.forest).frame(maxWidth: .infinity, minHeight: 52).overlay(Capsule().stroke(P.forest, lineWidth: 1))
        }.navigationDestination(isPresented: $dining) { DiningDetailScreen() }
    }
}

struct DiningDetailScreen: View {
    var body: some View {
        RunwayDetailScaffold(backTitle: "This week") {
            Text("Dining this week").pFont(30, .semiBold)
            Text("$96").pFont(48, .extraLight).monospacedDigit()
            HStack { Text("Last week, same days $72").pFont(15, .regular, color: P.text2); Spacer(); Text("+$24").pFont(16, .medium, color: P.positive) }
            Text("One dinner accounts for most of your dining spend.").pFont(18, .medium).padding(18).frame(maxWidth: .infinity, alignment: .leading).background(Color(hex: 0xDDEFE1), in: RoundedRectangle(cornerRadius: 20))
            RunwayGroupedRows(title: "Dining transactions", rows: [("fork.knife", "Dinner", "Nov 10", "−$65.00"), ("leaf", "Sweetgreen", "Nov 11", "−$18.50"), ("cup.and.saucer", "Coffee", "Nov 12", "−$12.50")])
            Button("Ask Paevos about dining") { }.pFont(16, .medium, color: P.forest).frame(maxWidth: .infinity, minHeight: 52).background(Color.white.opacity(0.75), in: Capsule())
        }
    }
}

// MARK: - Activity and transaction detail

struct ActivityListScreen: View {
    @State private var search = ""
    @State private var transaction = false

    private let rows = [
        ("bag", "Whole Foods", "Groceries • Today", "−$46.20"),
        ("wave.3.right", "Spotify", "Subscription • Yesterday", "−$11.99"),
        ("fuelpump", "Shell", "Transport • Yesterday", "−$38.40"),
        ("fork.knife", "Dinner", "Dining • Nov 10", "−$65.00"),
        ("briefcase", "Payroll", "Income • Nov 10", "+$2,450.00")
    ]

    var body: some View {
        RunwayDetailScaffold(backTitle: "Home") {
            Text("Recent activity").pFont(30, .semiBold)
            HStack(spacing: 10) { Image(systemName: "magnifyingglass").foregroundStyle(P.text2); TextField("Search transactions", text: $search).pFont(16, .regular) }
                .padding(.horizontal, 16).frame(height: 50).background(Color.white.opacity(0.82), in: Capsule())
            Menu { Button("This month") { }; Button("Last 30 days") { }; Button("All time") { } } label: { HStack { Text("This month").pFont(16, .medium); Spacer(); Image(systemName: "chevron.down") }.padding(.horizontal, 16).frame(height: 48).background(Color.white.opacity(0.82), in: RoundedRectangle(cornerRadius: 16)) }.buttonStyle(RunwayPressStyle())
            VStack(alignment: .leading, spacing: 8) {
                Text("Today").pFont(18, .semiBold)
                ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                    Button { transaction = true } label: { HStack(spacing: 12) { RunwayGlyph(symbol: row.0, size: 38); VStack(alignment: .leading, spacing: 2) { Text(row.1).pFont(16, .semiBold); Text(row.2).pFont(12, .regular, color: P.text2) }; Spacer(); Text(row.3).pFont(16, .medium).monospacedDigit() }.padding(.vertical, 12).padding(.horizontal, 14).background(Color.white.opacity(0.82), in: RoundedRectangle(cornerRadius: 18)) }.buttonStyle(RunwayPressStyle()).runwayReveal(index)
                }
            }
        }.navigationDestination(isPresented: $transaction) { TransactionDetailScreen() }
    }
}

struct TransactionDetailScreen: View {
    @State private var note = ""
    @State private var saved = false
    var body: some View {
        RunwayDetailScaffold(backTitle: "Activity") {
            VStack(spacing: 10) {
                RunwayGlyph(symbol: "bag", size: 72)
                Text("Whole Foods").pFont(30, .semiBold)
                Text("−$46.20").pFont(46, .extraLight).monospacedDigit()
                Text("Posted").pFont(13, .medium, color: P.positive).padding(.horizontal, 12).frame(height: 28).background(Color(hex: 0xD4EDDD), in: Capsule())
            }.frame(maxWidth: .infinity).padding(.vertical, 12)
            RunwayKeyValueCard(rows: [("Category", "Groceries"), ("Account", "Checking ••2210"), ("Date", "Nov 12, 2026"), ("Status", "Posted")])
            VStack(alignment: .leading, spacing: 10) { Text("Note").pFont(17, .semiBold); TextField("Add a note about this transaction…", text: $note, axis: .vertical).pFont(15, .regular).lineLimit(3...5).padding(14).background(Color.white.opacity(0.7), in: RoundedRectangle(cornerRadius: 16)); Button(saved ? "Saved" : "Save note") { saved = true }.pFont(15, .medium, color: P.forest).frame(maxWidth: .infinity, alignment: .trailing) }.padding(16).background(Color.white.opacity(0.82), in: RoundedRectangle(cornerRadius: 22))
            Button("Ask Paevos about this") { }.pFont(16, .medium, color: P.forest).frame(maxWidth: .infinity, minHeight: 52).overlay(Capsule().stroke(P.forest, lineWidth: 1)).buttonStyle(RunwayPressStyle())
        }.sensoryFeedback(.success, trigger: saved)
    }
}

// MARK: - Reusable surfaces

struct RunwayDetailScaffold<Content: View>: View {
    let backTitle: String
    @ViewBuilder let content: Content
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        PaevosPage { ScrollView(showsIndicators: false) { VStack(alignment: .leading, spacing: 16) {
            Button { dismiss() } label: { Label(backTitle, systemImage: "chevron.left").pFont(16, .medium) }.buttonStyle(RunwayPressStyle()).frame(minHeight: 44)
            content
        }.padding(.horizontal, 20).padding(.top, 14).padding(.bottom, 120) } }.toolbar(.hidden, for: .navigationBar)
    }
}

struct RunwayGlyph: View {
    let symbol: String
    var size: CGFloat = 36
    var body: some View { Image(systemName: symbol).font(.system(size: size * 0.44, weight: .regular)).foregroundStyle(P.forest).frame(width: size, height: size).background(Color(hex: 0xD4EDDD), in: RoundedRectangle(cornerRadius: size * 0.3)) }
}

struct RunwayGroupedRows: View {
    let title: String
    let rows: [(String, String, String, String)]
    var body: some View { VStack(alignment: .leading, spacing: 8) { Text(title).pFont(20, .semiBold); VStack(spacing: 0) { ForEach(Array(rows.enumerated()), id: \.offset) { index, row in HStack(spacing: 12) { RunwayGlyph(symbol: row.0, size: 34); VStack(alignment: .leading, spacing: 2) { Text(row.1).pFont(16, .semiBold); Text(row.2).pFont(12, .regular, color: P.text2) }; Spacer(); Text(row.3).pFont(16, .medium).monospacedDigit() }.padding(.vertical, 11).overlay(alignment: .bottom) { if index < rows.count - 1 { Rectangle().fill(P.hairline).frame(height: 0.5).padding(.leading, 46) } } } }.padding(.horizontal, 14).background(Color.white.opacity(0.82), in: RoundedRectangle(cornerRadius: 22)) } }
}

struct RunwayKeyValueCard: View {
    let rows: [(String, String)]
    var body: some View { VStack(spacing: 0) { ForEach(Array(rows.enumerated()), id: \.offset) { index, row in HStack { Text(row.0).pFont(16, .regular, color: P.text2); Spacer(); Text(row.1).pFont(16, .medium).monospacedDigit() }.padding(.vertical, 15).overlay(alignment: .bottom) { if index < rows.count - 1 { Rectangle().fill(P.hairline).frame(height: 0.5) } } } }.padding(.horizontal, 16).background(Color.white.opacity(0.82), in: RoundedRectangle(cornerRadius: 20)) }
}

struct RunwayFormField: View {
    let title: String
    @Binding var value: String
    var keyboard: UIKeyboardType = .default
    var body: some View { HStack { Text(title).pFont(16, .regular); TextField(title, text: $value).pFont(16, .regular).multilineTextAlignment(.trailing).keyboardType(keyboard) }.padding(14).background(Color.white.opacity(0.82), in: RoundedRectangle(cornerRadius: 16)) }
}

struct RunwayStaticFormRow: View {
    let title: String; let value: String; let symbol: String
    var body: some View { HStack { Text(title).pFont(16, .regular); Spacer(); Text(value).pFont(16, .regular, color: P.text2); Image(systemName: symbol).font(.system(size: 13, weight: .medium)).foregroundStyle(P.forest) }.padding(14).background(Color.white.opacity(0.82), in: RoundedRectangle(cornerRadius: 16)) }
}

struct RunwayBalanceChart: View {
    let period: Int
    var body: some View {
        GeometryReader { _ in
            Canvas { context, size in
                let base: [CGFloat] = period == 0 ? [0.66, 0.60, 0.73, 0.67, 0.80, 0.86, 0.94] : period == 1 ? [0.38, 0.50, 0.43, 0.61, 0.57, 0.71, 0.68, 0.88] : [0.33, 0.45, 0.37, 0.56, 0.49, 0.64, 0.60, 0.86]
                var path = Path()
                for (index, value) in base.enumerated() {
                    let point = CGPoint(x: CGFloat(index) / CGFloat(base.count - 1) * size.width, y: (1 - value) * (size.height - 24))
                    if index == 0 { path.move(to: point) } else { path.addLine(to: point) }
                }
                context.stroke(path, with: .color(P.chartGreen), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                if let last = base.last {
                    let point = CGPoint(x: size.width, y: (1 - last) * (size.height - 24))
                    context.fill(Path(ellipseIn: CGRect(x: point.x - 4, y: point.y - 4, width: 8, height: 8)), with: .color(P.mintCoin))
                }
            }
            .frame(height: 190)
            .background(Color.white.opacity(0.45), in: RoundedRectangle(cornerRadius: 20))
        }
        .frame(height: 190)
    }
}

struct RunwayWeeklyChart: View {
    var body: some View { Canvas { context, size in
        let values: [CGFloat] = [0.26, 0.45, 0.56, 0.69]
        var path = Path(); for (index, value) in values.enumerated() { let p = CGPoint(x: CGFloat(index) / 3 * size.width, y: (1 - value) * (size.height - 24)); index == 0 ? path.move(to: p) : path.addLine(to: p) }
        context.stroke(path, with: .color(P.lime), style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
        var benchmark = Path(); benchmark.move(to: CGPoint(x: 0, y: size.height * 0.68)); benchmark.addLine(to: CGPoint(x: size.width, y: size.height * 0.47)); context.stroke(benchmark, with: .color(.white.opacity(0.7)), style: StrokeStyle(lineWidth: 1.3, dash: [4, 5]))
    }}
}

// MARK: - Paevos guide root

/// A dedicated assistant destination gives the central tab a real job: explain
/// the number in front of the customer, then let them adjust the inputs. It is
/// intentionally not a chat-shaped screen or another dashboard.
struct RunwayGuideRoot: View {
    @Binding var selectedTab: PvTab
    @State private var details = false
    @State private var preferences = false

    var body: some View {
        NavigationStack {
            PaevosPage {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(spacing: 8) {
                            CoinMark(size: 23)
                            Text("paevos").pFont(22, .semiBold)
                            Spacer()
                            Text("GUIDE").pFont(12, .medium, tracking: 0.1, color: P.text2)
                        }
                        .runwayReveal(0)

                        Text("A clearer\nnext move.")
                            .pFont(43, .extraLight, tracking: -0.04)
                            .padding(.top, 34)
                            .runwayReveal(1)

                        Text("Today, you can spend around")
                            .pFont(16, .regular, color: P.text2)
                            .padding(.top, 14)

                        Button { details = true } label: {
                            GuideNumberSurface()
                        }
                        .buttonStyle(RunwayPressStyle())
                        .padding(.top, 12)
                        .runwayReveal(2)

                        Text("What Paevos is protecting")
                            .pFont(24, .semiBold)
                            .padding(.top, 32)

                        GuideProtectionRow(
                            symbol: "car",
                            title: "Car insurance tomorrow",
                            detail: "$142 is already accounted for"
                        )
                        GuideProtectionRow(
                            symbol: "shield.lefthalf.filled",
                            title: "Your cash buffer",
                            detail: "$1,116 stays untouched"
                        )

                        Button { preferences = true } label: {
                            Label("Adjust your numbers", systemImage: "slider.horizontal.3")
                                .pFont(16, .medium, color: P.forest)
                                .frame(maxWidth: .infinity, minHeight: 54)
                                .overlay(Capsule().stroke(P.forest, lineWidth: 1))
                        }
                        .buttonStyle(RunwayPressStyle())
                        .padding(.top, 24)

                        Text("It’s guidance, not a limit. Your plan updates as your money does.")
                            .pFont(13, .regular, color: P.text2)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 14)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 120)
                }
            }
            .sheet(isPresented: $details) { DailyGuideSheet() }
            .sheet(isPresented: $preferences) { GuidePreferencesSheet() }
        }
    }
}

private struct GuideNumberSurface: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("TODAY’S GUIDE").pFont(12, .medium, tracking: 0.11, color: .white.opacity(0.72))
                Spacer()
                Image(systemName: "arrow.up.right").font(.system(size: 15, weight: .medium)).foregroundStyle(.white.opacity(0.8))
            }
            Text("$83").pFont(62, .extraLight, tracking: -0.04, color: .white).padding(.top, 18)
            Text("room for today").pFont(19, .regular, color: .white.opacity(0.68))
            Divider().overlay(P.darkHairline).padding(.vertical, 18)
            HStack {
                Text("20 days until payday").pFont(14, .regular, color: .white.opacity(0.68))
                Spacer()
                Text("See how it works").pFont(14, .medium, color: P.lime)
            }
        }
        .padding(22)
        .background(P.forestGradient, in: RoundedRectangle(cornerRadius: 30))
        .overlay(RoundedRectangle(cornerRadius: 30).stroke(P.gold.opacity(0.45), lineWidth: 1))
        .shadow(color: P.forest.opacity(0.2), radius: 18, y: 8)
    }
}

private struct GuideProtectionRow: View {
    let symbol: String
    let title: String
    let detail: String

    var body: some View {
        HStack(spacing: 14) {
            RunwayGlyph(symbol: symbol, size: 44)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).pFont(17, .semiBold)
                Text(detail).pFont(13, .regular, color: P.text2)
            }
            Spacer()
        }
        .padding(.vertical, 14)
        .overlay(alignment: .bottom) { Rectangle().fill(P.hairline).frame(height: 0.5) }
    }
}

// MARK: - Settings

struct RunwaySettingsSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            PaevosPage {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        HStack {
                            Text("Settings").pFont(29, .semiBold)
                            Spacer()
                            Button { dismiss() } label: {
                                Image(systemName: "xmark")
                                    .font(.system(size: 15, weight: .medium))
                                    .frame(width: 40, height: 40)
                                    .background(Color.white, in: Circle())
                            }
                            .buttonStyle(RunwayPressStyle())
                            .accessibilityLabel("Close settings")
                        }

                        SettingsProfileHeader()
                        RunwayGroupedRows(title: "Money", rows: [
                            ("building.columns", "Connected accounts", "2 banks connected", ""),
                            ("slider.horizontal.3", "Daily guide", "Buffer and expected payments", ""),
                            ("bell", "Notifications", "Bills, paydays, and plan changes", "")
                        ])
                        RunwayGroupedRows(title: "Paevos", rows: [
                            ("lock", "Privacy and security", "Your data and permissions", ""),
                            ("questionmark.circle", "Help and support", "Answers when you need them", ""),
                            ("info.circle", "About Paevos", "Version 1.0", "")
                        ])
                        Button("Sign out") { }
                            .pFont(16, .medium, color: P.forest)
                            .frame(maxWidth: .infinity, minHeight: 52)
                            .overlay(Capsule().stroke(P.forest.opacity(0.35), lineWidth: 1))
                            .buttonStyle(RunwayPressStyle())
                    }
                    .padding(20)
                    .padding(.bottom, 30)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
}

private struct SettingsProfileHeader: View {
    var body: some View {
        HStack(spacing: 14) {
            Text("H").pFont(20, .medium, color: .white)
                .frame(width: 52, height: 52)
                .background(P.forest, in: Circle())
            VStack(alignment: .leading, spacing: 3) {
                Text("Hamza").pFont(18, .semiBold)
                Text("Your Paevos account").pFont(13, .regular, color: P.text2)
            }
            Spacer()
        }
        .padding(16)
        .background(Color.white.opacity(0.82), in: RoundedRectangle(cornerRadius: 22))
    }
}
