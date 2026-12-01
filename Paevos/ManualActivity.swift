import SwiftUI

struct ManualTransaction: Codable, Identifiable {
    let id: UUID
    let name: String
    let amountCents: Int64
    let category: String
    let date: Date
    /// Not yet posted by the bank; shown in the list but left out of spending totals.
    var pending: Bool? = nil
    /// Imported with a category the app is unsure about.
    var needsReview: Bool? = nil
}

struct ManualTransactionSheet: View {
    let categories: [String]
    let save: (ManualTransaction) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var amount = ""
    @State private var category = "Other"
    @State private var date = Date()

    var body: some View {
        HandoffFormSheet(title: "Add transaction") {
            HandoffField(title: "Merchant or description", placeholder: "e.g. Coffee", text: $name)
            HandoffField(title: "Amount", placeholder: "0", text: $amount, currency: true)
            VStack(alignment: .leading, spacing: 7) {
                Text("Category").font(Handoff.body).foregroundStyle(Handoff.muted)
                Menu {
                    ForEach(categories, id: \.self) { value in Button(value) { category = value } }
                } label: {
                    HStack { Text(category); Spacer(); Image(systemName: "chevron.down") }.font(Handoff.section).padding(14).handoffSurface(radius: Handoff.fieldRadius)
                }
            }
            DatePicker("Date", selection: $date, in: ...Date(), displayedComponents: .date).font(Handoff.body).padding(14).handoffSurface(radius: Handoff.fieldRadius)
            HandoffPrimaryButton(title: "Add transaction") {
                guard let dollars = Double(amount), dollars >= 0.01, dollars <= 1_000_000_000 else { return }
                save(ManualTransaction(id: UUID(), name: name.trimmingCharacters(in: .whitespacesAndNewlines), amountCents: Int64((dollars * 100).rounded()), category: category, date: date))
            }.disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || (Double(amount) ?? 0) < 0.01 || (Double(amount) ?? .infinity) > 1_000_000_000)
                .padding(.top, 12)
        }.presentationDetents([.fraction(0.75), .large])
    }
}


struct ManualTransactionDetail: View {
    let transaction: ManualTransaction
    let delete: (UUID) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var confirmDelete = false
    var body: some View {
        HandoffFormSheet(title: "") {
            VStack(spacing: 14) {
                Text(String(transaction.name.prefix(1))).font(Handoff.section).frame(width: 56, height: 56).handoffSurface(radius: 18)
                Text(transaction.name).font(Handoff.screenHeader)
                Text(transaction.date, format: .dateTime.month(.abbreviated).day().year()).font(Handoff.body).foregroundStyle(Handoff.muted)
                HandoffMoney(amount: -Double(transaction.amountCents) / 100, compact: true)
            }.frame(maxWidth: .infinity)
            VStack(spacing: 14) {
                HandoffDetailRow(title: "Category", value: transaction.category)
                HandoffDetailRow(title: "Source", value: "Manual entry")
            }.padding(16).handoffSurface().padding(.top, 16)
            Button("Delete transaction") { confirmDelete = true }.font(Handoff.body).foregroundStyle(Handoff.negative).padding(.vertical, 18)
        }.alert("Delete this transaction?", isPresented: $confirmDelete) { Button("Delete", role: .destructive) { delete(transaction.id) }; Button("Cancel", role: .cancel) {} } message: { Text("This cannot be undone.") }
    }
}
