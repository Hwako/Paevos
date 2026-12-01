import SwiftUI

// Components for the Activity tab (screens 09 to 14). Values from SPEC.md 4.34 to 4.46.
// Written without a compiler: expect small fixes. Uses P, pFont, OutfitWeight from PaevosTheme.swift.

// MARK: - Category colors (4.38)

enum BudgetCategory: String, CaseIterable, Identifiable, Codable {
    case groceries = "Groceries", dining = "Dining", shopping = "Shopping"
    case transport = "Transport", other = "Other", goals = "Goals and buffer"
    var id: String { rawValue }
    var color: Color {
        switch self {
        case .groceries: return Color(hex: 0x2F7A55)
        case .dining: return Color(hex: 0x7CC3A0)
        case .shopping: return Color(hex: 0xB7DE8A)
        case .transport: return Color(hex: 0x7FB2C4)
        case .other: return Color(hex: 0x9FB8AE)
        case .goals: return Color(hex: 0x7C9AB5)
        }
    }
}

// MARK: - Glass card surface (same as GoalCard, 4.31)

struct MintPremierGlassCard<Content: View>: View {
    var padding = EdgeInsets(top: 18, leading: 20, bottom: 16, trailing: 20)
    var hot = false
    var radius: CGFloat = 24
    @ViewBuilder var content: Content
    var body: some View {
        content
            .padding(padding)
            .background(RoundedRectangle(cornerRadius: radius, style: .continuous).fill(Color.white))
            .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous)
                .strokeBorder(hot ? P.forest : P.hairline, lineWidth: hot ? 1.5 : 1))
            .shadow(color: P.text.opacity(0.08), radius: 8, x: 0, y: 8) // Approximate the handoff's negative-spread shadow.
            .padding(.horizontal, 18)
    }
}

// MARK: - 4.34 Segmented switch

struct SegmentedSwitch: View {
    let options: [String]
    @Binding var selection: Int
    @Namespace private var pill
    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(options.enumerated()), id: \.offset) { i, name in
                Text(name)
                    .pFont(14, selection == i ? .medium : .regular, tracking: -0.01, color: selection == i ? P.text : P.text2)
                    .frame(maxWidth: .infinity).frame(height: 38)
                    .background {
                        if selection == i {
                            Capsule().fill(Color.white)
                                .shadow(color: P.text.opacity(0.12), radius: 3, x: 0, y: 3)
                                .matchedGeometryEffect(id: "pill", in: pill)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture { withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) { selection = i } }
            }
        }
        .padding(4)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(P.text.opacity(0.08)))
        .padding(.horizontal, 18).padding(.top, 16)
        .sensoryFeedback(.selection, trigger: selection)
    }
}

// MARK: - 4.35 Insights hero

struct HeroToggle: View {
    @Binding var isDaily: Bool
    var body: some View {
        HStack(spacing: 0) {
            ForEach([true, false], id: \.self) { daily in
                Text(daily ? "Daily" : "6 months")
                    .pFont(12.5, isDaily == daily ? .medium : .regular, color: isDaily == daily ? P.text : .white.opacity(0.75))
                    .padding(.horizontal, 11).frame(height: 26)
                    .background(isDaily == daily ? Capsule().fill(Color.white.opacity(0.95)) : nil)
                    .contentShape(Rectangle())
                    .onTapGesture { withAnimation(.easeOut(duration: 0.25)) { isDaily = daily } }
            }
        }
        .padding(3).background(Capsule().fill(Color.white.opacity(0.12)))
    }
}

struct DarkDailyChart: View {
    let days: [Double]            // Nov 1 to today
    let daysInMonth = 30
    let pace: Double              // 53.33
    var body: some View {
        Canvas { ctx, size in
            let h: CGFloat = 92, slot = (size.width - 4) / CGFloat(daysInMonth), bw = slot * 0.62
            let y = { (v: Double) in h - CGFloat(v / 190) * h }
            for i in 0..<daysInMonth {
                let x = CGFloat(i) * slot + (slot - bw) / 2
                if i < days.count {
                    let v = days[i]
                    let r = CGRect(x: x, y: y(v), width: bw, height: h - y(v))
                    ctx.fill(Path(roundedRect: r, cornerRadius: 2), with: .color(v > pace ? P.lime : P.lime.opacity(0.36)))
                } else {
                    ctx.fill(Path(roundedRect: CGRect(x: x, y: h - 2, width: bw, height: 2), cornerRadius: 1), with: .color(.white.opacity(0.18)))
                }
            }
            var line = Path(); line.move(to: CGPoint(x: 0, y: y(pace))); line.addLine(to: CGPoint(x: size.width, y: y(pace)))
            ctx.stroke(line, with: .color(P.gold), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
        }
        .frame(height: 114)
        // labels ("Even pace, $53 a day", "$164", "Nov 1", "Today", "Nov 30") are overlays, see SPEC 4.35
    }
}

struct HeroStat: View {
    let value: String, label: String
    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(value).pFont(20, .light, tracking: -0.03, color: .white)
            Text(label).pFont(12, color: .white.opacity(0.62))
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct ActivityHero<Chart: View>: View {
    @Binding var isDaily: Bool
    let spent: String, underPlan: String
    let stats: [(String, String)]
    var month = "November"
    @ViewBuilder var chart: Chart
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Spent in \(month)").pFont(14, color: .white.opacity(0.7))
                Spacer(); HeroToggle(isDaily: $isDaily)
            }
            HStack(alignment: .lastTextBaseline) {
                Text(spent).pFont(44, .extraLight, tracking: -0.045, color: .white)
                Spacer(); Text(underPlan).pFont(13.5, color: P.lime).padding(.bottom, 5)
            }.padding(.top, 6)
            chart.padding(.top, 14)
            Rectangle().fill(P.darkHairline).frame(height: 0.5).padding(.top, 16)
            HStack { ForEach(Array(stats.enumerated()), id: \.offset) { _, s in HeroStat(value: s.0, label: s.1) } }.padding(.top, 14)
        }
        .padding(.init(top: 22, leading: 22, bottom: 18, trailing: 22))
        .background(MintActivityHeroSurface())
        
        .padding(.horizontal, 18).padding(.top, 14)
    }
}

// MARK: - 4.36 to 4.39 Insights cards

struct SectionLabel: View {
    let title: String; var trailing: String? = nil; var top: CGFloat = 24
    var body: some View {
        HStack(alignment: .lastTextBaseline) {
            Text(title).pFont(18, .medium, tracking: -0.02)
            Spacer()
            if let t = trailing { Text(t).pFont(14, .medium, color: P.forest) }
        }.padding(.horizontal, 26).padding(.top, top)
    }
}

struct InsightBarRow: View {
    let label: String, value: String, fraction: CGFloat, color: Color
    var body: some View {
        HStack(spacing: 10) {
            Text(label).pFont(12.5, color: P.text2).frame(width: 84, alignment: .leading).lineLimit(1)
            GeometryReader { g in
                ZStack(alignment: .leading) {
                    Capsule().fill(P.text.opacity(0.08))
                    Capsule().fill(color).frame(width: g.size.width * fraction)
                }
            }.frame(height: 10)
            Text(value).pFont(13.5, .medium).frame(width: 74, alignment: .trailing).lineLimit(1)
        }.padding(.top, 9)
    }
}

struct InsightCard<Visual: View>: View {
    let title: String, text: String
    @ViewBuilder var visual: Visual
    var body: some View {
        MintPremierGlassCard {
            VStack(alignment: .leading, spacing: 0) {
                Text(title).pFont(16.5, .medium, tracking: -0.02)
                visual.padding(.top, 4)
                Text(text).pFont(13.5, color: P.text2).lineSpacing(3).padding(.top, 11)
            }.frame(maxWidth: .infinity, alignment: .leading)
        }.padding(.top, 10)
    }
}

struct WentRow: View {
    let category: BudgetCategory, spent: Int, usual: Int?, first: Bool
    var body: some View {
        let d = spent - (usual ?? spent)
        VStack(spacing: 0) {
            if !first { Rectangle().fill(P.hairline).frame(height: 0.5) }
            HStack(spacing: 12) {
                Circle().fill(category.color).frame(width: 10, height: 10)
                Text(category.rawValue).pFont(16, .medium)
                Spacer()
                if usual != nil {
                    Text("\(d > 0 ? "+" : d < 0 ? "−" : "")$\(abs(d)) vs usual").pFont(12.5, color: d > 0 ? P.goldText : P.positive)
                }
                Text("$\(spent)").pFont(16).frame(width: 48, alignment: .trailing)
            }.padding(.vertical, 12)
        }
    }
}

struct SeeAllFooter: View {
    let title: String
    var body: some View {
        VStack(spacing: 0) {
            Rectangle().fill(P.hairline).frame(height: 0.5)
            HStack(spacing: 8) {
                Text(title).pFont(14.5, .medium, color: P.forest)
                Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold)).foregroundStyle(P.forest)
            }.frame(maxWidth: .infinity).padding(.top, 13).padding(.bottom, 11)
        }
    }
}

// MARK: - 4.40 to 4.44 Budgets

struct Allocation: Identifiable {
    let category: BudgetCategory
    var budget: Int
    let spent: Int?
    var id: String { category.id }
}

@Observable final class BudgetsModel {
    var plan = 1600
    var rows: [Allocation] = [
        .init(category: .groceries, budget: 450, spent: 238), .init(category: .dining, budget: 300, spent: 126),
        .init(category: .shopping, budget: 250, spent: 112), .init(category: .transport, budget: 200, spent: 46),
        .init(category: .other, budget: 190, spent: 82), .init(category: .goals, budget: 210, spent: nil)]
    private var saved: [Allocation] = []
    private let storage: UserDefaults?
    private let storageKey = "mintPremier.v5.sampleBudgets.2026-11"

    init(storage: UserDefaults? = nil) {
        self.storage = storage
        if let values = storage?.dictionary(forKey: storageKey) as? [String: Int] {
            plan = max(0, values["plan"] ?? plan)
            for index in rows.indices {
                rows[index].budget = max(0, values[rows[index].category.rawValue] ?? rows[index].budget)
            }
        }
        saved = rows
        savedPlan = plan
    }
    var assigned: Int { rows.reduce(0) { $0 + $1.budget } }
    var unassigned: Int { plan - assigned }            // negative means over plan
    var isOver: Bool { unassigned < 0 }
    private var savedPlan = 1600
    var isDirty: Bool { rows.map(\.budget) != saved.map(\.budget) || plan != savedPlan }
    func original(for category: BudgetCategory) -> Int { saved.first { $0.category == category }?.budget ?? 0 }
    func set(_ c: BudgetCategory, to v: Int) { if let i = rows.firstIndex(where: { $0.category == c }) { rows[i].budget = max(0, (v / 10) * 10) } }
    func step(_ c: BudgetCategory, by d: Int) { if let r = rows.first(where: { $0.category == c }) { set(c, to: r.budget + d) } }
    func take(_ amount: Int, from c: BudgetCategory) { step(c, by: -amount) }
    func raisePlan() { plan = assigned }
    func undo() { rows = saved; plan = savedPlan }
    func save() {
        guard !isOver else { return }
        saved = rows
        savedPlan = plan
        // This target currently runs the design sample. Keep its persisted plan
        // separate from authenticated bank data until a budget repository exists.
        var values = Dictionary(uniqueKeysWithValues: rows.map { ($0.category.rawValue, $0.budget) })
        values["plan"] = plan
        storage?.set(values, forKey: storageKey)
    }
    /// Row with the most room, used for the suggested chip in the fix card.
    var suggestion: BudgetCategory? { rows.filter { $0.category != .goals }.max { ($0.budget - ($0.spent ?? 0)) < ($1.budget - ($1.spent ?? 0)) }?.category }
}

struct AllocationBar: View {
    let rows: [Allocation]; let plan: Int
    var body: some View {
        let total = max(rows.reduce(0) { $0 + $1.budget }, plan)
        GeometryReader { g in
            ZStack(alignment: .topLeading) {
                HStack(spacing: 3) {
                    ForEach(rows) { r in
                        RoundedRectangle(cornerRadius: 6).fill(r.category.color)
                            .frame(width: max(0, (g.size.width - 15) * CGFloat(r.budget) / CGFloat(max(total, 1))), height: 12)
                    }
                }
                if total > plan {
                    Rectangle().fill(Color.white).frame(width: 1.5, height: 20)
                        .offset(x: g.size.width * CGFloat(plan) / CGFloat(total), y: -4)
                }
            }
        }.frame(height: 12).animation(.snappy(duration: 0.25), value: rows.map(\.budget))
    }
}

struct BudgetsHero: View {
    let model: BudgetsModel
    var onEditPlan: () -> Void
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Monthly plan").pFont(14, color: .white.opacity(0.7)); Spacer()
                Button(action: onEditPlan) {
                    HStack(spacing: 6) { Image(systemName: "slider.horizontal.3").font(.system(size: 12)); Text("Edit plan").pFont(13, .medium, color: .white) }
                        .foregroundStyle(.white).padding(.horizontal, 13).frame(height: 30)
                        .overlay(Capsule().strokeBorder(P.gold.opacity(0.7), lineWidth: 1))
                }
            }
            Text("$\(model.plan.formatted())").pFont(46, .extraLight, tracking: -0.045, color: .white).padding(.top, 2)
            AllocationBar(rows: model.rows, plan: model.plan).padding(.top, 16)
            HStack(spacing: 8) {
                Circle().fill(model.isOver ? Color(hex: 0x7FB2C4) : P.lime).frame(width: 18, height: 18)
                    .overlay(Text(model.isOver ? "!" : "✓").font(.system(size: 11, weight: .bold)).foregroundStyle(P.forest))
                Text(model.isOver ? "$\(-model.unassigned) more than your plan. Take it from another row." : model.unassigned > 0 ? "$\(model.unassigned) is unassigned." : "Every dollar has a job. Nothing is unassigned.")
                    .pFont(13.5, color: model.isOver ? V10.peach : .white.opacity(0.85))
            }.padding(.top, 14)
        }
        .padding(.init(top: 22, leading: 24, bottom: 20, trailing: 24))
        .background(MintActivityHeroSurface())
        
        .padding(.horizontal, 18).padding(.top, 14)
        .animation(.easeOut(duration: 0.25), value: model.isOver)
    }
}

struct BudgetStepper: View {
    let value: Int; let hot: Bool
    var onMinus: () -> Void, onPlus: () -> Void, onTapValue: () -> Void
    var body: some View {
        HStack(spacing: 2) {
            glyph("−", onMinus)
            Text("$\(value.formatted())").pFont(16, .medium).frame(minWidth: 58).contentTransition(.numericText()).onTapGesture(perform: onTapValue)
            glyph("+", onPlus)
        }
        .padding(3)
        .background(Capsule().fill(hot ? P.gold.opacity(0.22) : P.text.opacity(0.07)))
        .animation(.snappy(duration: 0.35), value: value)
    }
    private func glyph(_ t: String, _ a: @escaping () -> Void) -> some View {
        Button(action: a) {
            Text(t).font(.custom(OutfitWeight.light.fontName, size: 19)).foregroundStyle(P.text)
                .frame(width: 32, height: 32).background(Circle().fill(Color.white).shadow(color: P.text.opacity(0.1), radius: 2, y: 2))
        }
    }
}

struct BudgetSlider: View {
    @Binding var value: Int
    let spent: Int?; let hot: Bool
    private let maxValue: CGFloat = 600
    var body: some View {
        GeometryReader { g in
            let w = g.size.width
            ZStack(alignment: .leading) {
                Capsule().fill(P.text.opacity(0.08)).frame(height: 8)
                Capsule().fill(hot ? P.gold.opacity(0.5) : P.text.opacity(0.18)).frame(width: w * min(CGFloat(value) / maxValue, 1), height: 8)
                if let s = spent { Capsule().fill(P.forest).frame(width: w * min(max(CGFloat(s) / maxValue, 0), 1), height: 8) }
                Circle().fill(Color.white).frame(width: 24, height: 24)
                    .overlay(Circle().strokeBorder(hot ? P.gold : P.forest, lineWidth: 1.5))
                    .shadow(color: P.text.opacity(0.12), radius: 2, y: 2)
                    .offset(x: w * min(CGFloat(value) / maxValue, 1) - 12)
                    .gesture(DragGesture(minimumDistance: 0, coordinateSpace: .named("budgetTrack")).onChanged { d in
                        let v = Int((d.location.x / max(w, 1) * maxValue / 10).rounded()) * 10
                        value = min(max(v, 0), Int(maxValue))
                    })
            }.frame(height: 8)
        }.coordinateSpace(name: "budgetTrack")
        .frame(height: 8).padding(.top, 16)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Budget")
        .accessibilityValue("$\(value)")
        .accessibilityAdjustableAction { direction in
            value = min(600, max(0, value + (direction == .increment ? 10 : -10)))
        }
    }
}

struct BudgetCard: View {
    let model: BudgetsModel; let allocation: Allocation; let original: Int
    var onTapValue: () -> Void
    var body: some View {
        let c = allocation.category, hot = allocation.budget != original
        MintPremierGlassCard(padding: .init(top: 16, leading: 18, bottom: 15, trailing: 18), hot: hot) {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    HStack(spacing: 10) { Circle().fill(c.color).frame(width: 10, height: 10); Text(c.rawValue).pFont(16.5, .medium, tracking: -0.02) }
                    Spacer()
                    BudgetStepper(value: allocation.budget, hot: hot,
                                  onMinus: { model.step(c, by: -10) }, onPlus: { model.step(c, by: 10) }, onTapValue: onTapValue)
                }
                BudgetSlider(value: Binding(get: { allocation.budget }, set: { model.set(c, to: $0) }), spent: allocation.spent, hot: hot)
                HStack {
                    Text(allocation.spent.map { $0 > allocation.budget ? "$\($0) spent, $\($0 - allocation.budget) over budget" : "$\($0) spent, $\(allocation.budget - $0) left" } ?? "Set aside before you spend").pFont(12.5, color: P.text2)
                    Spacer()
                    if hot { Text("\(allocation.budget > original ? "+" : "−")$\(abs(allocation.budget - original))").pFont(12.5, .medium, color: P.goldText) }
                }.padding(.top, 11)
            }
        }.padding(.top, 10).sensoryFeedback(.selection, trigger: allocation.budget)
    }
}

struct FixCard: View {
    let amount: Int; let suggestion: BudgetCategory
    var onTake: (BudgetCategory) -> Void, onRaise: () -> Void
    var body: some View {
        MintPremierGlassCard(padding: .init(top: 16, leading: 18, bottom: 16, trailing: 18)) {
            VStack(alignment: .leading, spacing: 10) {
                Text("Where should the $\(amount) come from?").pFont(15, .medium)
                FlowLayout(spacing: 8) {
                    ForEach([suggestion] + BudgetCategory.allCases.filter { $0 != suggestion && $0 != .dining }.prefix(2), id: \.self) { c in
                        chip("\(c.rawValue) −$\(amount)", filled: c == suggestion) { onTake(c) }
                    }
                    Button(action: onRaise) {
                        Text("Raise plan to $\((1600 + amount).formatted())").pFont(13.5, color: P.goldText).padding(.horizontal, 14).frame(height: 34)
                            .overlay(Capsule().strokeBorder(P.gold, lineWidth: 1))
                    }
                }
            }.frame(maxWidth: .infinity, alignment: .leading)
        }.padding(.top, 12)
    }
    private func chip(_ t: String, filled: Bool, _ a: @escaping () -> Void) -> some View {
        Button(action: a) {
            Text(t).pFont(13.5, filled ? .medium : .regular, color: filled ? .white : P.text).padding(.horizontal, 14).frame(height: 34)
                .background(filled ? Capsule().fill(P.forest) : nil).overlay(filled ? nil : Capsule().strokeBorder(P.hairline, lineWidth: 1))
        }
    }
}

struct AddCategoryButton: View {
    var body: some View {
        HStack(spacing: 10) { Image(systemName: "plus").font(.system(size: 16)); Text("Add a category").pFont(16, .medium, color: P.forest) }
            .foregroundStyle(P.forest).frame(maxWidth: .infinity).frame(height: 56)
            .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).strokeBorder(P.text.opacity(0.2), lineWidth: 1.5))
            .padding(.horizontal, 18).padding(.top, 12)
    }
}

struct BudgetActionBar: View {
    var canSave: Bool; var onUndo: () -> Void, onSave: () -> Void
    var body: some View {
        HStack(spacing: 10) {
            Button(action: onUndo) { Text("Undo").pFont(16, .medium).frame(width: 110, height: 52).overlay(Capsule().strokeBorder(P.hairline, lineWidth: 1)) }
            Button(action: onSave) {
                Text("Save changes").pFont(16, .medium, color: .white).frame(maxWidth: .infinity).frame(height: 52)
                    .background(Capsule().fill(P.forest)).overlay(Capsule().strokeBorder(P.gold.opacity(0.5), lineWidth: 0.5))
            }.disabled(!canSave).opacity(canSave ? 1 : 0.4)
        }
        .padding(10).background(RoundedRectangle(cornerRadius: 34, style: .continuous).fill(Color.white.opacity(0.86)))
        .overlay(RoundedRectangle(cornerRadius: 34, style: .continuous).strokeBorder(P.text.opacity(0.14), lineWidth: 0.5))
        .shadow(color: P.text.opacity(0.5), radius: 15, y: 18)
        .padding(.horizontal, 18).padding(.bottom, 30)
    }
}

// MARK: - 4.45, 4.46 Transactions list

struct SearchWithFilter: View {
    var body: some View {
        HStack(spacing: 10) {
            HStack(spacing: 10) { Image(systemName: "magnifyingglass").font(.system(size: 15)).foregroundStyle(P.placeholder); Text("Search merchants").pFont(15, color: P.placeholder); Spacer() }
                .padding(.horizontal, 16).frame(height: 46)
                .background(Capsule().fill(Color.white.opacity(0.7))).overlay(Capsule().strokeBorder(P.hairline, lineWidth: 1))
            Image(systemName: "slider.horizontal.3").font(.system(size: 17)).frame(width: 46, height: 46)
                .background(Circle().fill(Color.white.opacity(0.7))).overlay(Circle().strokeBorder(P.hairline, lineWidth: 1))
        }.padding(.horizontal, 18).padding(.top, 14)
    }
}

struct DayCard<Rows: View>: View {
    let day: String, total: String
    @ViewBuilder var rows: Rows
    var body: some View {
        MintPremierGlassCard(padding: .init(top: 14, leading: 20, bottom: 4, trailing: 20)) {
            VStack(spacing: 4) {
                HStack { Text(day).pFont(15, .medium); Spacer(); Text(total).pFont(13.5, color: P.text2) }
                rows
            }
        }.padding(.top, 12)
    }
}
