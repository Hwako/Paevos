import SwiftUI

private enum PremiumStyle {
    static let surface = Color.primary.opacity(0.055)
    static let forest = Color(hex: 0x10251B)
    static let forestBorder = Color(hex: 0x284134)
    static let rule = Color.primary.opacity(0.10)
    static let muted = Color.secondary
    static let radius: CGFloat = 18
    static let margin: CGFloat = 20
    static let title = Font.system(size: 30, weight: .bold)
    static let section = Font.system(size: 12, weight: .semibold)
}

private struct PremiumGoal: Identifiable, Codable {
    var id = UUID()
    var name: String
    var target: Double
    var saved: Double
}
private struct PremiumBudget: Identifiable, Codable {
    var id = UUID()
    var name: String
    var amount: Double
}

struct PremiumExperience: View {
    @Environment(\.colorScheme) private var scheme
    @AppStorage("premiumGoals") private var goalsJSON = "[]"
    @AppStorage("premiumBudgets") private var budgetsJSON = "[]"
    @AppStorage("premiumAppearance") private var appearance = "dark"
    @StateObject private var cloud = PaevosCloudStore()
    @State private var tab = 0
    @State private var sheet: PremiumSheet?
    @State private var selectedGoal: PremiumGoal?
    @State private var selectedBudget: PremiumBudget?
    private var goals: [PremiumGoal] { cloud.userID == nil ? decode(goalsJSON) : cloud.goals.map { PremiumGoal(id: $0.id, name: $0.name, target: Double($0.targetCents) / 100, saved: Double($0.savedCents) / 100) } }
    private var budgets: [PremiumBudget] { cloud.userID == nil ? decode(budgetsJSON) : cloud.budgets.map { PremiumBudget(id: $0.id, name: $0.name, amount: Double($0.monthlyLimitCents) / 100) } }
    private func decode<T: Decodable>(_ value: String) -> [T] { (try? JSONDecoder().decode([T].self, from: Data(value.utf8))) ?? [] }
    private func encode<T: Encodable>(_ value: [T]) -> String { String(data: (try? JSONEncoder().encode(value)) ?? Data("[]".utf8), encoding: .utf8) ?? "[]" }
    private var preferredScheme: ColorScheme? { appearance == "dark" ? .dark : appearance == "light" ? .light : nil }

    var body: some View {
        ZStack(alignment: .bottom) {
            (scheme == .dark ? Color.black : Color(white: 0.97)).ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if tab != 4 { header }
                    switch tab {
                    case 0: home
                    case 1: activity
                    case 2: budget
                    case 3: goalsPage
                    default: ask
                    }
                }.padding(.horizontal, PremiumStyle.margin).padding(.top, 12).padding(.bottom, 120)
            }
            navigation
        }
        .preferredColorScheme(preferredScheme)
        .tint(.primary)
        .task { await cloud.restore() }
        .sheet(item: $sheet) { selected in
            switch selected {
            case .settings: settings
            case .account: accountSheet
            case .afford: affordSheet.presentationDetents([.fraction(0.75), .large]).presentationDragIndicator(.visible)
            case .goal: goalEditor
            case .budget: budgetEditor
            case .signin: CloudSignInView(cloud: cloud)
            case .goalDetail:
                if let goal = selectedGoal { GoalDetailSheet(goal: goal, cloud: cloud, onSave: saveGoal, onDelete: deleteGoal).presentationDetents([.fraction(0.78), .large]).presentationDragIndicator(.visible) }
            case .budgetDetail:
                if let budget = selectedBudget { BudgetDetailSheet(budget: budget, cloud: cloud, onSave: saveBudget).presentationDetents([.fraction(0.65), .large]).presentationDragIndicator(.visible) }
            }
        }
    }
    private var header: some View {
        HStack {
            Text(["Home", "Activity", "Budget", "Goals", "Ask"][tab]).font(.system(size: 20, weight: .semibold))
            Spacer()
            if tab == 0 { Button { sheet = .settings } label: { Image(systemName: "gearshape").font(.system(size: 20)).frame(width: 44, height: 44).background(PremiumStyle.surface, in: Circle()) }.accessibilityLabel("Settings") }
        }
    }
    private var home: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(spacing: 9) {
                section("TOTAL CASH · ACCOUNTS")
                Text("—").font(.system(size: 58, weight: .light)).accessibilityLabel("No accounts connected")
                Text("Connect an account to see your balance").font(.caption).foregroundStyle(.secondary)
            }.frame(maxWidth: .infinity).padding(.top, 24).padding(.bottom, 38)
            HStack { section("ACCOUNTS"); Spacer() }.padding(.bottom, 14)
            Button { sheet = .account } label: {
                HStack(spacing: 14) { Image(systemName: "building.columns").font(.title3); VStack(alignment: .leading, spacing: 5) { Text("Connect an account").font(.headline); Text("See your balances together").font(.caption).foregroundStyle(.secondary) }; Spacer(); Image(systemName: "chevron.right").font(.caption) }
                    .padding(18).frame(maxWidth: .infinity, alignment: .leading).background(PremiumStyle.surface, in: RoundedRectangle(cornerRadius: PremiumStyle.radius))
            }.buttonStyle(.plain)
            Button { sheet = .afford } label: {
                HStack(spacing: 14) { Image(systemName: "dollarsign.circle").font(.title2).foregroundStyle(Color(hex: 0xB8D1BF)); VStack(alignment: .leading, spacing: 4) { Text("Afford it").font(.headline); Text("Check before you buy").font(.caption).foregroundStyle(.white.opacity(0.65)) }; Spacer(); Text("Check").font(.caption.weight(.semibold)).foregroundStyle(Color(hex: 0x17291E)).padding(.horizontal, 16).padding(.vertical, 9).background(Color(hex: 0xC7D8CA), in: Capsule()) }
                    .foregroundStyle(.white).padding(16).background(PremiumStyle.forest, in: RoundedRectangle(cornerRadius: PremiumStyle.radius))
            }.buttonStyle(.plain).padding(.top, 22)
            HStack { section("UPCOMING BILLS"); Spacer() }.padding(.top, 30).padding(.bottom, 14)
            Text("Your upcoming bills will appear here.").font(.subheadline).foregroundStyle(.secondary)
        }
    }
    private var activity: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 8) {
                section("SPENT SO FAR")
                Text("—").font(.system(size: 48, weight: .light))
                Text("Everyday purchases only").font(.caption).foregroundStyle(.secondary)
                Text("Connect an account to see your spending.").font(.subheadline).foregroundStyle(.secondary).padding(.top, 20)
            }.frame(maxWidth: .infinity, alignment: .leading).padding(20).background(PremiumStyle.surface, in: RoundedRectangle(cornerRadius: 22))
            HStack { Text("Where it went").font(.headline); Spacer(); Text("0 categories").font(.caption).foregroundStyle(.secondary) }
            Text("Your spending categories will appear here.").font(.subheadline).foregroundStyle(.secondary)
            HStack { Text("Top places").font(.headline); Spacer(); Text("by amount").font(.caption).foregroundStyle(.secondary) }
            Text("Your most visited places will appear here.").font(.subheadline).foregroundStyle(.secondary)
            HStack { Text("Transactions").font(.headline); Spacer() }
            Text("Your transactions will appear here when you connect an account.").font(.subheadline).foregroundStyle(.secondary)
        }
    }
    private var budget: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 9) {
                HStack { section("LEFT TO SPEND"); Spacer(); Text("This month").font(.caption).foregroundStyle(.secondary) }
                Text("—").font(.system(size: 48, weight: .light))
                Text("Connect an account to see what’s left.").font(.subheadline).foregroundStyle(.secondary)
            }.frame(maxWidth: .infinity, alignment: .leading).padding(20).background(PremiumStyle.surface, in: RoundedRectangle(cornerRadius: 22))
            HStack { Text("Categories").font(.headline); Spacer(); Text("\(budgets.count) categories").font(.caption).foregroundStyle(.secondary) }
            if budgets.isEmpty { Text("Add a category to start your budget.").font(.subheadline).foregroundStyle(.secondary) }
            ForEach(budgets) { item in
                Button { selectedBudget = item; cloud.message = nil; sheet = .budgetDetail } label: { HStack(alignment: .top, spacing: 14) {
                    categoryMark(item.name).foregroundStyle(.secondary).frame(width: 28)
                    VStack(alignment: .leading, spacing: 9) {
                        HStack { Text(item.name).font(.headline); Spacer(); Text(item.amount, format: .currency(code: "USD")).font(.subheadline).monospacedDigit() }
                        Capsule().fill(PremiumStyle.rule).frame(height: 5)
                        Text("Monthly limit").font(.caption).foregroundStyle(.secondary)
                    }
                }.padding(16).background(PremiumStyle.surface, in: RoundedRectangle(cornerRadius: 18)) }.buttonStyle(.plain)
            }
            Button("+ Add category") { sheet = .budget }.font(.subheadline.weight(.medium)).foregroundStyle(.primary)
            Text("Bills are tracked separately from your budget.").font(.caption).foregroundStyle(.secondary)
        }
    }
    private func categoryMark(_ name: String) -> some View {
        let symbols = ["groceries": "basket", "dining & coffee": "fork.knife", "transport": "tram", "shopping": "bag", "entertainment": "play.rectangle", "health": "cross.case", "personal care": "person.crop.circle", "other": "ellipsis"]
        let key = name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return Group {
            if let symbol = symbols[key] { Image(systemName: symbol).font(.system(size: 17)) }
            else { Text(name.split(separator: " ").prefix(2).compactMap(\.first).map(String.init).joined().uppercased()).font(.caption.weight(.semibold)) }
        }
    }
    private var goalsPage: some View {
        let saved = goals.reduce(0) { $0 + $1.saved }
        let target = goals.reduce(0) { $0 + $1.target }
        return VStack(alignment: .leading, spacing: 20) {
            ZStack {
                Circle().trim(from: 0, to: 0.84).stroke(PremiumStyle.rule, style: StrokeStyle(lineWidth: 12, lineCap: .round)).rotationEffect(.degrees(120))
                if target > 0 { Circle().trim(from: 0, to: min(saved / target, 1) * 0.84).stroke(Color.primary, style: StrokeStyle(lineWidth: 12, lineCap: .round)).rotationEffect(.degrees(120)) }
                VStack(spacing: 5) { Text("Saved").font(.caption).foregroundStyle(.secondary); Text(saved, format: .currency(code: "USD")).font(.system(size: 32, weight: .light)).monospacedDigit(); Text("\(max(0, target - saved).formatted(.currency(code: "USD"))) to go").font(.caption).foregroundStyle(.secondary) }
            }.frame(width: 210, height: 210).frame(maxWidth: .infinity).padding(.vertical, 16)
            HStack { Text("Saving").font(.headline); Spacer(); Text(saved, format: .currency(code: "USD")).font(.subheadline).foregroundStyle(.secondary) }
            ForEach(goals) { goal in
                Button { selectedGoal = goal; cloud.message = nil; sheet = .goalDetail } label: { HStack(alignment: .top, spacing: 14) {
                    Image(systemName: "circle.inset.filled").foregroundStyle(.secondary).padding(.top, 4)
                    VStack(alignment: .leading, spacing: 10) {
                        HStack { Text(goal.name).font(.headline); Spacer(); Text(goal.saved, format: .currency(code: "USD")) }
                        ProgressView(value: min(goal.saved, goal.target), total: max(goal.target, 1)).tint(.primary)
                        Text("Target \(goal.target.formatted(.currency(code: "USD")))").font(.caption).foregroundStyle(.secondary)
                    }
                }.padding(.vertical, 8) }.buttonStyle(.plain)
            }
            Button("+ Add a goal") { sheet = .goal }.font(.subheadline).foregroundStyle(.secondary)
            Divider().padding(.vertical, 6)
            HStack { Text("Paying down").font(.headline); Spacer(); Text("—").foregroundStyle(.secondary) }
            Text("Your payoffs will appear here.").font(.subheadline).foregroundStyle(.secondary)
        }
    }
    private var ask: some View {
        VStack(alignment: .leading, spacing: 0) {
            Label("Ask about your money", systemImage: "circle.grid.2x1").font(.caption.weight(.medium)).padding(.horizontal, 13).padding(.vertical, 9).background(PremiumStyle.surface, in: Capsule())
            Text("What’s on\nyour mind?").font(.system(size: 37, weight: .bold)).tracking(-1.5).padding(.top, 36)
            Text("Your money, a little clearer.").font(.subheadline).foregroundStyle(.secondary).padding(.top, 10)
            section("A LOOK AT YOUR MONEY").padding(.top, 34)
            HStack(alignment: .top, spacing: 12) {
                askStat("—", "Spent this month"); askStat("—", "Bills ahead"); askStat("—", "Goal progress")
            }.padding(.top, 14)
            section("ASK ABOUT").padding(.top, 28)
            Text("Connect your accounts to ask about your money.").font(.subheadline).foregroundStyle(.secondary).padding(.top, 14)
        }
    }
    private func askStat(_ value: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 7) { Text(value).font(.system(size: 24)); Text(label).font(.caption2).foregroundStyle(.secondary); Rectangle().fill(PremiumStyle.rule).frame(height: 1).padding(.top, 8) }.frame(maxWidth: .infinity, alignment: .leading)
    }
    private var navigation: some View {
        HStack(spacing: 8) {
            HStack(spacing: 0) { navButton("Home", "house", 0); navButton("Activity", "chart.bar", 1); navButton("Budget", "slider.horizontal.3", 2); navButton("Goals", "target", 3) }
                .padding(5).background(.regularMaterial, in: Capsule())
            Button { tab = 4 } label: { VStack(spacing: 2) { Image(systemName: "circle.grid.2x1.fill").font(.system(size: 18)); Text("Ask").font(.system(size: 9, weight: .semibold)) }.foregroundStyle(scheme == .dark ? Color.black : Color.white).frame(width: 54, height: 54).background(scheme == .dark ? Color.white : Color.black, in: Circle()) }.accessibilityLabel("Ask")
        }.padding(.horizontal, 12).padding(.bottom, 8)
    }
    private func navButton(_ title: String, _ icon: String, _ value: Int) -> some View {
        Button { tab = value } label: { VStack(spacing: 4) { Image(systemName: icon).font(.system(size: 17, weight: .medium)); Text(title).font(.system(size: 9, weight: .medium)) }.frame(maxWidth: .infinity).frame(height: 46).background(tab == value ? Color.primary.opacity(0.12) : .clear, in: Capsule()) }.accessibilityLabel(title)
    }
    private func section(_ text: String) -> some View { Text(text).font(PremiumStyle.section).tracking(1.3).foregroundStyle(PremiumStyle.muted) }
    private func empty(_ title: String, _ subtitle: String, _ icon: String) -> some View { VStack(alignment: .leading, spacing: 10) { Image(systemName: icon).font(.title2); Text(title).font(.headline); Text(subtitle).font(.subheadline).foregroundStyle(PremiumStyle.muted) }.frame(maxWidth: .infinity, alignment: .leading).padding(20).background(PremiumStyle.surface, in: RoundedRectangle(cornerRadius: PremiumStyle.radius)) }
    private var settings: some View { NavigationStack { Form { Section("Appearance") { Picker("Theme", selection: $appearance) { Text("Match system").tag("system"); Text("Light").tag("light"); Text("Dark").tag("dark") } }; Section("Account") { if cloud.userID == nil { Button("Sign in or create account") { sheet = .signin } } else { Text("Signed in"); Button("Sign out") { Task { await cloud.signOut() } } }; if let message = cloud.message { Text(message).foregroundStyle(.secondary) }; Text("Bank connection and subscription are not yet available.").foregroundStyle(.secondary) } }.navigationTitle("Settings").navigationBarTitleDisplayMode(.inline).toolbar { Button("Done") { sheet = nil } } }.preferredColorScheme(preferredScheme) }
    private var accountSheet: some View { NavigationStack { VStack(spacing: 14) { Image(systemName: "building.columns").font(.largeTitle); Text("Connect your accounts").font(.title2.bold()); Text("Bank connection is not available yet.").foregroundStyle(.secondary) }.padding().navigationTitle("Accounts").navigationBarTitleDisplayMode(.inline).toolbar { Button("Done") { sheet = nil } } }.preferredColorScheme(preferredScheme) }
    private var affordSheet: some View { NavigationStack { VStack(alignment: .leading, spacing: 16) { Text("Before you buy").foregroundStyle(.secondary); Text("Make room for it.").font(PremiumStyle.title); Text("Add an account to calculate what would be left after a purchase.").foregroundStyle(.secondary); Spacer() }.padding().navigationTitle("Afford it").navigationBarTitleDisplayMode(.inline).toolbar { Button("Done") { sheet = nil } } }.preferredColorScheme(preferredScheme) }
    private func saveGoal(_ updated: PremiumGoal) {
        if cloud.userID == nil { var items = goals; if let index = items.firstIndex(where: { $0.id == updated.id }) { items[index] = updated; goalsJSON = encode(items); selectedGoal = updated } }
        else { Task { do { try await cloud.updateGoal(id: updated.id, name: updated.name, target: Int64((updated.target * 100).rounded()), saved: Int64((updated.saved * 100).rounded())); selectedGoal = updated } catch { cloud.message = error.localizedDescription } } }
    }
    private func deleteGoal(_ goal: PremiumGoal) {
        if cloud.userID == nil { goalsJSON = encode(goals.filter { $0.id != goal.id }); sheet = nil }
        else { Task { do { try await cloud.deleteGoal(id: goal.id); sheet = nil } catch { cloud.message = error.localizedDescription } } }
    }
    private func saveBudget(_ updated: PremiumBudget) {
        if cloud.userID == nil { var items = budgets; if let index = items.firstIndex(where: { $0.id == updated.id }) { items[index] = updated; budgetsJSON = encode(items); sheet = nil } }
        else { Task { do { try await cloud.updateBudget(id: updated.id, cents: Int64((updated.amount * 100).rounded())); sheet = nil } catch { cloud.message = error.localizedDescription } } }
    }
    private var goalEditor: some View { PremiumAmountEditor(cloud: cloud, title: "New goal", nameLabel: "What are you saving for?", amountLabel: "Target amount") { name, amount in if cloud.userID == nil { var items = goals; items.append(PremiumGoal(name: name, target: amount, saved: 0)); goalsJSON = encode(items); sheet = nil } else { Task { do { try await cloud.addGoal(name: name, cents: Int64((amount * 100).rounded())); sheet = nil } catch { cloud.message = error.localizedDescription } } } } }
    private var budgetEditor: some View {
        CategoryPickerSheet(existing: Set(budgets.map { $0.name.lowercased() }), cloud: cloud) { name, amount in
            if cloud.userID == nil { var items = budgets; items.append(PremiumBudget(name: name, amount: amount)); budgetsJSON = encode(items); sheet = nil }
            else { Task { do { try await cloud.addBudget(name: name, cents: Int64((amount * 100).rounded())); sheet = nil } catch { cloud.message = error.localizedDescription } } }
        }
    }
}

private enum PremiumSheet: String, Identifiable { case settings, account, afford, goal, budget, signin, goalDetail, budgetDetail; var id: String { rawValue } }
private struct PremiumAmountEditor: View {
    @ObservedObject var cloud: PaevosCloudStore
    let title: String
    let nameLabel: String
    let amountLabel: String
    let save: (String, Double) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var amount = ""
    var body: some View {
        NavigationStack { Form { TextField(nameLabel, text: $name); TextField(amountLabel, text: $amount).keyboardType(.decimalPad); if let message = cloud.message { Text(message).foregroundStyle(.secondary) } }.navigationTitle(title).navigationBarTitleDisplayMode(.inline).toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }; ToolbarItem(placement: .confirmationAction) { Button("Save") { if let value = Double(amount), value > 0 { save(name.trimmingCharacters(in: .whitespaces), value) } }.disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || (Double(amount) ?? 0) <= 0 || (Double(amount) ?? .infinity) > 1_000_000_000 || cloud.isBusy) } } }
    }
}

private struct GoalDetailSheet: View {
    let goal: PremiumGoal
    @ObservedObject var cloud: PaevosCloudStore
    let onSave: (PremiumGoal) -> Void
    let onDelete: (PremiumGoal) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var amount = ""
    @State private var edit = false
    @State private var confirmDelete = false
    @State private var name = ""
    @State private var target = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    Image(systemName: "target").font(.title).foregroundStyle(.secondary)
                    Text(goal.name).font(.headline)
                    Text(goal.saved, format: .currency(code: "USD")).font(.system(size: 38, weight: .light)).monospacedDigit()
                    ProgressView(value: min(goal.saved, goal.target), total: max(goal.target, 1)).tint(.primary)
                    HStack { Text("\(Int(min(goal.saved / max(goal.target, 1), 1) * 100))% saved"); Spacer(); Text("Target \(goal.target.formatted(.currency(code: "USD")))") }.font(.caption).foregroundStyle(.secondary)
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Add money to this goal").font(.caption).foregroundStyle(.secondary)
                        HStack {
                            TextField("Amount", text: $amount).keyboardType(.decimalPad).padding(12).background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
                            Button("Add") { if let value = Double(amount), value > 0, value <= 1_000_000_000 { var next = goal; next.saved += value; onSave(next); amount = "" } }.buttonStyle(.borderedProminent).disabled((Double(amount) ?? 0) <= 0 || (Double(amount) ?? .infinity) > 1_000_000_000)
                        }
                    }.padding(.top, 12)
                    HStack { Text("Still to save"); Spacer(); Text(max(goal.target - goal.saved, 0), format: .currency(code: "USD")) }.font(.subheadline).padding(.vertical, 12)
                    Divider()
                    HStack { Button("Edit goal") { name = goal.name; target = String(goal.target); edit = true }; Spacer(); Button("Delete goal", role: .destructive) { confirmDelete = true } }.font(.subheadline)
                    if let message = cloud.message { Text(message).font(.caption).foregroundStyle(.secondary) }
                }.padding(22)
            }.toolbar { Button("Done") { dismiss() } }
            .alert("Delete this goal?", isPresented: $confirmDelete) { Button("Delete", role: .destructive) { onDelete(goal) }; Button("Cancel", role: .cancel) {} } message: { Text("This cannot be undone.") }
            .sheet(isPresented: $edit) {
                NavigationStack { Form { TextField("Goal name", text: $name); TextField("Target", text: $target).keyboardType(.decimalPad) }.navigationTitle("Edit goal").toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { edit = false } }; ToolbarItem(placement: .confirmationAction) { Button("Save") { if let value = Double(target), value > 0, value <= 1_000_000_000 { var next = goal; next.name = name.trimmingCharacters(in: .whitespacesAndNewlines); next.target = value; onSave(next); edit = false } }.disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || (Double(target) ?? 0) <= 0 || (Double(target) ?? .infinity) > 1_000_000_000) } } }
            }
        }
    }
}

private struct BudgetDetailSheet: View {
    let budget: PremiumBudget
    @ObservedObject var cloud: PaevosCloudStore
    let onSave: (PremiumBudget) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var amount = ""
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                Text("MONTHLY BUDGET").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                Text(budget.name).font(.title.bold())
                Text("YOUR LIMIT").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                HStack {
                    Button("−") { adjust(-25) }.frame(width: 44, height: 44).background(Color.primary.opacity(0.06), in: Circle())
                    TextField("Limit", text: $amount).keyboardType(.decimalPad).font(.title).multilineTextAlignment(.center)
                    Button("+") { adjust(25) }.frame(width: 44, height: 44).background(Color.primary.opacity(0.06), in: Circle())
                }
                Text("Tap the amount to enter it exactly · adjust by $25").font(.caption).foregroundStyle(.secondary)
                Spacer()
                if let message = cloud.message { Text(message).font(.caption).foregroundStyle(.secondary) }
                Button("Save limit") { if let value = Double(amount), value >= 0, value <= 1_000_000_000 { var next = budget; next.amount = value; onSave(next) } }.buttonStyle(.borderedProminent).frame(maxWidth: .infinity).disabled((Double(amount) ?? -1) < 0 || (Double(amount) ?? .infinity) > 1_000_000_000)
            }.padding(22).onAppear { amount = String(format: "%.2f", budget.amount) }.toolbar { Button("Done") { dismiss() } }
        }
    }
    private func adjust(_ value: Double) { amount = String(format: "%.2f", min(1_000_000_000, max(0, (Double(amount) ?? 0) + value))) }
}

private struct CategoryPickerSheet: View {
    let existing: Set<String>
    @ObservedObject var cloud: PaevosCloudStore
    let save: (String, Double) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var limit = ""
    private let categories: [(String, String)] = [
        ("Groceries", "basket"), ("Dining & coffee", "fork.knife"), ("Transport", "tram"),
        ("Shopping", "bag"), ("Entertainment", "play.rectangle"), ("Health", "cross.case"),
        ("Personal care", "person.crop.circle"), ("Other", "ellipsis")
    ]
    var body: some View {
        NavigationStack {
            Form {
                Section("Choose a category") {
                    ForEach(categories.filter { !existing.contains($0.0.lowercased()) }, id: \.0) { category in
                        Button { name = category.0 } label: {
                            HStack { Image(systemName: category.1).frame(width: 28); Text(category.0); Spacer(); if name == category.0 { Image(systemName: "checkmark") } }.foregroundStyle(.primary)
                        }
                    }
                }
                Section("Or create your own") { TextField("Category name", text: $name); TextField("Monthly limit", text: $limit).keyboardType(.decimalPad) }
                if let message = cloud.message { Section { Text(message).foregroundStyle(.secondary) } }
            }.navigationTitle("Add category").navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Add") { if let value = Double(limit) { save(name.trimmingCharacters(in: .whitespacesAndNewlines), value) } }
                            .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || existing.contains(name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()) || (Double(limit) ?? -1) < 0 || (Double(limit) ?? .infinity) > 1_000_000_000 || cloud.isBusy)
                    }
                }
        }
    }
}
