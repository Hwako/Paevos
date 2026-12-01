import SwiftUI

/// Shared Mint Premier destination surfaces for the Home routes.
struct MintDetailShell<Content: View>: View {
    let title: String
    let subtitle: String
    @ViewBuilder let content: () -> Content
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        ZStack { MintPage(); ScrollView { VStack(alignment: .leading, spacing: 18) {
            Button { dismiss() } label: { Image(systemName: "chevron.left").frame(width: 40, height: 40).background(.white, in: Circle()) }.foregroundStyle(Pv.Mint.ink)
            Text(title).font(Pv.font(38,.ultraLight)).tracking(-1.33)
            Text(subtitle).font(Pv.font(13)).foregroundStyle(Pv.Mint.secondary)
            content()
        }.padding(.horizontal,24).padding(.top,64).padding(.bottom,140) } }
        .navigationBarBackButtonHidden()
    }
}

struct BalanceHistoryView: View {
    var body: some View { MintDetailShell(title:"Checking",subtitle:"••2210 at Chase") {
        Text("$3,418").font(Pv.font(50,.ultraLight)).monospacedDigit()
        Text("available now").font(Pv.font(15)).foregroundStyle(Pv.Mint.secondary)
        Text("Up $88 this week").font(Pv.font(14)).foregroundStyle(Pv.Mint.forest)
        HStack { ForEach(["7D","30D","90D","1Y"],id:\.self){Text($0).frame(maxWidth:.infinity)} }.font(Pv.font(14,.medium))
        CushionChart().frame(height:180)
        MintKeyValues(title:"Accounts",items:[("Checking ••2210","$3,418"),("Savings ••8841","$2,490"),("Card ••4821","owe $742"),("Card ••0937","owe $315"),("All accounts","$5,908")])
    }}
}

struct PaymentDetailsView: View {
    var body: some View { MintDetailShell(title:"Car insurance",subtitle:"Expected payment") {
        Text("$142").font(Pv.font(50,.ultraLight)).monospacedDigit()
        Text("Fri, Nov 13 • From Checking ••2210").font(Pv.font(14)).foregroundStyle(Pv.Mint.secondary)
        MintKeyValues(title:"",items:[("Checking now","$3,418"),("After payment","$3,276"),("Repeats","Monthly, on the 13th"),("Last paid","Oct 13, $142"),("Seen in your history","6 payments"),("Category","Insurance")])
        Text("Paevos spotted this from your past payments. It does not pay bills or move money. It only plans around it.").font(Pv.font(14)).foregroundStyle(Pv.Mint.secondary).padding(.leading,14).overlay(alignment:.leading){Rectangle().fill(Pv.Mint.gold).frame(width:2)}
        NavigationLink("Edit expected payment") { EditPaymentView() }.font(Pv.font(16,.medium)).foregroundStyle(.white).frame(maxWidth:.infinity,minHeight:52).background(Pv.Mint.forest,in:Capsule())
    }}
}

struct EditPaymentView: View {
    @State private var planned = true
    var body: some View { MintDetailShell(title:"Edit payment",subtitle:"Car insurance") {
        MintKeyValues(title:"",items:[("Name","Car insurance"),("Amount","$142"),("Next date","Fri, Nov 13"),("Repeats","Monthly"),("From","Checking ••2210")])
        Toggle("Plan around this",isOn:$planned).tint(Pv.Mint.forest)
        Text("After payment, checking would be $3,276.").font(Pv.font(13.5)).foregroundStyle(Pv.Mint.secondary)
        Button("Save"){}.frame(maxWidth:.infinity,minHeight:52).background(Pv.Mint.forest,in:Capsule()).foregroundStyle(.white)
        Button("Cancel"){}.frame(maxWidth:.infinity,minHeight:52).overlay(Capsule().stroke(Pv.Mint.ink.opacity(0.14)))
    }}
}

struct MintKeyValues: View {
    let title:String; let items:[(String,String)]
    var body: some View { VStack(alignment:.leading,spacing:0) {
        if !title.isEmpty { Text(title).font(Pv.font(19,.medium)).padding(.bottom,2) }
        ForEach(Array(items.enumerated()),id:\.offset){_,item in HStack { Text(item.0).font(Pv.font(15)); Spacer(); Text(item.1).font(Pv.font(16)).monospacedDigit() }.padding(.vertical,13).overlay(alignment:.bottom){Rectangle().fill(Pv.Mint.ink.opacity(0.14)).frame(height:0.5)} }
    }}
}

struct YourNumbersView: View {
    @State private var expectedPayments = true
    var body: some View { MintDetailShell(title:"Your numbers",subtitle:"These shape the guide") {
        MintKeyValues(title:"",items:[("Buffer","$1,116"),("Next payday","Dec 2, 2026"),("Expected income","$2,450")])
        Toggle("Plan around expected payments",isOn:$expectedPayments).tint(Pv.Mint.forest)
        Text("$83 a day").font(Pv.font(30,.ultraLight))
        Text("These settings change the guide only. They do not move money.").font(Pv.font(13.5)).foregroundStyle(Pv.Mint.secondary)
        Button("Save"){}.frame(maxWidth:.infinity,minHeight:52).background(Pv.Mint.forest,in:Capsule()).foregroundStyle(.white)
    }}
}

struct ThisWeekView: View {
    var body: some View { MintDetailShell(title:"This week",subtitle:"Mon, Nov 9 to Thu, Nov 12") {
        Text("$172").font(Pv.font(50,.ultraLight)).monospacedDigit()
        Text("$102 less than the same days last week, $274").font(Pv.font(14)).foregroundStyle(Pv.Mint.secondary)
        MintKeyValues(title:"By category",items:[("Dining","$30   −$66"),("Groceries","$114   −$4"),("Shopping","$22   −$24"),("Transport","$6   −$8")])
        MintKeyValues(title:"Purchases",items:[("Starbucks • Dining • Thu","−$12.00"),("Ralphs • Groceries • Thu","−$38.20"),("Chipotle • Dining • Wed","−$18.40"),("Whole Foods • Groceries • Tue","−$76.10"),("Metro • Transport • Tue","−$6.00"),("Target • Shopping • Mon","−$21.60")])
    }}
}

struct DiningView: View {
    var body: some View { MintDetailShell(title:"Dining",subtitle:"Mon, Nov 9 to Thu, Nov 12") {
        HStack(alignment:.lastTextBaseline){Text("$30").font(Pv.font(50,.ultraLight)).monospacedDigit();Text("2 purchases").font(Pv.font(15)).foregroundStyle(Pv.Mint.secondary)}
        Text("$66 less than the same days last week, $96").font(Pv.font(14)).foregroundStyle(Pv.Mint.secondary)
        Text("Last week was five meals out. This week, two. At this pace Dining ends November near $260, under your $300.").font(Pv.font(14.5)).padding(.leading,14).overlay(alignment:.leading){Rectangle().fill(Pv.Mint.gold).frame(width:2)}
        MintKeyValues(title:"November",items:[("$126 of $300","42%")])
        MintKeyValues(title:"Purchases",items:[("Starbucks • Thu","−$12.00"),("Chipotle • Wed","−$18.40")])
    }}
}

struct ActivityListView: View {
    var body: some View { MintDetailShell(title:"Activity",subtitle:"All accounts") {
        Label("Search merchants",systemImage:"magnifyingglass").font(Pv.font(15)).foregroundStyle(Pv.Mint.secondary).frame(maxWidth:.infinity,minHeight:46,alignment:.leading).padding(.horizontal,16).background(.white.opacity(0.6),in:Capsule())
        HStack { ForEach(["All","Dining","Groceries","Transport"],id:\.self){Text($0).font(Pv.font(14)).padding(.horizontal,15).frame(height:34).background($0=="All" ? Pv.Mint.forest : .clear,in:Capsule()).foregroundStyle($0=="All" ? .white:Pv.Mint.ink) } }
        MintKeyValues(title:"Thu, Nov 12",items:[("Starbucks • Dining • Pending","−$12.00"),("Ralphs • Groceries • Posted","−$38.20"),("Chipotle • Dining • Wed","−$18.40"),("Whole Foods • Groceries • Tue","−$76.10"),("Metro • Transport • Tue","−$6.00"),("Target • Shopping • Mon","−$21.60")])
    }}
}

struct TransactionDetailView: View {
    var body: some View { MintDetailShell(title:"Chipotle",subtitle:"Wed, Nov 11 • Posted") {
        Text("−$18.40").font(Pv.font(50,.ultraLight)).monospacedDigit()
        MintKeyValues(title:"Details",items:[("Account","Card ••4821"),("Category","Dining   Change"),("Date","Wed, Nov 11"),("Status","Posted")])
        Text("How Paevos sorted it").font(Pv.font(19,.medium))
        Text("Your bank labels this as Food and Drink, restaurant. Paevos files it under Dining. If you change it, Paevos remembers for Chipotle.").font(Pv.font(14.5)).foregroundStyle(Pv.Mint.secondary)
        Text("Note").font(Pv.font(19,.medium))
        Text("Add a note").font(Pv.font(15)).foregroundStyle(Pv.Mint.secondary).frame(maxWidth:.infinity,minHeight:48,alignment:.leading).padding(.horizontal,16).overlay(RoundedRectangle(cornerRadius:16).stroke(Pv.Mint.ink.opacity(0.14)))
        Text("Always sort Chipotle as Dining").font(Pv.font(15,.medium)).foregroundStyle(Pv.Mint.forest)
        Text("See all Chipotle purchases").font(Pv.font(15,.medium)).foregroundStyle(Pv.Mint.forest)
    }}
}
