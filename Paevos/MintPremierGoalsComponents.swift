import SwiftUI

enum MintGoalsType {
    static let body: CGFloat = 14
    static let caption: CGFloat = 13.5
    static let link: CGFloat = 14.5
    static let field: CGFloat = 16
    static let question: CGFloat = 22
}

extension Int {
    var goalMoney: String { formatted(.currency(code: "USD").precision(.fractionLength(0))) }
}

struct MintGoalsLogoHeader: View {
    var action: () -> Void
    var body: some View {
        HStack(spacing: 8) {
            CoinMark(size: 25)
            Text("paevos").pFont(21, .medium, tracking: -0.04)
            Spacer()
            RoundButton(systemName: "line.2.horizontal.decrease", action: action)
                .accessibilityLabel("Settings")
        }.padding(.horizontal, 22).padding(.top, 5)
    }
}

struct MintGoalsSummary: View {
    let saved: Int
    let monthly: Int
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            BigNumber(value: saved.goalMoney, unit: "saved toward goals")
            Text("\(monthly.goalMoney) a month from your plan goes to goals and buffer.")
                .pFont(MintGoalsType.body, color: P.text2).lineSpacing(3)
        }.padding(.horizontal, 24).padding(.top, 14)
    }
}

struct MintGoalsDebtSection: View {
    let goals: [MintGoal]
    var body: some View {
        if !goals.isEmpty {
            DebtCard(total: goals.reduce(0) { $0 + $1.remaining }.goalMoney,
                     delta: goals.reduce(0) { $0 + $1.saved }.goalMoney + " paid down",
                     rows: goals.map { DebtRow(name: $0.name, owed: $0.remaining, paid: $0.saved, start: $0.target) })
        } else {
            MintGoalBodyCopy(text: "No debt goals yet.")
        }
    }
}

struct MintGoalBackHeader: View {
    var action: () -> Void
    var body: some View {
        HStack {
            RoundButton(systemName: "arrow.left", action: action).accessibilityLabel("Back")
            Spacer()
        }.padding(.horizontal, 22).padding(.top, 5)
    }
}

struct MintGoalBodyCopy: View {
    let text: String
    var small = false
    var body: some View {
        Text(text).pFont(small ? MintGoalsType.caption : MintGoalsType.body, color: P.text2)
            .lineSpacing(3).padding(.horizontal, 24).padding(.top, 4)
    }
}

struct MintGoalQuestion: View {
    var body: some View {
        Text("What would you like to do?").pFont(MintGoalsType.question, .light, tracking: -0.025)
            .padding(.horizontal, 24).padding(.top, 22)
    }
}

struct MintGoalTextField: View {
    let label: String
    let placeholder: String
    @Binding var value: String
    var first = false
    var body: some View {
        VStack(spacing: 0) {
            if !first { Rectangle().fill(P.hairline).frame(height: 0.5) }
            HStack {
                Text(label).pFont(MintGoalsType.field, color: P.text2)
                TextField(placeholder, text: $value)
                    .multilineTextAlignment(.trailing).pFont(MintGoalsType.field)
                    .accessibilityLabel(label)
            }.padding(.vertical, 15)
        }
    }
}

struct MintGoalAmountField: View {
    let label: String
    @Binding var amount: Int
    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: 0) {
            Rectangle().fill(P.hairline).frame(height: 0.5)
            HStack {
                Text(label).pFont(MintGoalsType.field, color: P.text2)
                Spacer(minLength: 12)
                TextField("$0", text: $text)
                    .keyboardType(.numberPad).multilineTextAlignment(.trailing)
                    .pFont(MintGoalsType.field).focused($focused)
                    .accessibilityLabel(label).accessibilityHint("Type a dollar amount")
                    .accessibilityIdentifier("goal-amount-" + label)
                    .frame(minWidth: 70, maxWidth: 130)
            }.padding(.vertical, 15)
        }
        .onAppear { text = amount >= 0 ? amount.goalMoney : "" }
        .onChange(of: focused) { _, editing in
            text = editing ? (amount >= 0 ? String(amount) : "") : (amount >= 0 ? amount.goalMoney : "")
        }
        .onChange(of: text) { _, value in
            let digits = value.replacingOccurrences(of: "$", with: "").replacingOccurrences(of: ",", with: "")
            amount = Int(digits) ?? -1
        }
    }
}

struct MintGoalAccountField: View {
    @Binding var account: String
    let kind: MintGoal.Kind
    var body: some View {
        VStack(spacing: 0) {
            Rectangle().fill(P.hairline).frame(height: 0.5)
            HStack {
                Text("Account").pFont(MintGoalsType.field, color: P.text2)
                Spacer()
                // Only accounts present in this sample are offered.
                Picker("Account", selection: $account) {
                    if kind == .saving {
                        Text("Savings ••8841").tag("Savings ••8841")
                    } else {
                        Text("Card ••4821").tag("Card ••4821")
                        Text("Card ••0937").tag("Card ••0937")
                    }
                }.tint(P.text).pFont(MintGoalsType.field)
            }.padding(.vertical, 10)
        }
    }
}

struct MintGoalProjectionChart: View {
    let goal: MintGoal
    var body: some View {
        if goal.id == "emergency" && goal.saved == 2490 && goal.target == 5000 && goal.monthly == 120 {
            GoalChart()
        } else {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(goal.saved.goalMoney)
                    Spacer()
                    Text("Goal " + goal.target.goalMoney)
                }.pFont(MintGoalsType.caption, color: P.text2)
                Canvas { context, size in
                    let start = CGPoint(x: 5, y: size.height - 5)
                    let end = CGPoint(x: size.width - 5, y: 5)
                    var path = Path()
                    path.move(to: start)
                    path.addLine(to: end)
                    context.stroke(path, with: .color(P.forest),
                                   style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [1, 5]))
                    context.fill(Path(ellipseIn: CGRect(x: start.x - 4, y: start.y - 4, width: 8, height: 8)),
                                 with: .color(P.forest))
                }.frame(height: 110)
                HStack {
                    Text("Today")
                    Spacer()
                    Text(goal.completion)
                }.pFont(MintGoalsType.caption, color: P.text2)
            }.accessibilityElement(children: .ignore)
                .accessibilityLabel("Projected from \(goal.saved.goalMoney) to \(goal.target.goalMoney), \(goal.completion)")
        }
    }
}
