import SwiftUI

struct ActivityView: View {
    @Binding var selectedTab: PvTab
    @State private var section: ActivitySection = .spending
    @State private var showsSettings = false

    var body: some View {
        ZStack {
            MintPage()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    ActivityHeader(title: section.title, subtitle: section.subtitle, showsSettings: $showsSettings)
                    ActivitySectionPicker(section: $section).padding(.top, 14)
                    switch section {
                    case .spending: SpendingActivityContent()
                    case .transactions: TransactionsActivityContent()
                    case .bills: BillsActivityContent()
                    }
                }
                .padding(.horizontal, 21)
                .padding(.top, 20)
                .padding(.bottom, 112)
            }
        }
        .sheet(isPresented: $showsSettings) { SettingsView() }
    }
}

private enum ActivitySection: String, CaseIterable, Identifiable {
    case spending = "Spending"
    case transactions = "Transactions"
    case bills = "Bills"
    var id: String { rawValue }
    var title: String { rawValue }
    var subtitle: String {
        switch self {
        case .spending: "Where your money went, automatically."
        case .transactions: "21 this month. Paevos sorts every one for you."
        case .bills: "Found in your bank history. Nothing to type in."
        }
    }
}

private struct ActivityHeader: View {
    let title: String
    let subtitle: String
    @Binding var showsSettings: Bool
    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 5) {
                MintSectionLabel(text: "NOVEMBER 2026")
                Text(title).font(.system(size: 32, weight: .thin)).tracking(-1.2)
                Text(subtitle).font(.system(size: 11, weight: .medium)).foregroundStyle(Pv.Mint.secondary)
            }
            Spacer()
            Button { showsSettings = true } label: {
                Image(systemName: "line.3.horizontal").font(.system(size: 15, weight: .medium)).frame(width: 39, height: 39).background(.white, in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Settings")
        }
    }
}

private struct ActivitySectionPicker: View {
    @Binding var section: ActivitySection
    var body: some View {
        HStack(spacing: 0) {
            ForEach(ActivitySection.allCases) { item in
                Button(item.rawValue) { withAnimation(.snappy) { section = item } }
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(section == item ? Pv.Mint.ink : Pv.Mint.secondary)
                    .frame(maxWidth: .infinity).frame(height: 32)
                    .background(section == item ? .white : .clear, in: Capsule())
                    .shadow(color: Pv.Mint.ink.opacity(section == item ? 0.08 : 0), radius: 5, y: 2)
            }
        }
        .padding(3)
        .background(Pv.Mint.ink.opacity(0.08), in: Capsule())
    }
}

private struct SpendingActivityContent: View {
    var body: some View {
        VStack(spacing: 12) {
            MintForestCard {
                VStack(alignment: .leading, spacing: 0) {
                    HStack { Text("SPENT IN NOVEMBER").font(.system(size: 9, weight: .semibold)).tracking(1.1).foregroundStyle(.white.opacity(0.62)); Spacer(); VStack(alignment: .trailing) { Text("of $1,600 plan").font(.system(size: 9)).foregroundStyle(.white.opacity(0.55)); Text("Day 7 of 30").font(.system(size: 9)).foregroundStyle(.white.opacity(0.55)) } }
                    Text("$604").font(.system(size: 34, weight: .thin)).tracking(-1.4).monospacedDigit().padding(.top, 4)
                    ActivitySparkline().frame(height: 55).padding(.top, 5)
                    HStack { Text("Nov 1"); Spacer(); Text("Nov 30") }.font(.system(size: 8)).foregroundStyle(.white.opacity(0.55))
                    HStack(spacing: 7) { Text("$36 under plan so far"); Text("On pace for about $1,510") }.font(.system(size: 9, weight: .semibold)).foregroundStyle(Pv.Mint.ink).padding(.horizontal, 9).frame(height: 22).background(Pv.Mint.lime, in: Capsule()).padding(.top, 9)
                }.foregroundStyle(.white).padding(16)
            }
            ActivitySectionTitle(title: "WHERE IT WENT", action: "Tap to isolate")
            SpendingCategoriesCard()
            ActivitySectionTitle(title: "DAY BY DAY", action: "Calendar makes more sense")
            ActivityCalendar()
            ActivityInsightCards()
            ActivityTopPlaces()
        }.padding(.top, 12)
    }
}

private struct ActivitySparkline: View {
    var body: some View { Canvas { context, size in
        let values: [CGFloat] = [0.12, 0.2, 0.24, 0.36, 0.38, 0.51, 0.56, 0.72]
        var path = Path(); path.move(to: CGPoint(x: 0, y: size.height * (1 - values[0])))
        for index in values.indices.dropFirst() { path.addLine(to: CGPoint(x: size.width * CGFloat(index) / CGFloat(values.count - 1), y: size.height * (1 - values[index]))) }
        context.stroke(path, with: .color(Pv.Mint.lime), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
    } }
}

private struct ActivitySectionTitle: View { let title: String; let action: String; var body: some View { HStack { Text(title).font(.system(size: 9, weight: .semibold)).tracking(1.1).foregroundStyle(Pv.Mint.gold); Spacer(); Text(action).font(.system(size: 9)).foregroundStyle(Pv.Mint.secondary) }.padding(.top, 3) } }

private struct SpendingCategoriesCard: View {
    private let categories = [("Groceries", "$356", "8 purchases", Pv.Mint.groceries, 0.62), ("Dining", "$110", "6 purchases", Pv.Mint.dining, 0.25), ("Transport", "$60", "5 purchases", Pv.Mint.transport, 0.17), ("Fun", "$40", "4 purchases", Pv.Mint.fun, 0.11), ("Shopping", "$38", "4 purchases", Pv.Mint.shopping, 0.10)]
    var body: some View { VStack(spacing: 0) { HStack(spacing: 0) { ForEach(categories, id: \.0) { item in Rectangle().fill(item.3).frame(maxWidth: .infinity).frame(height: 6) } }.clipShape(Capsule())
        ForEach(categories, id: \.0) { name, amount, count, color, width in HStack(spacing: 9) { Circle().fill(color).frame(width: 7); VStack(alignment: .leading, spacing: 2) { Text(name).font(.system(size: 12, weight: .semibold)); Text(count).font(.system(size: 9)).foregroundStyle(Pv.Mint.secondary) }; Spacer(); Text(amount).font(.system(size: 13, weight: .medium)).monospacedDigit() }.padding(.vertical, 8).overlay(alignment: .bottom) { Divider().opacity(name == "Shopping" ? 0 : 0.6) } } }.padding(13).background(.white.opacity(0.93), in: RoundedRectangle(cornerRadius: 20)).shadow(color: Pv.Mint.ink.opacity(0.08), radius: 8, y: 4) }
}

private struct ActivityCalendar: View { private let numbers = Array(1...30); var body: some View { VStack(spacing: 6) { HStack { ForEach(["S","M","T","W","T","F","S"], id: \.self) { Text($0).font(.system(size: 8, weight: .semibold)).foregroundStyle(Pv.Mint.secondary).frame(maxWidth: .infinity) } }; LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 5), count: 7), spacing: 5) { ForEach(numbers, id: \.self) { day in Text("\(day)").font(.system(size: 9, weight: .medium)).foregroundStyle(day == 5 ? .white : Pv.Mint.secondary).frame(width: 25, height: 25).background(day == 5 ? Pv.Mint.forest : (day < 8 ? Pv.Mint.ink.opacity(0.10) : .clear), in: Circle()) } } }.padding(13).background(.white.opacity(0.82), in: RoundedRectangle(cornerRadius: 20)) } }
private struct ActivityInsightCards: View { var body: some View { HStack(spacing: 10) { ActivityInsight(title: "Busiest day", value: "Nov 7, $120.21", detail: "That is 20% of the month so far."); ActivityInsight(title: "Groceries", value: "$356 of $400", detail: "Your biggest category this month.") } } }
private struct ActivityInsight: View { let title: String; let value: String; let detail: String; var body: some View { VStack(alignment: .leading, spacing: 5) { Text(title).font(.system(size: 9, weight: .semibold)).foregroundStyle(Pv.Mint.gold); Text(value).font(.system(size: 13, weight: .semibold)); Text(detail).font(.system(size: 9)).foregroundStyle(Pv.Mint.secondary) }.frame(maxWidth: .infinity, minHeight: 73, alignment: .leading).padding(11).background(.white.opacity(0.9), in: RoundedRectangle(cornerRadius: 18)) } }
private struct ActivityTopPlaces: View { var body: some View { VStack(alignment: .leading, spacing: 9) { Text("TOP PLACES").font(.system(size: 9, weight: .semibold)).tracking(1.1).foregroundStyle(Pv.Mint.gold); ForEach([("W", "Whole Foods", "$211.60", Pv.Mint.groceries), ("R", "Ralphs", "$80.10", Pv.Mint.dining), ("T", "Target", "$38.00", Pv.Mint.dining)], id: \.1) { letter, name, amount, tint in HStack { Text(letter).font(.system(size: 10, weight: .bold)).foregroundStyle(.white).frame(width: 25, height: 25).background(tint, in: RoundedRectangle(cornerRadius: 8)); Text(name).font(.system(size: 12, weight: .semibold)); Spacer(); Text(amount).font(.system(size: 12, weight: .medium)).monospacedDigit() } } }.padding(14).background(.white.opacity(0.9), in: RoundedRectangle(cornerRadius: 20)) } }

private struct TransactionsActivityContent: View { var body: some View { VStack(spacing: 12) { HStack(spacing: 8) { ActivityMiniStat(value: "21", label: "purchases this month"); ActivityMiniStat(value: "$604", label: "spent so far"); ActivityMiniStat(value: "19 of 21", label: "sorted automatically") }.padding(.top, 12); TransactionsReviewCard(); ActivityTransactionList() }.padding(.top, 12) } }
private struct ActivityMiniStat: View { let value: String; let label: String; var body: some View { VStack(alignment: .leading, spacing: 2) { Text(value).font(.system(size: 20, weight: .thin)).monospacedDigit(); Text(label).font(.system(size: 8)).foregroundStyle(Pv.Mint.secondary) }.frame(maxWidth: .infinity, alignment: .leading).padding(10).background(.white.opacity(0.83), in: RoundedRectangle(cornerRadius: 16)) } }
private struct TransactionsReviewCard: View { var body: some View { VStack(alignment: .leading, spacing: 8) { Text("NEEDS A LOOK").font(.system(size: 9, weight: .semibold)).tracking(1).foregroundStyle(Pv.Mint.gold); Text("Paevos was not sure about these new ones. Pick one and it will remember.").font(.system(size: 10)).foregroundStyle(Pv.Mint.secondary); ForEach([("AMZN Mktp US*2K4", "$23.99"), ("SQ *CORNER STORE", "$9.50")], id: \.0) { name, amount in HStack { Text("?").font(.system(size: 11, weight: .bold)).foregroundStyle(.white).frame(width: 25, height: 25).background(Pv.Mint.secondary, in: Circle()); VStack(alignment: .leading) { Text(name).font(.system(size: 11, weight: .semibold)); Text("Shopping").font(.system(size: 9, weight: .semibold)).foregroundStyle(Pv.Mint.groceries) }; Spacer(); Text(amount).font(.system(size: 11, weight: .medium)) }.padding(8).background(.white.opacity(0.75), in: RoundedRectangle(cornerRadius: 12)) } }.padding(13).background(.white.opacity(0.9), in: RoundedRectangle(cornerRadius: 20)).overlay(RoundedRectangle(cornerRadius: 20).stroke(Pv.Mint.gold.opacity(0.6))) } }
private struct ActivityTransactionList: View { private let rows = [("TODAY", "$0", "Nothing else yet. You are all caught up."), ("THU, NOV 12", "$38", "Ralphs · −$38.20"), ("TUE, NOV 10", "$82", "Whole Foods · −$76.10"), ("SAT, NOV 9", "$120", "Dumpling House · −$34.20"), ("FRI, NOV 8", "$37", "Chipotle · −$18.40")]; var body: some View { VStack(alignment: .leading, spacing: 0) { ForEach(rows, id: \.0) { day, total, detail in VStack(alignment: .leading, spacing: 6) { HStack { Text(day).font(.system(size: 9, weight: .semibold)).tracking(1); Spacer(); Text(total).font(.system(size: 9, weight: .semibold)).foregroundStyle(Pv.Mint.secondary) }; Text(detail).font(.system(size: 12, weight: .medium)).foregroundStyle(day == "TODAY" ? Pv.Mint.secondary : Pv.Mint.ink).padding(11).frame(maxWidth: .infinity, alignment: .leading).background(.white.opacity(day == "TODAY" ? 0.55 : 0.92), in: RoundedRectangle(cornerRadius: 16)) }.padding(.bottom, 11) } } } }

private struct BillsActivityContent: View { var body: some View { VStack(spacing: 12) { MintForestCard { VStack(alignment: .leading, spacing: 4) { Text("NEXT UP").font(.system(size: 9, weight: .semibold)).tracking(1.1).foregroundStyle(.white.opacity(0.6)); HStack { VStack(alignment: .leading) { Text("Spotify").font(.system(size: 25, weight: .thin)); Text("Saturday, Nov 15 · Card ···4821").font(.system(size: 10)).foregroundStyle(.white.opacity(0.6)) }; Spacer(); Text("$11.99").font(.system(size: 20, weight: .thin)).monospacedDigit() }; HStack { Text("Nov 15"); Spacer(); Circle().fill(Pv.Mint.lime).frame(width: 9); Spacer(); Text("Nov 22"); Spacer(); Circle().fill(.white).frame(width: 9); Spacer(); Text("Dec 1") }.font(.system(size: 8)).foregroundStyle(.white.opacity(0.65)).padding(.top, 13) }.foregroundStyle(.white).padding(16) }; HStack(spacing: 10) { ActivityMiniStat(value: "$72", label: "bills still to come"); ActivityMiniStat(value: "$1,350", label: "checking has enough") }; BillsSuggestion(); BillsTimeline(); HStack(spacing: 10) { ActivityMiniStat(value: "$1,422", label: "a month, 4 bills"); ActivityMiniStat(value: "$870", label: "a year, without rent") } }.padding(.top, 12) } }
private struct BillsSuggestion: View { var body: some View { VStack(alignment: .leading, spacing: 7) { Text("LOOKS LIKE A BILL").font(.system(size: 9, weight: .semibold)).tracking(1).foregroundStyle(Pv.Mint.gold); HStack { Text("P").foregroundStyle(.white).frame(width: 26, height: 26).background(Pv.Mint.dining, in: RoundedRectangle(cornerRadius: 8)); VStack(alignment: .leading) { Text("Planet Fitness").font(.system(size: 12, weight: .semibold)); Text("$24.99 on the 3rd, three months in a row").font(.system(size: 9)).foregroundStyle(Pv.Mint.secondary) } }; HStack(spacing: 8) { Text("Yes, track it").foregroundStyle(.white).frame(maxWidth: .infinity).frame(height: 30).background(Pv.Mint.forest, in: Capsule()); Text("Not a bill").frame(maxWidth: .infinity).frame(height: 30).background(Pv.Mint.ink.opacity(0.08), in: Capsule()) }.font(.system(size: 10, weight: .semibold)) }.padding(13).background(.white.opacity(0.92), in: RoundedRectangle(cornerRadius: 18)).overlay(RoundedRectangle(cornerRadius: 18).stroke(Pv.Mint.gold.opacity(0.7))) } }
private struct BillsTimeline: View { var body: some View { VStack(spacing: 9) { ForEach([("15", "Spotify", "$11.99", Pv.Mint.groceries), ("18", "Phone", "$45.00", Color(hex: 0x7354B4)), ("22", "Netflix", "$15.49", Pv.Mint.dining), ("1", "Rent", "$1,350.00", Pv.Mint.forest)], id: \.1) { date, name, amount, tint in HStack { Text(date).font(.system(size: 12, weight: .medium)).frame(width: 24); Rectangle().fill(Pv.Mint.gold.opacity(0.7)).frame(width: 1, height: 36); Text(name.prefix(1)).font(.system(size: 11, weight: .bold)).foregroundStyle(.white).frame(width: 26, height: 26).background(tint, in: RoundedRectangle(cornerRadius: 8)); Text(name).font(.system(size: 12, weight: .semibold)); Spacer(); Text(amount).font(.system(size: 11, weight: .medium)).monospacedDigit() } } } } }

struct SettingsView: View {
    var body: some View { FinalSettingsView() }
}
private struct SettingsProfileCard: View { var body: some View { VStack(alignment: .leading, spacing: 10) { HStack { Text("H").font(.system(size: 16, weight: .semibold)).foregroundStyle(Pv.Mint.ink).frame(width: 38, height: 38).background(Pv.Mint.gold, in: Circle()); VStack(alignment: .leading) { Text("Hamza").font(.system(size: 14, weight: .medium)); Text("hamza@email.com").font(.system(size: 9)).foregroundStyle(.white.opacity(0.58)) }; Spacer(); Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold)) }; HStack { Text("Paevos Pro · renews Dec 12").font(.system(size: 9, weight: .semibold)).foregroundStyle(Pv.Mint.lime); Spacer(); Text("Manage").font(.system(size: 9)).foregroundStyle(.white.opacity(0.65)) }.padding(.horizontal, 10).frame(height: 28).background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 10)) }.foregroundStyle(.white).padding(14).background(LinearGradient(colors: [Pv.Mint.forestRaised, Pv.Mint.forestDeep], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 21)) } }
private struct SettingsGroup: View { let label: String; let rows: [(String, String, String, Color)]; var body: some View { VStack(alignment: .leading, spacing: 7) { Text(label).font(.system(size: 9, weight: .semibold)).tracking(1.1).foregroundStyle(Pv.Mint.secondary); VStack(spacing: 0) { ForEach(rows, id: \.1) { icon, title, detail, tint in HStack(spacing: 10) { Image(systemName: icon).font(.system(size: 11, weight: .semibold)).foregroundStyle(.white).frame(width: 24, height: 24).background(tint, in: RoundedRectangle(cornerRadius: 7)); VStack(alignment: .leading, spacing: 1) { Text(title).font(.system(size: 11, weight: .semibold)); if !detail.isEmpty { Text(detail).font(.system(size: 8)).foregroundStyle(Pv.Mint.secondary) } }; Spacer(); Image(systemName: "chevron.right").font(.system(size: 10, weight: .semibold)).foregroundStyle(Pv.Mint.secondary.opacity(0.65)) }.padding(.horizontal, 11).frame(height: 48).overlay(alignment: .bottom) { Divider().opacity(title == rows.last?.1 ? 0 : 0.55) } } }.background(.white.opacity(0.92), in: RoundedRectangle(cornerRadius: 19)).shadow(color: Pv.Mint.ink.opacity(0.08), radius: 8, y: 4) } } }
private struct SettingsSwitches: View { @Binding var hideBalances: Bool; @Binding var faceID: Bool; @Binding var haptics: Bool; var body: some View { VStack(alignment: .leading, spacing: 7) { Text("QUICK SWITCHES").font(.system(size: 9, weight: .semibold)).tracking(1.1).foregroundStyle(Pv.Mint.secondary); VStack(spacing: 0) { SettingsToggle(title: "Hide balances", detail: "Shows both until you tap", isOn: $hideBalances); SettingsToggle(title: "Face ID to open", detail: "", isOn: $faceID); SettingsToggle(title: "Haptics", detail: "", isOn: $haptics) }.padding(.horizontal, 11).background(.white.opacity(0.92), in: RoundedRectangle(cornerRadius: 19)).shadow(color: Pv.Mint.ink.opacity(0.08), radius: 8, y: 4) } } }
private struct SettingsToggle: View { let title: String; let detail: String; @Binding var isOn: Bool; var body: some View { HStack { VStack(alignment: .leading, spacing: 1) { Text(title).font(.system(size: 11, weight: .semibold)); if !detail.isEmpty { Text(detail).font(.system(size: 8)).foregroundStyle(Pv.Mint.secondary) } }; Spacer(); Toggle(title, isOn: $isOn).labelsHidden().tint(Pv.Mint.groceries) }.frame(height: 45).overlay(alignment: .bottom) { Divider().opacity(title == "Haptics" ? 0 : 0.55) } } }

#Preview { ActivityView(selectedTab: .constant(.activity)) }
