import SwiftUI

// MARK: - Shared pieces for detail screens

struct DetailScreen<Content: View>: View {
    let title: String
    let sub: String
    var tabBar = true
    let content: Content
    @State private var tab = 0
    init(title: String, sub: String, tabBar: Bool = true, @ViewBuilder content: () -> Content) {
        self.title = title; self.sub = sub; self.tabBar = tabBar; self.content = content()
    }
    var body: some View {
        PaevosPage {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    HStack { RoundButton(systemName: "chevron.left"); Spacer(); Color.clear.frame(width: 40, height: 40) }
                        .padding(.horizontal, 22).padding(.top, 5)
                    Text(title).pFont(38, .extraLight, tracking: -0.035)
                        .padding(.horizontal, 24).padding(.top, 14)
                    Text(sub).pFont(13, .regular, color: P.text2)
                        .padding(.horizontal, 24).padding(.top, 6)
                    content
                    Color.clear.frame(height: 140)
                }
            }
        }
        .overlay(alignment: .bottom) { if tabBar { PaevosTabBar(selection: $tab).padding(.bottom, 26) } }
    }
}

struct BigNumber: View {
    let value: String
    var unit = ""
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 5) {
            Text(value).pFont(50, .extraLight, tracking: -0.045)
            if !unit.isEmpty { Text(unit).pFont(15, .regular, tracking: 0, color: P.text2) }
        }
    }
}

struct KV: View {
    let label: String
    let value: String
    var first = false
    var emphasis = false
    var sub = ""
    var body: some View {
        VStack(spacing: 0) {
            if !first { Rectangle().fill(P.hairline).frame(height: 0.5) }
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(label).pFont(15, .regular, color: emphasis ? P.text : P.text2)
                    if !sub.isEmpty { Text(sub).pFont(12.5, .regular, color: P.text2) }
                }
                Spacer()
                Text(value).pFont(16, emphasis ? .medium : .regular)
            }
            .padding(.vertical, 13)
        }
    }
}

struct FieldRow: View {
    let label: String
    let value: String
    var first = false
    var body: some View {
        VStack(spacing: 0) {
            if !first { Rectangle().fill(P.hairline).frame(height: 0.5) }
            HStack {
                Text(label).pFont(15, .regular, color: P.text2)
                Spacer()
                Text(value).pFont(16, .regular)
                Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(P.text2)
            }
            .padding(.vertical, 15)
        }
    }
}

struct PaevosSwitch: View {
    @Binding var on: Bool
    var body: some View {
        Capsule().fill(on ? P.forest : Color(hex: 0x0F2F2A, opacity: 0.18))
            .frame(width: 50, height: 30)
            .overlay(alignment: on ? .trailing : .leading) {
                Circle().fill(Color.white).frame(width: 24, height: 24).padding(3)
                    .shadow(color: .black.opacity(0.25), radius: 1.5, y: 1)
            }
            .animation(.spring(response: 0.25, dampingFraction: 0.8), value: on)
            .onTapGesture { on.toggle() }
    }
}

struct SwitchRow: View {
    let title: String
    let sub: String
    @State private var on = true
    var first = false
    var body: some View {
        VStack(spacing: 0) {
            if !first { Rectangle().fill(P.hairline).frame(height: 0.5) }
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).pFont(16, .regular)
                    Text(sub).pFont(12.5, .regular, color: P.text2)
                }
                Spacer()
                PaevosSwitch(on: $on)
            }
            .padding(.vertical, 13)
        }
    }
}

struct PrimaryButton: View {
    let title: String
    var body: some View {
        Text(title).pFont(16, .medium, color: .white)
            .frame(maxWidth: .infinity).frame(height: 52)
            .background(Capsule().fill(P.forest))
    }
}

struct SecondaryButton: View {
    let title: String
    var body: some View {
        Text(title).pFont(16, .medium)
            .frame(maxWidth: .infinity).frame(height: 52)
            .overlay(Capsule().strokeBorder(P.hairline, lineWidth: 1))
    }
}

struct LinkText: View {
    let title: String
    var size: CGFloat = 14.5
    var body: some View { Text(title).pFont(size, .medium, color: P.forest) }
}

struct CategoryBarRow: View {
    let name: String
    let now: Double
    let last: Double
    var first = false
    private func bar(_ v: Double, _ c: Color, _ textColor: Color) -> some View {
        HStack(spacing: 8) {
            GeometryReader { g in
                Capsule().fill(c).frame(width: max(6, (g.size.width - 44) * CGFloat(v / 130)), height: 6)
                    .frame(maxHeight: .infinity, alignment: .center)
            }
            .frame(height: 6)
            Text("$\(Int(v))").pFont(11.5, .regular, color: textColor).frame(width: 36, alignment: .leading)
        }
    }
    var body: some View {
        VStack(spacing: 0) {
            if !first { Rectangle().fill(P.hairline).frame(height: 0.5) }
            VStack(spacing: 7) {
                HStack {
                    Text(name).pFont(16, .medium)
                    Spacer()
                    Text("−$\(Int(last - now))").pFont(14, .regular)
                }
                VStack(spacing: 3) { bar(now, P.forest, P.text); bar(last, Color(hex: 0x0F2F2A, opacity: 0.22), P.text2) }
            }
            .padding(.vertical, 12)
        }
    }
}

// MARK: - 02 Balance history

struct BalanceChart: View {
    let vals: [Double] = [2900, 2860, 2760, 2700, 2600, 2540, 2480, 2420, 2380, 4830, 3630, 3500, 3330, 3296, 3204, 3260, 3236, 3352, 3390, 3418]
    var body: some View {
        Canvas { ctx, size in
            let k = size.width / 342
            let H: CGFloat = 150
            func y(_ v: Double) -> CGFloat { H - CGFloat((v - 2200) / 2800) * H }
            func x(_ i: Int) -> CGFloat { CGFloat(i) * 298 / 19 * k }
            for (v, t) in [(3000.0, "$3k"), (4000.0, "$4k")] {
                var g = Path(); g.move(to: CGPoint(x: 0, y: y(v))); g.addLine(to: CGPoint(x: 304 * k, y: y(v)))
                ctx.stroke(g, with: .color(P.hairline), lineWidth: 0.5)
                ctx.draw(Text(t).font(.custom("Outfit-Regular", size: 10)).foregroundColor(P.text2), at: CGPoint(x: size.width, y: y(v)), anchor: .trailing)
            }
            var line = Path()
            for (i, v) in vals.enumerated() { let p = CGPoint(x: x(i), y: y(v)); i == 0 ? line.move(to: p) : line.addLine(to: p) }
            var area = line
            area.addLine(to: CGPoint(x: x(19), y: H)); area.addLine(to: CGPoint(x: 0, y: H)); area.closeSubpath()
            ctx.fill(area, with: .linearGradient(Gradient(colors: [P.chartGreen.opacity(0.22), P.chartGreen.opacity(0)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: H)))
            ctx.stroke(line, with: .color(P.forest), style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
            let end = CGPoint(x: x(19), y: y(3418)), pay = CGPoint(x: x(9), y: y(4830))
            ctx.fill(Path(ellipseIn: CGRect(x: end.x - 4.5, y: end.y - 4.5, width: 9, height: 9)), with: .color(P.forest))
            ctx.stroke(Path(ellipseIn: CGRect(x: end.x - 4.5, y: end.y - 4.5, width: 9, height: 9)), with: .color(Color(hex: 0xF4F8F2)), lineWidth: 2)
            ctx.fill(Path(ellipseIn: CGRect(x: pay.x - 3.5, y: pay.y - 3.5, width: 7, height: 7)), with: .color(P.gold))
            ctx.draw(Text("Paycheck").font(.custom("Outfit-Regular", size: 10.5)).foregroundColor(P.text2), at: CGPoint(x: pay.x, y: pay.y - 9), anchor: .bottom)
            ctx.draw(Text("Oct 14").font(.custom("Outfit-Regular", size: 10.5)).foregroundColor(P.text2), at: CGPoint(x: 0, y: H + 20), anchor: .leading)
            ctx.draw(Text("Today").font(.custom("Outfit-Regular", size: 10.5)).foregroundColor(P.text), at: CGPoint(x: end.x + 4, y: H + 20), anchor: .trailing)
        }
        .frame(height: 174)
    }
}

struct BalanceHistoryView: View {
    var body: some View {
        DetailScreen(title: "Checking", sub: "••2210 at Chase") {
            VStack(alignment: .leading, spacing: 0) {
                BigNumber(value: "$3,418", unit: "available now").padding(.horizontal, 24).padding(.top, 18)
                Text("Up $88 this week").pFont(14, .regular, color: P.positive).padding(.horizontal, 24).padding(.top, 2)
                HStack(spacing: 22) {
                    ForEach(["7D", "30D", "90D", "1Y"], id: \.self) { t in
                        Text(t).pFont(14, t == "30D" ? .medium : .regular, color: t == "30D" ? P.text : P.text2)
                            .padding(.bottom, 5)
                            .overlay(alignment: .bottom) { if t == "30D" { Rectangle().fill(P.forest).frame(height: 2) } }
                    }
                }.padding(.horizontal, 24).padding(.top, 22)
                BalanceChart().padding(.horizontal, 24).padding(.top, 14)
                VStack(spacing: 0) {
                    KV(label: "Highest, Nov 2", value: "$4,830", first: true)
                    KV(label: "Lowest, Oct 30", value: "$2,380")
                    KV(label: "Average", value: "$3,214")
                }.padding(.horizontal, 24).padding(.top, 14)
                SectionHeader(title: "Accounts")
                VStack(spacing: 0) {
                    KV(label: "Checking ••2210", value: "$3,418", first: true)
                    KV(label: "Savings ••8841", value: "$2,490")
                    KV(label: "Card ••4821", value: "owe $742")
                    KV(label: "Card ••0937", value: "owe $315")
                    KV(label: "All accounts", value: "$5,908", emphasis: true)
                }.padding(.horizontal, 24).padding(.top, 2)
                SectionHeader(title: "Large moves")
                VStack(spacing: 0) {
                    ListRow(glyph: "building.columns", name: "Paycheck", sub: "Income • Nov 2", amount: "+$2,450", first: true)
                    ListRow(glyph: "calendar", name: "Rent", sub: "Housing • Nov 3", amount: "−$1,200")
                }.padding(.horizontal, 24).padding(.top, 2)
            }
        }
    }
}

// MARK: - 03 Payment details, 04 Edit payment

struct PaymentDetailsView: View {
    var body: some View {
        DetailScreen(title: "Car insurance", sub: "Expected payment") {
            VStack(alignment: .leading, spacing: 0) {
                BigNumber(value: "$142").padding(.horizontal, 24).padding(.top, 18)
                Text("Fri, Nov 13 • From Checking ••2210").pFont(14, .regular, color: P.text2).padding(.horizontal, 24).padding(.top, 4)
                VStack(spacing: 0) {
                    KV(label: "Checking now", value: "$3,418", first: true)
                    KV(label: "After payment", value: "$3,276", emphasis: true)
                }.padding(.horizontal, 24).padding(.top, 18)
                SectionHeader(title: "Details")
                VStack(spacing: 0) {
                    KV(label: "Repeats", value: "Monthly, on the 13th", first: true)
                    KV(label: "Last paid", value: "Oct 13, $142")
                    KV(label: "Seen in your history", value: "6 payments")
                    KV(label: "Category", value: "Insurance")
                }.padding(.horizontal, 24).padding(.top, 2)
                GoldRuleNote(text: "Paevos spotted this from your past payments. It does not pay bills or move money. It only plans around it.", size: 14, color: P.text2)
                    .padding(.horizontal, 24).padding(.top, 22)
                PrimaryButton(title: "Edit expected payment").padding(.horizontal, 24).padding(.top, 26)
                LinkText(title: "Stop expecting this", size: 14).frame(maxWidth: .infinity).padding(.top, 14)
            }
        }
    }
}

struct EditPaymentView: View {
    var body: some View {
        DetailScreen(title: "Edit payment", sub: "Car insurance", tabBar: false) {
            VStack(alignment: .leading, spacing: 0) {
                VStack(spacing: 0) {
                    FieldRow(label: "Name", value: "Car insurance", first: true)
                    FieldRow(label: "Amount", value: "$142")
                    FieldRow(label: "Next date", value: "Fri, Nov 13")
                    FieldRow(label: "Repeats", value: "Monthly")
                    FieldRow(label: "From", value: "Checking ••2210")
                }.padding(.horizontal, 24).padding(.top, 20)
                SwitchRow(title: "Plan around this", sub: "Counts toward your suggestion", first: true).padding(.horizontal, 24).padding(.top, 10)
                Text("After payment, checking would be $3,276.").pFont(13.5, .regular, color: P.text2).padding(.horizontal, 24).padding(.top, 14)
                VStack(spacing: 12) { PrimaryButton(title: "Save"); SecondaryButton(title: "Cancel") }.padding(.horizontal, 24).padding(.top, 28)
            }
        }
    }
}

// MARK: - 05 Daily guide sheet (draw over Home with a scrim), 06 Your numbers

struct GuideSheetView: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            MintPremierHomeView(tab: .constant(0))
            Color(hex: 0x0F2F2A, opacity: 0.42).ignoresSafeArea()
            VStack(alignment: .leading, spacing: 0) {
                Capsule().fill(Color(hex: 0x0F2F2A, opacity: 0.22)).frame(width: 38, height: 5).frame(maxWidth: .infinity)
                HStack {
                    Text("Today's guide").pFont(15, .regular, color: P.text2)
                    Spacer()
                    Image(systemName: "xmark").font(.system(size: 12, weight: .semibold))
                        .frame(width: 32, height: 32).background(Circle().fill(Color(hex: 0x0F2F2A, opacity: 0.07)))
                }.padding(.top, 22)
                Text("$83").pFont(54, .extraLight, tracking: -0.05).padding(.top, 2)
                Text("a day until payday on Dec 2. A guide, not a limit.").pFont(14, .regular, color: P.text2).padding(.top, 2)
                VStack(spacing: 0) {
                    KV(label: "Checking now", value: "$3,418", first: true)
                    KV(label: "Expected payments", value: "−$642", sub: "Insurance, Spotify, phone, card payments")
                    KV(label: "Buffer you keep", value: "−$1,116")
                    KV(label: "Left until payday", value: "$1,660", emphasis: true)
                    KV(label: "Days to payday", value: "÷ 20")
                }.padding(.top, 18)
                Text("Pending purchases can change this. Paevos plans with your numbers and never moves money.")
                    .pFont(13, .regular, color: P.text2).lineSpacing(2).padding(.top, 14)
                HStack(spacing: 10) { SecondaryButton(title: "Adjust"); PrimaryButton(title: "Review payments") }.padding(.top, 20)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 24).padding(.top, 10)
            .frame(maxWidth: .infinity).frame(height: 694)
            .background(UnevenRoundedRectangle(topLeadingRadius: 34, topTrailingRadius: 34).fill(Color(hex: 0xF6FAF4)).ignoresSafeArea(edges: .bottom))
        }
    }
}

struct YourNumbersView: View {
    var body: some View {
        DetailScreen(title: "Your numbers", sub: "These shape the guide", tabBar: false) {
            VStack(alignment: .leading, spacing: 0) {
                VStack(spacing: 0) {
                    FieldRow(label: "Buffer", value: "$1,116", first: true)
                    FieldRow(label: "Next payday", value: "Dec 2, 2026")
                    FieldRow(label: "Expected income", value: "$2,450")
                }.padding(.horizontal, 24).padding(.top, 20)
                SwitchRow(title: "Plan around expected payments", sub: "Insurance, Spotify, phone, cards", first: true).padding(.horizontal, 24).padding(.top, 10)
                SectionHeader(title: "Preview")
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("$83").pFont(30, .extraLight, tracking: -0.04)
                    Text("a day").pFont(14, .regular, tracking: 0, color: P.text2)
                }.padding(.horizontal, 24).padding(.top, 6)
                Text("These settings change the guide only. They do not move money.").pFont(13.5, .regular, color: P.text2)
                    .padding(.horizontal, 24).padding(.top, 6)
                VStack(spacing: 12) { PrimaryButton(title: "Save"); SecondaryButton(title: "Cancel") }.padding(.horizontal, 24).padding(.top, 28)
            }
        }
    }
}

// MARK: - 07 This week, 08 Dining

struct ThisWeekView: View {
    var body: some View {
        DetailScreen(title: "This week", sub: "Mon, Nov 9 to Thu, Nov 12") {
            VStack(alignment: .leading, spacing: 0) {
                BigNumber(value: "$172").padding(.horizontal, 24).padding(.top, 18)
                Text("$102 less than the same days last week, $274").pFont(14, .regular, color: P.text2).padding(.horizontal, 24).padding(.top, 4)
                SectionHeader(title: "By category")
                HStack(spacing: 14) {
                    HStack(spacing: 6) { Capsule().fill(P.forest).frame(width: 14, height: 6); Text("This week").pFont(12, .regular, color: P.text2) }
                    HStack(spacing: 6) { Capsule().fill(Color(hex: 0x0F2F2A, opacity: 0.22)).frame(width: 14, height: 6); Text("Last week").pFont(12, .regular, color: P.text2) }
                }.padding(.horizontal, 24).padding(.top, 4)
                VStack(spacing: 0) {
                    CategoryBarRow(name: "Dining", now: 30, last: 96, first: true)
                    CategoryBarRow(name: "Groceries", now: 114, last: 118)
                    CategoryBarRow(name: "Shopping", now: 22, last: 46)
                    CategoryBarRow(name: "Transport", now: 6, last: 14)
                }.padding(.horizontal, 24).padding(.top, 6)
                SectionHeader(title: "Purchases", right: "6 this week")
                VStack(spacing: 0) {
                    ListRow(glyph: "fork.knife", name: "Starbucks", sub: "Dining • Thu", amount: "−$12.00", first: true)
                    ListRow(glyph: "cart", name: "Ralphs", sub: "Groceries • Thu", amount: "−$38.20")
                    ListRow(glyph: "fork.knife", name: "Chipotle", sub: "Dining • Wed", amount: "−$18.40")
                    ListRow(glyph: "cart", name: "Whole Foods", sub: "Groceries • Tue", amount: "−$76.10")
                    ListRow(glyph: "bus", name: "Metro", sub: "Transport • Tue", amount: "−$6.00")
                    ListRow(glyph: "bag", name: "Target", sub: "Shopping • Mon", amount: "−$21.60")
                }.padding(.horizontal, 24).padding(.top, 2)
            }
        }
    }
}

struct DiningView: View {
    var body: some View {
        DetailScreen(title: "Dining", sub: "Mon, Nov 9 to Thu, Nov 12") {
            VStack(alignment: .leading, spacing: 0) {
                BigNumber(value: "$30", unit: "2 purchases").padding(.horizontal, 24).padding(.top, 18)
                Text("$66 less than the same days last week, $96").pFont(14, .regular, color: P.text2).padding(.horizontal, 24).padding(.top, 4)
                GoldRuleNote(text: "Last week was five meals out. This week, two. At this pace Dining ends November near $260, under your $300.")
                    .padding(.horizontal, 24).padding(.top, 22)
                SectionHeader(title: "November")
                VStack(alignment: .leading, spacing: 9) {
                    HStack(alignment: .firstTextBaseline) {
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text("$126").pFont(30, .extraLight, tracking: -0.04)
                            Text("of $300").pFont(14, .regular, tracking: 0, color: P.text2)
                        }
                        Spacer()
                        Text("42%").pFont(13.5, .regular, color: P.text2)
                    }
                    GeometryReader { g in
                        ZStack(alignment: .leading) {
                            Capsule().fill(P.track)
                            Capsule().fill(P.forest).frame(width: g.size.width * 0.42)
                        }
                    }.frame(height: 6)
                }.padding(.horizontal, 24).padding(.top, 4)
                SectionHeader(title: "Purchases", right: "2 this week")
                VStack(spacing: 0) {
                    ListRow(glyph: "fork.knife", name: "Starbucks", sub: "Dining • Thu", amount: "−$12.00", first: true)
                    ListRow(glyph: "fork.knife", name: "Chipotle", sub: "Dining • Wed", amount: "−$18.40")
                }.padding(.horizontal, 24).padding(.top, 2)
                AskPill(placeholder: "Ask Paevos about dining", height: 54).padding(.horizontal, 24).padding(.top, 26)
            }
        }
    }
}

// MARK: - 09 Activity list, 10 Transaction detail

struct ActivityListView: View {
    private func group<R: View>(_ day: String, _ total: String, @ViewBuilder _ rows: () -> R) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(title: day, right: total, top: 22)
            VStack(spacing: 0) { rows() }.padding(.horizontal, 24).padding(.top, 2)
        }
    }
    var body: some View {
        DetailScreen(title: "Activity", sub: "All accounts") {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass").font(.system(size: 15)).foregroundStyle(P.placeholder)
                    Text("Search merchants").pFont(15, .regular, color: P.placeholder)
                    Spacer()
                }
                .padding(.horizontal, 16).frame(height: 46)
                .background(Capsule().fill(Color.white.opacity(0.65)))
                .overlay(Capsule().strokeBorder(P.hairline, lineWidth: 1))
                .padding(.horizontal, 24).padding(.top, 16)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(["All", "Dining", "Groceries", "Transport", "Shopping"], id: \.self) { t in
                            Text(t).pFont(14, t == "All" ? .medium : .regular, color: t == "All" ? .white : P.text)
                                .padding(.horizontal, 15).frame(height: 34)
                                .background(Capsule().fill(t == "All" ? P.forest : Color.clear))
                                .overlay(Capsule().strokeBorder(t == "All" ? Color.clear : P.hairline, lineWidth: 1))
                        }
                    }.padding(.horizontal, 24)
                }.padding(.top, 16)
                group("Thu, Nov 12", "−$50.20") {
                    ListRow(glyph: "fork.knife", name: "Starbucks", sub: "Dining • Pending", amount: "−$12.00", first: true)
                    ListRow(glyph: "cart", name: "Ralphs", sub: "Groceries • Posted", amount: "−$38.20")
                }
                group("Wed, Nov 11", "−$18.40") { ListRow(glyph: "fork.knife", name: "Chipotle", sub: "Dining • Posted", amount: "−$18.40", first: true) }
                group("Tue, Nov 10", "−$82.10") {
                    ListRow(glyph: "cart", name: "Whole Foods", sub: "Groceries • Posted", amount: "−$76.10", first: true)
                    ListRow(glyph: "bus", name: "Metro", sub: "Transport • Posted", amount: "−$6.00")
                }
                group("Mon, Nov 9", "−$21.60") { ListRow(glyph: "bag", name: "Target", sub: "Shopping • Posted", amount: "−$21.60", first: true) }
            }
        }
    }
}

struct TransactionDetailView: View {
    var body: some View {
        DetailScreen(title: "Chipotle", sub: "Wed, Nov 11 • Posted") {
            VStack(alignment: .leading, spacing: 0) {
                BigNumber(value: "−$18.40").padding(.horizontal, 24).padding(.top, 18)
                SectionHeader(title: "Details")
                VStack(spacing: 0) {
                    KV(label: "Account", value: "Card ••4821", first: true)
                    VStack(spacing: 0) {
                        Rectangle().fill(P.hairline).frame(height: 0.5)
                        HStack(alignment: .firstTextBaseline) {
                            Text("Category").pFont(15, .regular, color: P.text2)
                            Spacer()
                            Text("Dining").pFont(16, .regular)
                            LinkText(title: "Change", size: 15)
                        }.padding(.vertical, 13)
                    }
                    KV(label: "Date", value: "Wed, Nov 11")
                    KV(label: "Status", value: "Posted")
                }.padding(.horizontal, 24).padding(.top, 2)
                SectionHeader(title: "How Paevos sorted it")
                Text("Your bank labels this as Food and Drink, restaurant. Paevos files it under Dining. If you change it, Paevos remembers for Chipotle.")
                    .pFont(14.5, .regular, color: P.text2).lineSpacing(3).padding(.horizontal, 24).padding(.top, 6)
                SectionHeader(title: "Note")
                Text("Add a note").pFont(15, .regular, color: Color(hex: 0x7A8C86))
                    .padding(.horizontal, 16).frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.55)))
                    .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(P.hairline, lineWidth: 1))
                    .padding(.horizontal, 24).padding(.top, 8)
                VStack(alignment: .leading, spacing: 14) {
                    LinkText(title: "Always sort Chipotle as Dining", size: 15)
                    LinkText(title: "See all Chipotle purchases", size: 15)
                }.padding(.horizontal, 24).padding(.top, 24)
            }
        }
    }
}
