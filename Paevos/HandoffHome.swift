import SwiftUI
import Charts

struct HandoffHome: View {
    let ledger: HandoffLedger
    var reviewItems: [ManualTransaction] = []
    var showAfford: () -> Void
    @State private var selectedAccount: HandoffAccount?
    @State private var addAccount = false
    @State private var reorder = false
    @State private var showBills = false
    @State private var review = false
    @State private var visibleAccount: UUID?
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HandoffCashHistory(ledger: ledger)
            HStack {
                HandoffLabel(title: "ACCOUNTS")
                Spacer()
                if !ledger.accounts.isEmpty { Button("Edit order") { reorder = true }.font(Handoff.caption).foregroundStyle(Handoff.secondary) }
            }.padding(.top, 36).padding(.bottom, 24)
            if ledger.accounts.isEmpty {
                Button { addAccount = true } label: {
                    HandoffEmpty(title: "Add an account", detail: "Record your first balance to bring your accounts together.", icon: "building.columns")
                }.buttonStyle(.plain)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(ledger.accounts) { account in
                            Button { selectedAccount = account } label: { HandoffAccountCard(account: account) }.buttonStyle(.plain).id(account.id)
                        }
                        Button { addAccount = true } label: {
                            Label("Add account", systemImage: "plus").font(Handoff.body)
                                .frame(width: 150, height: Handoff.accountHeight).handoffSurface()
                        }
                    }.scrollTargetLayout()
                }
                .scrollClipDisabled()
                .scrollTargetBehavior(.viewAligned)
                .scrollPosition(id: $visibleAccount)
                HStack(spacing: 5) {
                    ForEach(ledger.accounts) { account in
                        Capsule().fill((visibleAccount ?? ledger.accounts.first?.id) == account.id ? Handoff.ink : Handoff.rule).frame(width: 16, height: 2)
                    }
                }.frame(maxWidth: .infinity).padding(.top, 18)
            }
            HandoffAffordEntry(action: showAfford).padding(.horizontal, -6).padding(.top, 22)
            let soon = ledger.bills.filter { bill in
                guard !bill.paid, let days = Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: Handoff.now), to: bill.due).day else { return false }
                return days >= 0 && days < 9
            }.sorted { $0.due < $1.due }
            HStack {
                HandoffLabel(title: "UPCOMING BILLS"); Spacer()
                Button { showBills = true } label: {
                    Text(soon.reduce(0) { $0 + $1.amount }.formatted(.currency(code: "USD").precision(.fractionLength(0))) + " · next 9 days ›")
                }.font(.system(size: 13, weight: .medium)).foregroundStyle(Handoff.secondary)
            }.padding(.top, 28).padding(.bottom, 12)
            HandoffBillRows(bills: soon, showTotal: true) { _ in showBills = true }.padding(.horizontal, -6)
            if !reviewItems.isEmpty {
                Button { review = true } label: {
                    HStack(spacing: 12) {
                        HStack(spacing: -9) {
                            ForEach(reviewItems.prefix(3)) { item in HandoffMerchantMark(name: item.name, size: 28).overlay(Circle().strokeBorder(Handoff.background, lineWidth: 2)) }
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(reviewItems.count) transaction\(reviewItems.count == 1 ? "" : "s") to review").font(.system(size: 14, weight: .semibold))
                            Text(reviewItems.map(\.name).joined(separator: ", ")).font(.system(size: 12, weight: .medium)).foregroundStyle(Handoff.muted).lineLimit(1)
                        }
                        Spacer(minLength: 4)
                        Text("Review").font(.system(size: 13, weight: .semibold)).foregroundStyle(Handoff.accentLink)
                    }.padding(.horizontal, 14).padding(.vertical, 12)
                        .background(Handoff.surface, in: RoundedRectangle(cornerRadius: 18)).overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(Handoff.rule))
                }.buttonStyle(.plain).padding(.horizontal, -6).padding(.top, 12)
            }
            if let message = ledger.message { Text(message).font(Handoff.caption).foregroundStyle(Handoff.muted) }
        }
        .fullScreenCover(item: $selectedAccount) { account in HandoffAccountDetail(ledger: ledger, accountID: account.id) }
        #if DEBUG
        .task {
            switch ProcessInfo.processInfo.arguments.first(where: { $0.hasPrefix("--handoff-sheet=") })?.replacingOccurrences(of: "--handoff-sheet=", with: "") {
            case "bills": showBills = true
            case "account-detail": selectedAccount = ledger.accounts.first
            case "account-order": reorder = true
            default: break
            }
        }
        #endif
        .sheet(isPresented: $addAccount) { HandoffAccountEditor(ledger: ledger) }
        .sheet(isPresented: $reorder) { HandoffAccountOrder(ledger: ledger) }
        .sheet(isPresented: $showBills) { HandoffBills(ledger: ledger).presentationBackground(Handoff.background).presentationDetents([.fraction(0.75), .large]).presentationDragIndicator(.visible) }
        .sheet(isPresented: $review) {
            VStack(alignment: .leading, spacing: 24) {
                HandoffSheetHeader(title: "Review")
                HandoffEmpty(title: "All clear", detail: "There are no imported transactions waiting for categorization.", icon: "checkmark.circle")
                Spacer()
            }.padding(Handoff.margin).presentationBackground(Handoff.background).presentationDetents([.medium, .large])
        }
    }
}

struct HandoffCashHistory: View {
    let ledger: HandoffLedger
    @State private var selectedDate: Date?
    private var selectedPoint: HandoffBalancePoint? {
        guard let selectedDate else { return nil }
        return ledger.history.min { abs($0.date.timeIntervalSince(selectedDate)) < abs($1.date.timeIntervalSince(selectedDate)) }
    }
    var body: some View {
        let total = ledger.accounts.reduce(0) { $0 + $1.balance }
        VStack(spacing: 0) {
            HandoffLabel(title: "TOTAL CASH · \(ledger.accounts.count) ACCOUNTS").tracking(0.4)
            if ledger.accounts.isEmpty { Text("—").font(Handoff.hero).padding(.top, 12) }
            else { HandoffMoney(amount: selectedPoint?.amount ?? total, size: 58).padding(.top, 12) }
            if let point = selectedPoint {
                Text(point.date.formatted(date: .abbreviated, time: .omitted)).font(Handoff.caption).foregroundStyle(Handoff.secondary).padding(.top, 12)
            } else if let first = ledger.history.first, ledger.history.count > 1 {
                let difference = total - first.amount
                (Text((difference >= 0 ? "+" : "") + difference.formatted(.currency(code: "USD").precision(.fractionLength(0)))).fontWeight(.semibold).foregroundColor(difference >= 0 ? Handoff.gain : Handoff.secondary)
                 + Text(" since " + first.date.formatted(.dateTime.month(.abbreviated).day())))
                    .font(Handoff.caption).foregroundStyle(Handoff.secondary).padding(.top, 12)
            } else {
                Text(ledger.accounts.isEmpty ? "Your accounts, in one clear view" : "Manually recorded balance").font(Handoff.caption).foregroundStyle(Handoff.secondary).padding(.top, 12)
            }
            if ledger.history.count > 1 {
                Chart(ledger.history) { point in
                    AreaMark(x: .value("Date", point.date), yStart: .value("Base", (ledger.history.map(\.amount).min() ?? 0)), yEnd: .value("Cash", point.amount))
                        .interpolationMethod(.catmullRom)
                        .foregroundStyle(LinearGradient(colors: [Handoff.chartFill, .clear], startPoint: .top, endPoint: .bottom))
                    LineMark(x: .value("Date", point.date), y: .value("Cash", point.amount))
                        .interpolationMethod(.catmullRom).foregroundStyle(Handoff.chartLine).lineStyle(StrokeStyle(lineWidth: 1.7))
                    if point.id == (selectedPoint ?? ledger.history.last)?.id {
                        PointMark(x: .value("Date", point.date), y: .value("Cash", point.amount)).foregroundStyle(Handoff.chartDot).symbolSize(40)
                    }
                }.chartXAxis(.hidden).chartYAxis(.hidden).chartYScale(domain: .automatic(includesZero: false))
                    .chartXSelection(value: $selectedDate).frame(height: Handoff.homeChartHeight)
                    .padding(.leading, -Handoff.margin).padding(.top, 14)
                    .accessibilityLabel("Manually recorded cash balance history")
                HStack {
                    Text(ledger.history.first?.date.formatted(.dateTime.month(.abbreviated).day()) ?? "")
                    Spacer(); Text("Touch and drag to explore").foregroundStyle(Handoff.secondary); Spacer(); Text("Today")
                }.font(Handoff.caption).foregroundStyle(Handoff.muted).padding(.top, 2)
            } else {
                HandoffEmpty(title: "Your balance over time", detail: "Your chart appears as you record balances.", icon: "chart.xyaxis.line").padding(.top, 24)
            }
        }.frame(maxWidth: .infinity).padding(.top, 16)
    }
}

struct HandoffAffordEntry: View {
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: "dollarsign.circle").font(Handoff.navIcon).frame(width: 40, height: 40)
                    .foregroundStyle(Handoff.affordIcon).overlay(Circle().stroke(Handoff.affordRing))
                VStack(alignment: .leading, spacing: 4) {
                    Text("Afford it").font(Handoff.section).foregroundStyle(Handoff.ink)
                    Text("Check before you buy").font(Handoff.caption).foregroundStyle(Handoff.muted)
                }
                Spacer()
                Text("Check").font(Handoff.body.weight(.semibold)).foregroundStyle(Handoff.checkInk)
                    .padding(.horizontal, 14).padding(.vertical, 8).background(Handoff.checkFill, in: Capsule())
            }.padding(.horizontal, 16).padding(.vertical, 14)
                .background(Handoff.surface, in: RoundedRectangle(cornerRadius: 18))
                .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(Handoff.rule))
        }.buttonStyle(.plain)
    }
}

/// Account card stock: neutral in dark mode, deep velvet green in light mode.
struct HandoffCardFill: View {
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        if scheme == .dark { Handoff.cardGradient }
        else {
            LinearGradient(colors: [Color(hex: 0x12342B), Color(hex: 0x061411)], startPoint: .topLeading, endPoint: .bottomTrailing)
                .overlay(RadialGradient(colors: [Color(hex: 0x1D4A3D), .clear], center: UnitPoint(x: 0.85, y: 0), startRadius: 0, endRadius: 190))
        }
    }
}

struct HandoffAccountCard: View {
    let account: HandoffAccount

    private var edge: Color {
        switch account.institution.lowercased() {
        case "chase": Color(hex: 0x1A6CBB)
        case "ally": Color(hex: 0x86307F)
        case "capital one": Color(hex: 0xD03027)
        default: Handoff.sage
        }
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                HandoffBankMark(institution: account.institution).frame(width: 24, height: 24).clipShape(Circle())
                Text(account.institution).font(Handoff.accountBank)
                Spacer(minLength: 4)
                Text(account.kind.uppercased()).font(Handoff.accountKind).tracking(0.8).foregroundStyle(Handoff.forestInk.opacity(0.85))
            }.frame(minHeight: 28)
            Text(account.name).font(Handoff.accountName).foregroundStyle(Handoff.forestInk)
            Spacer(minLength: 0)
            Text(account.balance, format: .currency(code: "USD")).font(Handoff.detailAmount).tracking(-1).monospacedDigit()
            HStack {
                Text(account.lastFour.isEmpty ? "Manual account" : "•••• " + account.lastFour).font(Handoff.caption).tracking(1.4)
                Spacer()
                Text("Recorded balance").font(Handoff.accountFooter)
            }.foregroundStyle(Handoff.forestInk.opacity(0.85))
        }.padding(18).frame(width: Handoff.accountWidth, height: Handoff.accountHeight)
            .foregroundStyle(Color(hex: 0xF1EFE9))
            .background {
                HandoffCardFill()
                    .overlay { HandoffCardTexture() }
                    .overlay(alignment: .leading) { edge.frame(width: 3) }
            }
            .clipShape(RoundedRectangle(cornerRadius: Handoff.accountRadius))
            .overlay(RoundedRectangle(cornerRadius: Handoff.accountRadius).strokeBorder(Handoff.rule))
    }
}

struct HandoffCardTexture: View {
    var body: some View {
        Canvas { context, size in
            var lines = Path()
            for x in stride(from: -size.height, through: size.width + size.height, by: 5) {
                lines.move(to: CGPoint(x: x, y: 0))
                lines.addLine(to: CGPoint(x: x - size.height * 0.46, y: size.height))
            }
            context.stroke(lines, with: .color(.white.opacity(0.012)), lineWidth: 2)
        }.accessibilityHidden(true)
    }
}

struct HandoffAccountEditor: View {
    let ledger: HandoffLedger
    var account: HandoffAccount?
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var institution = ""
    @State private var kind = "Checking"
    @State private var amount = ""
    @State private var lastFour = ""
    @State private var confirmDelete = false
    private var valid: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty && (Double(amount) ?? -1) >= 0 && (Double(amount) ?? .infinity) <= 1_000_000_000 }
    var body: some View {
        HandoffFormSheet(title: account == nil ? "Add account" : "Edit account") {
            HandoffField(title: "Account name", placeholder: "Everyday checking", text: $name)
            HandoffField(title: "Institution", placeholder: "Bank name", text: $institution)
            HStack {
                Text("Account type").font(Handoff.body).foregroundStyle(Handoff.muted)
                Spacer()
                Menu(kind) {
                    ForEach(["Checking", "Savings", "Cash"], id: \.self) { value in Button(value) { kind = value } }
                }.font(Handoff.body)
            }.padding(14).handoffSurface(radius: Handoff.fieldRadius)
            HandoffField(title: "Last four digits (optional)", text: $lastFour)
            HandoffField(title: "Recorded balance", placeholder: "0", text: $amount, currency: true)
            Text("Entered manually. This is not a verified bank balance.").font(Handoff.caption).foregroundStyle(Handoff.muted)
            HandoffPrimaryButton(title: "Save account") { save() }.disabled(!valid)
            if account != nil { Button("Delete account") { confirmDelete = true }.font(Handoff.body).foregroundStyle(Handoff.negative).padding(.vertical, 8) }
        }.onAppear {
            guard let account else { return }
            name = account.name; institution = account.institution; kind = account.kind
            amount = String(account.balance); lastFour = account.lastFour
        }.alert("Delete this manual account?", isPresented: $confirmDelete) {
            Button("Delete", role: .destructive) { ledger.accounts.removeAll { $0.id == account?.id }; ledger.recordBalance(); dismiss() }
        } message: { Text("This removes its recorded balance from your total.") }
    }
    private func save() {
        guard valid, let balance = Double(amount) else { return }
        let value = HandoffAccount(id: account?.id ?? UUID(), name: name.trimmingCharacters(in: .whitespaces), institution: institution.isEmpty ? "Manual" : institution, kind: kind, balance: balance, lastFour: String(lastFour.filter(\.isNumber).suffix(4)))
        if let index = ledger.accounts.firstIndex(where: { $0.id == value.id }) { ledger.accounts[index] = value }
        else { ledger.accounts.append(value) }
        ledger.recordBalance(); dismiss()
    }
}

struct HandoffAccountOrder: View {
    let ledger: HandoffLedger
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HandoffSheetHeader(title: "Edit order")
            Text("Drag your accounts into the order you want to see them.").font(Handoff.body).foregroundStyle(Handoff.muted)
            List {
                ForEach(ledger.accounts) { account in
                    HStack(spacing: 12) {
                        HandoffBankMark(institution: account.institution)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(account.name).font(Handoff.body.weight(.semibold))
                            Text(account.institution + " •• " + account.lastFour).font(Handoff.caption).foregroundStyle(Handoff.muted)
                        }
                    }.padding(.vertical, 12).listRowBackground(Handoff.background)
                }.onMove { source, destination in ledger.accounts.move(fromOffsets: source, toOffset: destination); ledger.save() }
            }.listStyle(.plain).scrollContentBackground(.hidden).environment(\.editMode, .constant(.active))
            HandoffPrimaryButton(title: "Done") { dismiss() }
        }.padding(Handoff.margin).background(Handoff.background).presentationBackground(Handoff.background).presentationDetents([.fraction(0.65), .large])
    }
}

struct HandoffBillRows: View {
    let bills: [HandoffBill]
    var showTotal = false
    var select: (HandoffBill) -> Void
    var body: some View {
        VStack(spacing: 0) {
            if bills.isEmpty {
                Text("No upcoming bills. Add a bill to keep its due date in view.")
                    .font(Handoff.body).foregroundStyle(Handoff.muted).frame(maxWidth: .infinity, alignment: .leading).padding(16)
            }
            ForEach(Array(bills.enumerated()), id: \.element.id) { index, bill in
                if index > 0 { Rectangle().fill(Handoff.rule).frame(height: 1) }
                Button { select(bill) } label: { row(bill) }.buttonStyle(.plain)
            }
            if showTotal && !bills.isEmpty {
                HStack {
                    Text("\(bills.count) bill\(bills.count == 1 ? "" : "s")").foregroundStyle(Handoff.muted)
                    Spacer()
                    Text(bills.reduce(0) { $0 + $1.amount }, format: .currency(code: "USD")).fontWeight(.semibold)
                }.font(.system(size: 12.5, weight: .medium)).padding(.horizontal, 16).padding(.vertical, 12)
                    .overlay(alignment: .top) { Rectangle().fill(Handoff.rule).frame(height: 1) }
            }
        }.background(Handoff.surface, in: RoundedRectangle(cornerRadius: 22)).overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(Handoff.rule))
    }
    private func row(_ bill: HandoffBill) -> some View {
        let days = Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: Handoff.now), to: Calendar.current.startOfDay(for: bill.due)).day ?? 99
        let increase = bill.previous.map { bill.amount - $0 } ?? 0
        return HStack(spacing: 14) {
            VStack(spacing: 0) {
                Text(bill.due.formatted(.dateTime.weekday(.abbreviated)).uppercased()).font(.system(size: 10, weight: .medium)).tracking(1.2).foregroundStyle(Handoff.muted)
                Text(bill.due, format: .dateTime.day()).font(.system(size: 24, weight: .light)).tracking(-0.7)
            }.frame(width: 40)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 5) {
                    Text(bill.name).font(.system(size: 14.5, weight: .semibold))
                    if !bill.paid && days <= 1 { Text(days <= 0 ? "TODAY" : "TOMORROW").font(.system(size: 10, weight: .semibold)).tracking(0.6).foregroundStyle(Handoff.accentLink) }
                }
                if bill.paid { Text("Paid").font(.system(size: 12, weight: .medium)).foregroundStyle(Handoff.muted) }
                else if increase > 0 { Text(increase.formatted(.currency(code: "USD").precision(.fractionLength(increase.rounded() == increase ? 0 : 2))) + " more than last month").font(.system(size: 12, weight: .medium)).foregroundStyle(Handoff.warm) }
                else { Text(bill.frequency ?? ("Due " + bill.due.formatted(.dateTime.month(.abbreviated).day()))).font(.system(size: 12, weight: .medium)).foregroundStyle(Handoff.muted) }
            }
            Spacer()
            Text(bill.amount.formatted(.currency(code: "USD").precision(.fractionLength(bill.amount.rounded() == bill.amount ? 0 : 2)))).font(.system(size: 16, weight: .medium)).tracking(-0.3)
        }.padding(.horizontal, 16).padding(.vertical, 14).contentShape(Rectangle())
    }
}

struct HandoffBills: View {
    let ledger: HandoffLedger
    @State private var adding = false
    @State private var selected: HandoffBill?
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HandoffSheetHeader(title: "Bills")
                HandoffLabel(title: "COMING UP")
                Text(ledger.bills.filter { !$0.paid }.reduce(0) { $0 + $1.amount }, format: .currency(code: "USD")).font(Handoff.amount)
                HandoffBillRows(bills: ledger.bills.filter { !$0.paid }.sorted { $0.due < $1.due }) { selected = $0 }
                if ledger.bills.isEmpty { HandoffEmpty(title: "Nothing due yet", detail: "Add the bills you want to track. Manual bills are separate from your budget.", icon: "calendar") }
                Button("+ Add a bill") { adding = true }.font(Handoff.body).frame(minHeight: 44)
                Text("Manually entered bills. Paevos does not make payments.").font(Handoff.caption).foregroundStyle(.secondary)
            }.padding(Handoff.margin)
        }
        .sheet(isPresented: $adding) { HandoffBillEditor(ledger: ledger) }
        .sheet(item: $selected) { HandoffBillDetail(ledger: ledger, billID: $0.id) }
    }
}

struct HandoffBillEditor: View {
    let ledger: HandoffLedger
    var bill: HandoffBill?
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var amount = ""
    @State private var due = Date()
    @State private var paid = false
    @State private var delete = false
    private var valid: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty && (Double(amount) ?? 0) > 0 && (Double(amount) ?? .infinity) <= 1_000_000_000 }
    var body: some View {
        HandoffFormSheet(title: bill == nil ? "Add bill" : "Edit bill") {
            HandoffField(title: "Bill name", placeholder: "e.g. Internet", text: $name)
            HandoffField(title: "Amount", placeholder: "0", text: $amount, currency: true)
            DatePicker("Due date", selection: $due, displayedComponents: .date).font(Handoff.body).padding(14).handoffSurface(radius: Handoff.fieldRadius)
            Toggle("Marked paid", isOn: $paid).font(Handoff.body).tint(Handoff.sage).padding(14).handoffSurface(radius: Handoff.fieldRadius)
            HandoffPrimaryButton(title: "Save bill") {
                guard valid, let amount = Double(amount) else { return }
                let value = HandoffBill(id: bill?.id ?? UUID(), name: name, amount: amount, due: due, paid: paid)
                if let index = ledger.bills.firstIndex(where: { $0.id == value.id }) { ledger.bills[index] = value }
                else { ledger.bills.append(value) }
                ledger.save(); dismiss()
            }.disabled(!valid)
            if bill != nil { Button("Delete bill") { delete = true }.font(Handoff.body).foregroundStyle(Handoff.negative).padding(.vertical, 8) }
        }.onAppear { if let bill { name = bill.name; amount = String(bill.amount); due = bill.due; paid = bill.paid } }
            .alert("Delete bill?", isPresented: $delete) {
                Button("Delete", role: .destructive) { ledger.bills.removeAll { $0.id == bill?.id }; ledger.save(); dismiss() }
            }
    }
}

struct HandoffAfford: View {
    let ledger: HandoffLedger
    @State private var amount = ""
    @State private var name = ""
    @State private var checked = false
    var body: some View {
        HandoffFormSheet(title: "Afford it") {
            Text("Before you buy").font(Handoff.caption).foregroundStyle(Handoff.accentText).padding(.top, 20)
            Text("Make room for it.").font(Handoff.title).tracking(-1)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("$").font(Handoff.detailAmount).foregroundStyle(Handoff.accentText)
                TextField("0", text: $amount).keyboardType(.decimalPad).font(Handoff.hero)
            }.padding(.top, 12)
            HStack(spacing: 8) {
                ForEach([25, 50, 120, 300], id: \.self) { value in
                    Button { amount = String(value); checked = true } label: {
                        let on = Double(amount) == Double(value)
                        Text("$\(value)").font(Handoff.body).foregroundStyle(on ? Handoff.chipOnInk : Handoff.ink).padding(.horizontal, 16).frame(height: 38).handoffSurface(radius: 24)
                            .background(on ? Handoff.chipOnFill : .clear, in: Capsule())
                            .overlay(Capsule().strokeBorder(on ? Handoff.chipOnEdge : .clear, lineWidth: 1.5))
                    }.buttonStyle(.plain)
                }
            }
            if let purchase = Double(amount), purchase > 0, purchase <= 1_000_000_000, !ledger.accounts.isEmpty {
                let total = ledger.accounts.reduce(0) { $0 + $1.balance }
                let bills = ledger.bills.filter { !$0.paid }.reduce(0) { $0 + $1.amount }
                VStack(alignment: .leading, spacing: 16) {
                    HStack { Text("Left after this purchase"); Spacer(); Text("Estimate").fontWeight(.semibold).foregroundStyle(Handoff.tagInk).padding(.horizontal, 10).padding(.vertical, 5).background(Handoff.tagFill, in: Capsule()) }.font(Handoff.caption).foregroundStyle(Handoff.secondary)
                    HandoffMoney(amount: total - purchase - bills, compact: true)
                    Divider()
                    HStack { Text("Recorded accounts"); Spacer(); Text(total, format: .currency(code: "USD")) }
                    HStack { Text("This purchase"); Spacer(); Text(-purchase, format: .currency(code: "USD")) }
                    HStack { Text("Unpaid bills"); Spacer(); Text(-bills, format: .currency(code: "USD")) }
                    Text("Based on manual records. Other spending, future income, and a safety buffer are not included.").font(Handoff.caption).foregroundStyle(Handoff.secondary)
                }.font(Handoff.body).padding(20).background(Handoff.surface, in: RoundedRectangle(cornerRadius: Handoff.heroRadius))
                    .overlay(RoundedRectangle(cornerRadius: Handoff.heroRadius).strokeBorder(Handoff.rule))
                    .padding(.horizontal, -2)
            } else {
                Text(ledger.accounts.isEmpty ? "Add an account balance first to see what a purchase would leave." : "Enter a purchase amount to see your estimate.").font(Handoff.body).foregroundStyle(Handoff.muted).padding(.top, 16)
            }
        }
        #if DEBUG
        .onAppear { if let argument = ProcessInfo.processInfo.arguments.first(where: { $0.hasPrefix("--handoff-afford=") }) { amount = argument.replacingOccurrences(of: "--handoff-afford=", with: "") } }
        #endif
    }
}
