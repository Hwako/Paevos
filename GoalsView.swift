import SwiftUI

struct GoalsView: View {
    @Binding var selectedTab: PvTab
    @State private var selectedGoal: GoalData?
    @State private var showsSettings = false
    @State private var removedGoalIDs: Set<String> = []

    private let savingGoals = [
        GoalData(id: "emergency", name: "Emergency fund", amount: "$1,850 of $5,000", monthly: "↑ $300 a month", finish: "Oct 2027", progress: 0.37, color: Pv.Mint.groceries, note: "Next stop $2,500"),
        GoalData(id: "japan", name: "Japan trip", amount: "$640 of $2,400", monthly: "↑ $150 a month", finish: "Nov 2027", progress: 0.27, color: Pv.Mint.transport, note: "Next stop $1,200"),
        GoalData(id: "laptop", name: "New laptop", amount: "$420 of $1,500", monthly: "↑ $100 a month", finish: "Oct 2027", progress: 0.28, color: Pv.Mint.shopping, note: "Next stop $750")
    ]
    private let debtGoals = [
        GoalData(id: "card", name: "Card ···4821", amount: "$742 left", monthly: "↑ $150 a month", finish: "Apr 2027", progress: 0.05, color: Pv.Mint.dining, note: "24.99% interest. At $150 a month this is gone by Apr 2027. Add $50 and it is Mar 2027.", isPriority: true, isDebt: true),
        GoalData(id: "active-cash", name: "Active Cash ···9013", amount: "$315 left", monthly: "$60 a month", finish: "May 2027", progress: 0.05, color: Pv.Mint.fun, note: "21.24% interest. At $60 a month this is gone by May 2027. Add $50 and it is Apr 2027.", isDebt: true)
    ]

    var body: some View {
        ZStack {
            MintPage()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    GoalsHeader(showsSettings: $showsSettings)
                    GoalsHero().padding(.top, 12)
                    GoalsGroup(title: "SAVING", summary: "$2,910 saved", goals: savingGoals.filter { !removedGoalIDs.contains($0.id) }, selectedGoal: $selectedGoal).padding(.top, 24)
                    GoalsGroup(title: "PAYING OFF, HIGHEST RATE FIRST", summary: "$1,257 left", goals: debtGoals.filter { !removedGoalIDs.contains($0.id) }, selectedGoal: $selectedGoal).padding(.top, 22)
                }
                .foregroundStyle(Pv.Mint.ink).padding(.horizontal, 22).padding(.bottom, 128)
            }
        }
        .sheet(item: $selectedGoal) { goal in
            GoalDetailView(goal: goal, onRemove: { removeGoal(goal) })
        }
        .sheet(isPresented: $showsSettings) { SettingsView() }
    }

    private func removeGoal(_ goal: GoalData) {
        withAnimation(.snappy) { _ = removedGoalIDs.insert(goal.id) }
    }
}

private struct GoalsHeader: View {
    @Binding var showsSettings: Bool
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                MintSectionLabel(text: "SAVING AND PAYING OFF")
                Spacer()
                Button { showsSettings = true } label: {
                    Image(systemName: "line.3.horizontal").font(Pv.font(18, .medium)).foregroundStyle(Pv.Mint.ink)
                        .frame(width: 40, height: 40).background(.white, in: Circle())
                        .shadow(color: Pv.Mint.ink.opacity(0.1), radius: 12, y: 7)
                }
                .buttonStyle(.plain).accessibilityLabel("Settings")
            }
            .padding(.top, 58)
            Text("Goals").font(Pv.font(38, .thin)).tracking(-1.35).padding(.top, 18)
            Text("Everything your money is working toward.").font(Pv.font(13)).foregroundStyle(Pv.Mint.secondary).padding(.top, 6)
        }
    }
}

private struct GoalsHero: View {
    var body: some View {
        MintForestCard {
            VStack(alignment: .leading, spacing: 0) {
                Text("GOING TOWARD YOUR GOALS").font(Pv.font(11, .medium)).tracking(2).foregroundStyle(.white.opacity(0.62))
                HStack(alignment: .lastTextBaseline, spacing: 9) {
                    Text("$960").font(Pv.font(52, .thin)).tracking(-2.6).monospacedDigit()
                    Text("a month").font(Pv.font(16)).foregroundStyle(.white.opacity(0.62))
                }.padding(.top, 7)
                GoalsAllocationBar().padding(.top, 17)
                HStack(spacing: 0) {
                    GoalsHeroStat(label: "NEXT WIN", value: "Card, Apr 2027")
                    Rectangle().fill(.white.opacity(0.2)).frame(width: 1, height: 45)
                    GoalsHeroStat(label: "DEBT FREE", value: "Sep 2030", valueColor: Color(hex: 0xEAD6A2)).padding(.leading, 18)
                }
                .padding(.top, 18).overlay(alignment: .top) { Rectangle().fill(.white.opacity(0.2)).frame(height: 1) }
            }
            .foregroundStyle(.white).padding(.horizontal, 20).padding(.vertical, 22)
        }
        .frame(height: 211)
    }
}

private struct GoalsAllocationBar: View {
    private let portions: [(Color, CGFloat)] = [(Pv.Mint.groceries, 300), (Pv.Mint.transport, 150), (Pv.Mint.dining, 150), (Pv.Mint.fun, 80), (Pv.Mint.shopping, 90), (Color(hex: 0x7183B4), 190)]
    var body: some View {
        GeometryReader { proxy in
            HStack(spacing: 3) {
                ForEach(portions.indices, id: \.self) { index in
                    Capsule().fill(portions[index].0).frame(width: (proxy.size.width - 15) * portions[index].1 / 960)
                }
            }
        }.frame(height: 8)
    }
}

private struct GoalsHeroStat: View {
    let label: String
    let value: String
    var valueColor: Color = .white
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(Pv.font(11, .medium)).tracking(1.8).foregroundStyle(.white.opacity(0.55))
            Text(value).font(Pv.font(18, .light)).foregroundStyle(valueColor).lineLimit(1).minimumScaleFactor(0.75)
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct GoalsGroup: View {
    let title: String
    let summary: String
    let goals: [GoalData]
    @Binding var selectedGoal: GoalData?
    private var isDebt: Bool { goals.first?.isDebt == true }
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack { MintSectionLabel(text: title); Spacer(); Text(summary).font(Pv.font(12)).foregroundStyle(Pv.Mint.secondary) }.padding(.horizontal, 4)
            VStack(spacing: 0) {
                ForEach(goals) { goal in
                    GoalRow(goal: goal, usesDarkCard: isDebt, action: { selectedGoal = goal })
                    if goal.id != goals.last?.id { Divider().overlay(isDebt ? .white.opacity(0.16) : Pv.Mint.ink.opacity(0.12)).padding(.leading, 84) }
                }
            }
            .background(isDebt ? AnyShapeStyle(LinearGradient(colors: [Pv.Mint.forestRaised, Pv.Mint.forestDeep], startPoint: .topLeading, endPoint: .bottomTrailing)) : AnyShapeStyle(.white.opacity(0.94)), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay { RoundedRectangle(cornerRadius: 28, style: .continuous).stroke(isDebt ? Pv.Mint.gold.opacity(0.55) : .white, lineWidth: 1) }
            .shadow(color: Pv.Mint.ink.opacity(0.18), radius: 18, y: 12)
        }
    }
}

private struct GoalRow: View {
    let goal: GoalData
    let usesDarkCard: Bool
    let action: () -> Void
    var body: some View {
        VStack(spacing: 10) {
            VStack(spacing: 10) {
                HStack(alignment: .top, spacing: 12) {
                    if goal.isDebt {
                        DebtPayoffRing(progress: goal.progress, color: goal.color, usesDarkCard: usesDarkCard)
                    } else {
                        GoalJar(progress: goal.progress, color: goal.color)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(goal.name).font(Pv.font(15, .semibold)).lineLimit(1)
                        Text("\(goal.finish) · \(goal.monthly.replacingOccurrences(of: "↑ ", with: ""))")
                            .font(Pv.font(10)).foregroundStyle(usesDarkCard ? .white.opacity(0.65) : Pv.Mint.secondary).lineLimit(1)
                        if goal.isPriority {
                            Text("FIRST   24.99% APR").font(Pv.font(9, .bold)).foregroundStyle(Pv.Mint.gold)
                        }
                    }
                    Spacer(minLength: 4)
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(goal.amount.components(separatedBy: " of").first ?? goal.amount).font(Pv.font(19, .thin)).monospacedDigit()
                        Text(goal.amount.components(separatedBy: " of").last.map { "of\($0)" } ?? "left")
                            .font(Pv.font(10)).foregroundStyle(usesDarkCard ? .white.opacity(0.65) : Pv.Mint.secondary)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 18).padding(.vertical, 17)
        .frame(minHeight: 99)
        .contentShape(Rectangle())
        .onTapGesture(perform: action)
        .foregroundStyle(usesDarkCard ? .white : Pv.Mint.ink).accessibilityElement(children: .contain)
    }
}

private struct GoalJar: View {
    let progress: CGFloat
    let color: Color
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .fill(Pv.Mint.pageLight)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(color.opacity(0.82)).frame(height: 38 * progress)
                }
                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                .overlay { RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(color.opacity(0.40), lineWidth: 1) }
            Text("\(Int(progress * 100))%").font(Pv.font(10, .semibold)).monospacedDigit()
        }.frame(width: 46, height: 40)
    }
}

private struct DebtPayoffRing: View {
    let progress: CGFloat
    let color: Color
    let usesDarkCard: Bool

    var body: some View {
        ZStack {
            Circle().stroke(usesDarkCard ? .white.opacity(0.18) : Pv.Mint.ink.opacity(0.11), lineWidth: 5)
            Circle()
                .trim(from: 0, to: max(0.08, progress))
                .stroke(color, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: 0) {
                Text("\(Int(progress * 100))")
                    .font(Pv.font(13, .semibold))
                    .monospacedDigit()
                Text("PAID")
                    .font(Pv.font(7, .bold))
                    .tracking(0.6)
                    .foregroundStyle(usesDarkCard ? .white.opacity(0.65) : Pv.Mint.secondary)
            }
        }
        .frame(width: 46, height: 46)
        .accessibilityLabel("\(Int(progress * 100)) percent paid off")
    }
}

private struct GoalMilestoneBar: View {
    let progress: CGFloat
    let color: Color
    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(Pv.Mint.ink.opacity(0.10))
                Capsule().fill(color).frame(width: proxy.size.width * progress)
                HStack {
                    Spacer().frame(width: proxy.size.width * 0.25)
                    Rectangle().fill(Pv.Mint.ink.opacity(0.26)).frame(width: 1, height: 7)
                    Spacer().frame(width: proxy.size.width * 0.25)
                    Rectangle().fill(Pv.Mint.ink.opacity(0.26)).frame(width: 1, height: 7)
                    Spacer()
                }
            }
        }
        .frame(height: 5)
    }
}

private struct GoalDetailView: View {
    let goal: GoalData
    let onRemove: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var contribution = 0
    private var monthlyAmount: String { ["$300", "$325", "$350", "$400"][contribution] }
    private var finishDate: String { [goal.finish, "Aug 2027", "Jul 2027", "May 2027"][contribution] }
    var body: some View {
        ZStack {
            MintPage()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        BackButton(action: { dismiss() })
                        Spacer()
                        Button {
                            onRemove()
                            dismiss()
                        } label: {
                            Label("Remove", systemImage: "trash")
                                .font(Pv.font(12, .medium))
                                .foregroundStyle(Pv.Mint.dining)
                                .padding(.horizontal, 13)
                                .frame(height: 40)
                                .background(.white.opacity(0.85), in: Capsule())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Remove \(goal.name)")
                    }.padding(.top, 58)
                    Text(goal.name).font(Pv.font(38, .thin)).tracking(-1.4).padding(.top, 28)
                    Text(goal.amount.replacingOccurrences(of: " left", with: "")).font(Pv.font(14)).foregroundStyle(Pv.Mint.secondary).padding(.top, 6)
                    GoalDetailProgress(progress: goal.progress, color: goal.color, finishDate: finishDate).padding(.top, 22)
                    GoalContributionCard(contribution: $contribution, monthlyAmount: monthlyAmount, finishDate: finishDate).padding(.top, 24)
                    GoalDeposits().padding(.top, 24)
                }.padding(.horizontal, 22).padding(.bottom, 110)
            }.foregroundStyle(Pv.Mint.ink)
        }
    }
}

private struct BackButton: View {
    let action: () -> Void
    var body: some View {
        Button(action: action) { Image(systemName: "chevron.left").font(Pv.font(19, .medium)).foregroundStyle(Pv.Mint.ink).frame(width: 40, height: 40).background(.white, in: Circle()).shadow(color: Pv.Mint.ink.opacity(0.1), radius: 12, y: 7) }
            .buttonStyle(.plain).accessibilityLabel("Back")
    }
}

private struct GoalDetailProgress: View {
    let progress: CGFloat
    let color: Color
    let finishDate: String
    var body: some View {
        ZStack {
            Circle().trim(from: 0.54, to: 0.96).stroke(Pv.Mint.ink.opacity(0.14), style: StrokeStyle(lineWidth: 5, lineCap: .round, dash: [2, 10]))
            Circle().trim(from: 0.54, to: 0.54 + 0.42 * progress).stroke(color, style: StrokeStyle(lineWidth: 5, lineCap: .round, dash: [2, 10]))
            VStack(spacing: 5) {
                Text("\(Int(progress * 100))%").font(Pv.font(58, .thin)).tracking(-2.5)
                HStack(spacing: 4) { Text("on track for").foregroundStyle(Pv.Mint.secondary); Text(finishDate).fontWeight(.semibold) }.font(Pv.font(14))
            }
        }.frame(maxWidth: .infinity).frame(height: 350)
    }
}

private struct GoalContributionCard: View {
    @Binding var contribution: Int
    let monthlyAmount: String
    let finishDate: String
    private let choices = ["Keep", "+$25", "+$50", "+$100"]
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            MintSectionLabel(text: "WHAT IF YOU ADD A LITTLE")
            HStack(spacing: 8) {
                ForEach(Array(choices.enumerated()), id: \.element) { index, choice in
                    Button { withAnimation(.snappy) { contribution = index } } label: {
                        Text(choice).font(Pv.font(15, .medium)).foregroundStyle(contribution == index ? .white : Pv.Mint.ink).frame(maxWidth: .infinity).frame(height: 54)
                            .background(contribution == index ? Pv.Mint.forest : Pv.Mint.ink.opacity(0.07), in: Capsule())
                    }.buttonStyle(.plain)
                }
            }
            HStack(alignment: .lastTextBaseline) { Text("\(monthlyAmount) a month").font(Pv.font(15)).foregroundStyle(Pv.Mint.secondary); Spacer(); Text(finishDate).font(Pv.font(28, .thin)).tracking(-1) }
        }
        .padding(20).background(.white.opacity(0.94), in: RoundedRectangle(cornerRadius: 28, style: .continuous)).shadow(color: Pv.Mint.ink.opacity(0.16), radius: 18, y: 12)
    }
}

private struct GoalDeposits: View {
    private let deposits = ["Nov 1 · from Checking ···2210", "Oct 1 · from Checking ···2210", "Sep 1 · from Checking ···2210"]
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            MintSectionLabel(text: "RECENT DEPOSITS").padding(.bottom, 9)
            ForEach(deposits, id: \.self) { deposit in
                HStack { Text(deposit).font(Pv.font(14, .medium)); Spacer(); Text("+$300").font(Pv.font(15, .medium)).foregroundStyle(Color(hex: 0x159465)) }
                    .padding(.vertical, 17).overlay(alignment: .top) { Divider().overlay(Pv.Mint.ink.opacity(0.12)) }
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 18).background(.white.opacity(0.94), in: RoundedRectangle(cornerRadius: 28, style: .continuous)).shadow(color: Pv.Mint.ink.opacity(0.16), radius: 18, y: 12)
    }
}

private struct GoalData: Identifiable {
    let id: String
    let name: String
    let amount: String
    let monthly: String
    let finish: String
    let progress: CGFloat
    let color: Color
    let note: String
    var isPriority = false
    var isDebt = false
}

#Preview { GoalsView(selectedTab: .constant(.goals)) }
