import SwiftUI

struct HandoffAccountDetail: View {
    let ledger: HandoffLedger
    let accountID: UUID
    @State private var editing = false
    @State private var balance = ""
    @Environment(\.dismiss) private var dismiss
    private var account: HandoffAccount? { ledger.accounts.first { $0.id == accountID } }
    var body: some View {
        HandoffFormSheet(title: account?.name ?? "Account") {
            if let account {
                VStack(alignment: .leading, spacing: 12) {
                    HStack { HandoffBankMark(institution: account.institution); Spacer(); Text(account.kind.uppercased()).font(Handoff.eyebrow).tracking(1.2).foregroundStyle(Handoff.forestInk.opacity(0.85)) }
                    VStack(alignment: .leading, spacing: 3) {
                        Text(account.name).font(Handoff.section)
                        Text(account.institution + " •• " + account.lastFour).font(Handoff.caption).foregroundStyle(Handoff.forestInk.opacity(0.85))
                    }
                    Spacer(minLength: 26)
                    Text(account.balance, format: .currency(code: "USD")).font(Handoff.detailAmount).tracking(-1)
                }.padding(20).frame(maxWidth: .infinity, minHeight: 190, alignment: .leading)
                    .foregroundStyle(Color(hex: 0xF1EFE9))
                    .background { HandoffCardFill().overlay { HandoffCardTexture() } }
                    .clipShape(RoundedRectangle(cornerRadius: 20)).overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(Handoff.rule))
                    .padding(.top, 12)
                VStack(spacing: 14) {
                    HandoffDetailRow(title: "Bank", value: account.institution)
                    HandoffDetailRow(title: "Type", value: account.kind)
                    HandoffDetailRow(title: "Account ending", value: account.lastFour.isEmpty ? "—" : account.lastFour)
                    HandoffDetailRow(title: "Share of total cash", value: (account.balance / max(ledger.accounts.reduce(0) { $0 + $1.balance }, 1)).formatted(.percent.precision(.fractionLength(0))))
                    HStack { Text("Counts toward Afford it").foregroundStyle(Handoff.muted); Spacer(); Text("Yes") }.font(Handoff.body)
                }.padding(16).handoffSurface()
                HandoffField(title: "Update balance", placeholder: "0", text: $balance, currency: true)
                HandoffPrimaryButton(title: "Save balance") {
                    guard let value = Double(balance), value >= 0, value <= 1_000_000_000, let index = ledger.accounts.firstIndex(where: { $0.id == accountID }) else { return }
                    ledger.accounts[index].balance = value
                    ledger.accounts[index].updated = Date()
                    ledger.recordBalance()
                    dismiss()
                }.disabled((Double(balance) ?? -1) < 0 || (Double(balance) ?? .infinity) > 1_000_000_000)
                HStack {
                    Text("Manually recorded balance").font(Handoff.caption).foregroundStyle(Handoff.muted)
                    Spacer()
                    Button("Edit account") { editing = true }.font(Handoff.caption)
                }.padding(.top, 4)
            }
        }.onAppear { balance = account.map { String($0.balance) } ?? "" }
            .sheet(isPresented: $editing) { if let account { HandoffAccountEditor(ledger: ledger, account: account) } }
            .onChange(of: ledger.accounts.count) { if account == nil { dismiss() } }
    }
}

struct HandoffBillDetail: View {
    let ledger: HandoffLedger
    let billID: UUID
    @State private var editing = false
    @Environment(\.dismiss) private var dismiss
    private var bill: HandoffBill? { ledger.bills.first { $0.id == billID } }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                HandoffSheetHeader(title: "Bill")
                if let bill {
                    Image(systemName: "calendar").font(.largeTitle).foregroundStyle(.secondary)
                    Text(bill.name).font(Handoff.title)
                    HandoffMoney(amount: bill.amount)
                    HandoffDetailRow(title: "Due", value: bill.due.formatted(date: .complete, time: .omitted))
                    HandoffDetailRow(title: "Status", value: bill.paid ? "Marked paid" : "Upcoming")
                    HandoffDetailRow(title: "Source", value: "Entered manually")
                    Text("Keep this bill separate from everyday category budgets. Paevos does not make payments.").font(Handoff.body).foregroundStyle(.secondary)
                    HandoffPrimaryButton(title: bill.paid ? "Mark unpaid" : "Mark paid") {
                        if let index = ledger.bills.firstIndex(where: { $0.id == billID }) {
                            ledger.bills[index].paid.toggle(); ledger.save()
                        }
                    }
                    Button("Edit bill") { editing = true }.font(Handoff.body).frame(minHeight: 44)
                }
            }.padding(Handoff.margin)
        }.background(Handoff.background)
            .sheet(isPresented: $editing) { if let bill { HandoffBillEditor(ledger: ledger, bill: bill) } }
            .onChange(of: ledger.bills.count) { if bill == nil { dismiss() } }
    }
}

struct HandoffPayoffDetail: View {
    let ledger: HandoffLedger
    let payoffID: UUID
    @State private var editing = false
    @Environment(\.dismiss) private var dismiss
    private var payoff: HandoffPayoff? { ledger.payoffs.first { $0.id == payoffID } }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                HandoffSheetHeader(title: "Payoff")
                if let payoff {
                    Text(payoff.name).font(Handoff.title)
                    HandoffLabel(title: "BALANCE REMAINING")
                    HandoffMoney(amount: payoff.balance)
                    ProgressView(value: max(0, payoff.original - payoff.balance), total: max(1, payoff.original)).tint(Handoff.sage)
                    HandoffDetailRow(title: "Paid down", value: max(0, payoff.original - payoff.balance).formatted(.currency(code: "USD")))
                    HandoffDetailRow(title: "Monthly payment", value: payoff.monthly.formatted(.currency(code: "USD")))
                    HandoffDetailRow(title: "APR", value: (payoff.apr / 100).formatted(.percent.precision(.fractionLength(1))))
                    HandoffEmpty(title: "One step at a time", detail: "Update your recorded balance after a payment. A payoff date is not shown because future interest, fees, and payment changes are not verified.", icon: "chart.line.downtrend.xyaxis")
                    HandoffPrimaryButton(title: "Update payoff") { editing = true }
                }
            }.padding(Handoff.margin)
        }.background(Handoff.background)
            .sheet(isPresented: $editing) { if let payoff { HandoffPayoffEditor(ledger: ledger, payoff: payoff) } }
            .onChange(of: ledger.payoffs.count) { if payoff == nil { dismiss() } }
    }
}

struct HandoffDetailRow: View {
    let title: String
    let value: String
    var body: some View {
        VStack(spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Text(title).foregroundStyle(.secondary)
                Spacer()
                Text(value).multilineTextAlignment(.trailing)
            }.font(Handoff.body)
            Divider()
        }
    }
}
