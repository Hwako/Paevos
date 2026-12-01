import SwiftUI

struct HomeView: View {
    @Binding var selectedTab: PvTab
    @State private var guide = false
    @State private var balanceHistory = false
    @State private var route: MintHomeRoute?
    var body: some View {
        NavigationStack {
        ZStack {
            MintPage()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Header()
                    Button { balanceHistory = true } label: { Hero() }
                        .buttonStyle(RunwayPressStyle()).padding(.top, 12)
                    SectionRows(title: "Coming up", action: "All bills", rows: [
                        ("shield", "Car insurance", "Tomorrow • Checking after $3,276", "−$142"),
                        ("note", "Spotify", "Sun, Nov 15", "−$12"),
                        ("phone", "Phone", "Tue, Nov 17", "−$58")
                    ], onTap: { route = .payment }).padding(.top, 26)
                    Button { guide = true } label: {
                        HStack { Spacer(); Text("Around $83 a day until payday.").font(Pv.font(13.5)); Text("See how").font(Pv.font(14.5,.medium)).foregroundStyle(Pv.Mint.forest) }
                    }.foregroundStyle(Pv.Mint.secondary).padding(.horizontal,24).padding(.top,4)
                    November().padding(.top,26)
                    SectionRows(title: "Recent", action: "See all", rows: [
                        ("fork.knife", "Starbucks", "Dining • Pending", "−$12.00"),
                        ("cart", "Ralphs", "Groceries • Thu", "−$38.20"),
                        ("fork.knife", "Chipotle", "Dining • Wed", "−$18.40")
                    ], onTap: { route = .activity }).padding(.top,26)
                    Button { route = .week } label: { ThisWeek() }
                        .buttonStyle(RunwayPressStyle()).padding(.top,26)
                    AskPill().padding(.top,26)
                    Text("Synced just now").font(Pv.font(12.5)).foregroundStyle(Pv.Mint.secondary).padding(.top,16)
                }.padding(.top,64).padding(.bottom,140)
            }
        }.sheet(isPresented:$guide) { DailyGuideSheet() }
        .sheet(isPresented: $balanceHistory) { BalanceHistorySheet() }
        .navigationDestination(for: MintHomeRoute.self) { route in
            switch route {
            case .balance: BalanceHistorySheet()
            case .payment: PaymentDetailScreen()
            case .week: WeekDetailScreen()
            case .dining: DiningDetailScreen()
            case .activity: ActivityListScreen()
            case .transaction: TransactionDetailScreen()
            }
        }
        }
    }
}

private enum MintHomeRoute: Hashable, Identifiable {
    case balance, payment, week, dining, activity, transaction
    var id: Self { self }
}

private struct MintPlaceholder: View {
    let title: String
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        ZStack {
            MintPage()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Button { dismiss() } label: { Image(systemName: "chevron.left").frame(width: 40, height: 40).background(.white, in: Circle()) }
                    Text(title).font(Pv.font(38, .ultraLight)).tracking(-1.33)
                    content
                }
                .foregroundStyle(Pv.Mint.ink)
                .padding(.horizontal, 24).padding(.top, 64).padding(.bottom, 140)
            }
        }
        .navigationBarBackButtonHidden()
    }

    @ViewBuilder private var content: some View {
        switch title {
        case "Checking":
            Text("••2210 at Chase").font(Pv.font(13)).foregroundStyle(Pv.Mint.secondary)
            Text("$3,418").font(Pv.font(50,.ultraLight)).monospacedDigit()
            Text("available now").font(Pv.font(15)).foregroundStyle(Pv.Mint.secondary)
            Text("Up $88 this week").font(Pv.font(14)).foregroundStyle(Pv.Mint.forest)
            CushionChart().frame(height:180)
            DetailRows(title:"Accounts", rows:[("Checking ••2210","$3,418"),("Savings ••8841","$2,490"),("Card ••4821","owe $742"),("Card ••0937","owe $315"),("All accounts","$5,908")])
        case "Car insurance":
            Text("Expected payment").font(Pv.font(13)).foregroundStyle(Pv.Mint.secondary)
            Text("$142").font(Pv.font(50,.ultraLight)).monospacedDigit()
            Text("Fri, Nov 13 • From Checking ••2210").font(Pv.font(14)).foregroundStyle(Pv.Mint.secondary)
            DetailRows(title:"", rows:[("Checking now","$3,418"),("After payment","$3,276"),("Repeats","Monthly, on the 13th"),("Last paid","Oct 13, $142"),("Seen in your history","6 payments"),("Category","Insurance")])
            Text("Paevos spotted this from your past payments. It only plans around it.").font(Pv.font(14)).foregroundStyle(Pv.Mint.secondary).padding(.leading,14).overlay(alignment:.leading){Rectangle().fill(Pv.Mint.gold).frame(width:2)}
            Button("Edit expected payment"){}.frame(maxWidth:.infinity,minHeight:52).background(Pv.Mint.forest,in:Capsule()).foregroundStyle(.white)
        case "This week":
            Text("Mon, Nov 9 to Thu, Nov 12").font(Pv.font(13)).foregroundStyle(Pv.Mint.secondary)
            Text("$172").font(Pv.font(50,.ultraLight)).monospacedDigit()
            Text("$102 less than the same days last week, $274").font(Pv.font(14)).foregroundStyle(Pv.Mint.secondary)
            DetailRows(title:"By category", rows:[("Dining","$30   −$66"),("Groceries","$114   −$4"),("Shopping","$22   −$24"),("Transport","$6   −$8")])
            DetailRows(title:"Purchases", rows:[("Starbucks • Dining • Thu","−$12.00"),("Ralphs • Groceries • Thu","−$38.20"),("Chipotle • Dining • Wed","−$18.40"),("Whole Foods • Groceries • Tue","−$76.10")])
        case "Dining":
            Text("Mon, Nov 9 to Thu, Nov 12").font(Pv.font(13)).foregroundStyle(Pv.Mint.secondary)
            HStack(alignment:.lastTextBaseline){Text("$30").font(Pv.font(50,.ultraLight));Text("2 purchases").font(Pv.font(15)).foregroundStyle(Pv.Mint.secondary)}
            Text("$66 less than the same days last week, $96").font(Pv.font(14)).foregroundStyle(Pv.Mint.secondary)
            DetailRows(title:"Purchases", rows:[("Starbucks • Thu","−$12.00"),("Chipotle • Wed","−$18.40")])
            AskPill()
        case "Activity":
            Text("All accounts").font(Pv.font(13)).foregroundStyle(Pv.Mint.secondary)
            Label("Search merchants",systemImage:"magnifyingglass").font(Pv.font(15)).foregroundStyle(Pv.Mint.secondary).frame(maxWidth:.infinity,minHeight:46,alignment:.leading).padding(.horizontal,16).background(.white.opacity(0.6),in:Capsule())
            DetailRows(title:"Thu, Nov 12", rows:[("Starbucks • Dining • Pending","−$12.00"),("Ralphs • Groceries • Posted","−$38.20"),("Chipotle • Dining • Wed","−$18.40"),("Whole Foods • Groceries • Tue","−$76.10"),("Metro • Transport • Tue","−$6.00"),("Target • Shopping • Mon","−$21.60")])
        default:
            Text("Wed, Nov 11 • Posted").font(Pv.font(13)).foregroundStyle(Pv.Mint.secondary)
            Text("−$18.40").font(Pv.font(50,.ultraLight)).monospacedDigit()
            DetailRows(title:"Details", rows:[("Account","Card ••4821"),("Category","Dining  Change"),("Date","Wed, Nov 11"),("Status","Posted")])
            Text("How Paevos sorted it").font(Pv.font(19,.medium))
            Text("Your bank labels this as Food and Drink, restaurant. Paevos files it under Dining.").font(Pv.font(14.5)).foregroundStyle(Pv.Mint.secondary)
        }
    }
}

private struct DetailRows: View {
    let title: String
    let rows: [(String, String)]
    var body: some View {
        VStack(alignment:.leading,spacing:0) {
            if !title.isEmpty { Text(title).font(Pv.font(19,.medium)).padding(.bottom,2) }
            ForEach(Array(rows.enumerated()),id:\.offset) { _, row in
                HStack { Text(row.0).font(Pv.font(15)); Spacer(); Text(row.1).font(Pv.font(16)).monospacedDigit() }
                    .padding(.vertical,13).overlay(alignment:.bottom){Rectangle().fill(Pv.Mint.ink.opacity(0.14)).frame(height:0.5)}
            }
        }
    }
}

private struct Header: View {
    var body: some View { VStack(alignment:.leading,spacing:0) {
        HStack { HStack(spacing:8) { MintCoin(size:22); Text("paevos").font(Pv.font(21,.medium)).tracking(-0.63) }; Spacer(); Image(systemName:"line.3.horizontal").frame(width:40,height:40).background(.white,in:Circle()) }
        .padding(.horizontal,22)
        Text("Thursday, Nov 12").font(Pv.font(14)).foregroundStyle(Pv.Mint.secondary).padding(.top,14).padding(.horizontal,24)
    }}
}

private struct Hero: View {
    let points:[CGFloat] = [0.65,0.48,0.32,0.51,0.42,0.74,0.87,0.96]
    var body: some View { VStack(alignment:.leading,spacing:0) {
        HStack { Text("Checking ••2210"); Spacer(); Text("Up $88 this week").foregroundStyle(Pv.Mint.lime) }.font(Pv.font(14))
        Text("$3,418").font(Pv.font(54,.ultraLight)).tracking(-2.7).monospacedDigit().padding(.top,2)
        HeroLineChart().padding(.top,16)
        Divider().overlay(.white.opacity(0.16)).padding(.top,12)
        HStack { Text("All accounts ").foregroundStyle(.white.opacity(0.6)) + Text("$5,908").fontWeight(.medium); Spacer(); Text("You owe ").foregroundStyle(.white.opacity(0.6)) + Text("$1,057").fontWeight(.medium).foregroundStyle(Pv.Mint.gold) }.font(Pv.font(13.5)).padding(.top,13)
    }.foregroundStyle(.white).padding(22).background(LinearGradient(colors:[Pv.Mint.forestRaised,Pv.Mint.forest,Pv.Mint.forestDeep],startPoint:.topLeading,endPoint:.bottomTrailing),in:RoundedRectangle(cornerRadius:32)).overlay(RoundedRectangle(cornerRadius:32).stroke(Pv.Mint.gold.opacity(0.4),lineWidth:1)).padding(.horizontal,18)}
}

private struct SectionRows: View {
    let title:String; let action:String; let rows:[(String,String,String,String)]
    var onTap: (() -> Void)? = nil
    var body: some View { VStack(spacing:0) {
        HStack { Text(title).font(Pv.font(19,.medium)).tracking(-0.38); Spacer(); Text(action).font(Pv.font(13.5,.medium)).foregroundStyle(Pv.Mint.forest) }.padding(.horizontal,24)
        ForEach(Array(rows.enumerated()),id:\.offset){ _, row in Button { onTap?() } label: { HStack(spacing:13) {
            Image(systemName:row.0).font(.system(size:17,weight:.regular)).frame(width:36,height:36).overlay(Circle().stroke(Pv.Mint.ink.opacity(0.14)))
            VStack(alignment:.leading,spacing:2){Text(row.1).font(Pv.font(16,.medium));Text(row.2).font(Pv.font(12.5)).foregroundStyle(Pv.Mint.secondary)}
            Spacer();Text(row.3).font(Pv.font(16)).monospacedDigit()
        }.padding(.horizontal,24).padding(.vertical,11) }.buttonStyle(RunwayPressStyle()) }
    }.foregroundStyle(Pv.Mint.ink)}
}

private struct November: View {
    var body: some View { VStack(alignment:.leading,spacing:0) {
        HStack { Text("November").font(Pv.font(19,.medium)); Spacer(); Text("$36 under plan").font(Pv.font(13.5)).foregroundStyle(Pv.Mint.secondary) }
        HStack(alignment:.lastTextBaseline,spacing:8){Text("$604").font(Pv.font(34,.ultraLight)).tracking(-1.36);Text("of $1,600").font(Pv.font(14)).foregroundStyle(Pv.Mint.secondary)}.padding(.top,8)
        CushionChart().padding(.top,16)
        Text("Your cushion against an even pace of $53 a day. Big days on Nov 8 and Nov 12 ate into it. At your current pace it grows to about $90.").font(Pv.font(13)).foregroundStyle(Pv.Mint.secondary).padding(.top,10)
    }.padding(.horizontal,24)}
}

private struct ThisWeek: View {
    var body: some View { VStack(alignment:.leading,spacing:0) {
        HStack {Text("This week").font(Pv.font(19,.medium));Spacer();Text("Mon to Thu").font(Pv.font(13.5)).foregroundStyle(Pv.Mint.secondary)}
        HStack(alignment:.lastTextBaseline,spacing:10){Text("$172").font(Pv.font(34,.ultraLight));Text("$102 less than $274").font(Pv.font(14)).foregroundStyle(Pv.Mint.secondary)}.padding(.top,8)
        Text("Dining drove it. Two meals out, $30, against five, $96. At this pace Dining ends November near $260, under your $300.").font(Pv.font(14.5)).padding(.leading,14).overlay(alignment:.leading){Rectangle().fill(Pv.Mint.gold).frame(width:2)}.padding(.top,12)
    }.padding(.horizontal,24)}
}

private struct DailyGuide: View {
    var body: some View { VStack(alignment:.leading,spacing:14){Text("Today’s guide").font(Pv.font(15)).foregroundStyle(Pv.Mint.secondary);Text("$83").font(Pv.font(54,.ultraLight)).monospacedDigit();Text("a day until payday on Dec 2. A guide, not a limit.").font(Pv.font(14)).foregroundStyle(Pv.Mint.secondary);Spacer()}.padding(24).presentationDetents([.large])}
}
