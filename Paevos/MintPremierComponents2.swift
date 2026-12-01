import SwiftUI

// Components for screens 11 to 36. Same rules as PaevosComponents.swift: every text uses .pFont, every color is a P token.
// Written without a Swift compiler. Fix compile errors only, do not restyle. Values come from SPEC.md section 4.16 onward.

extension P {
    static let destructive = Color(hex: 0xA8412C)
    static let underPace = Color(hex: 0x8FBF9F)       // bars and dots that are under the even pace
    static let pastBar = Color(hex: 0x0F2F2A, opacity: 0.16)
}

private func lbl(_ s: String, _ size: CGFloat, _ w: OutfitWeight = .regular, _ c: Color) -> Text {
    Text(s).font(.custom(w.fontName, size: size)).foregroundColor(c)
}

// MARK: - 4.16 Tab header (under the logo bar on Ask and Goals)

struct TabHeader: View {
    let title: String
    var sub: String? = nil
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title).pFont(38, .extraLight, tracking: -0.035).padding(.top, 14)
            if let sub { Text(sub).pFont(13, .regular, color: P.text2).padding(.top, 6) }
        }
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - 4.17 Progress row (goals) and budget row

struct ProgressRow: View {
    let name: String
    let amount: String          // "$2,490" (the " of $5,000" part goes in ofText)
    var ofText: String? = nil
    let fraction: Double        // 0...1
    let caption: String
    var first = false
    var body: some View {
        VStack(spacing: 0) {
            if !first { Rectangle().fill(P.hairline).frame(height: 0.5) }
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline) {
                    Text(name).pFont(16, .medium)
                    Spacer()
                    HStack(spacing: 0) {
                        Text(amount).pFont(15)
                        if let ofText { Text(" " + ofText).pFont(15, color: P.text2) }
                    }
                }
                Capsule().fill(P.track).frame(height: 5).padding(.top, 9)
                    .overlay(alignment: .leading) {
                        GeometryReader { g in Capsule().fill(P.forest).frame(width: g.size.width * fraction) }
                            .frame(height: 5).padding(.top, 9)
                    }
                Text(caption).pFont(12.5, color: P.text2).padding(.top, 7)
            }
            .padding(.vertical, 14)
        }
    }
}

// MARK: - 4.18 Radio row

struct RadioRow: View {
    let title: String
    let sub: String
    let selected: Bool
    var first = false
    var body: some View {
        VStack(spacing: 0) {
            if !first { Rectangle().fill(P.hairline).frame(height: 0.5) }
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).pFont(16, selected ? .medium : .regular)
                    Text(sub).pFont(12.5, color: P.text2)
                }
                Spacer()
                ZStack {
                    if selected {
                        Circle().fill(P.forest)
                        Circle().fill(.white).frame(width: 10, height: 10)
                    } else {
                        Circle().strokeBorder(P.hairline, lineWidth: 1.5)
                    }
                }.frame(width: 24, height: 24)
            }
            .padding(.vertical, 15)
        }
    }
}

// MARK: - 4.19 Filter chip

struct FilterChip: View {
    let title: String
    let selected: Bool
    var body: some View {
        Text(title)
            .pFont(14, selected ? .medium : .regular, color: selected ? .white : P.text)
            .padding(.horizontal, 15).frame(height: 34)
            .background(Capsule().fill(selected ? P.forest : .clear))
            .overlay(Capsule().strokeBorder(selected ? .clear : P.hairline, lineWidth: 1))
    }
}

/// Wraps chips to the next line with 8 pt gaps.
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let w = proposal.width ?? 342
        var x: CGFloat = 0, y: CGFloat = 0, rowH: CGFloat = 0
        for s in subviews {
            let sz = s.sizeThatFits(.unspecified)
            if x + sz.width > w { x = 0; y += rowH + spacing; rowH = 0 }
            x += sz.width + spacing; rowH = max(rowH, sz.height)
        }
        return CGSize(width: w, height: y + rowH)
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, rowH: CGFloat = 0
        for s in subviews {
            let sz = s.sizeThatFits(.unspecified)
            if x + sz.width > bounds.maxX { x = bounds.minX; y += rowH + spacing; rowH = 0 }
            s.place(at: CGPoint(x: x, y: y), proposal: .unspecified)
            x += sz.width + spacing; rowH = max(rowH, sz.height)
        }
    }
}

// MARK: - 4.20 Text tabs (Spending / Balance / Plan, Categories / Merchants / Recurring)

struct TextTabs: View {
    let items: [String]
    @Binding var selection: String
    var body: some View {
        HStack(spacing: 22) {
            ForEach(items, id: \.self) { t in
                Text(t).pFont(14.5, t == selection ? .medium : .regular, color: t == selection ? P.text : P.text2)
                    .padding(.bottom, 6)
                    .overlay(alignment: .bottom) { if t == selection { Rectangle().fill(P.forest).frame(height: 2) } }
                    .onTapGesture { selection = t }
            }
            Spacer()
        }
    }
}

// MARK: - 4.23 Keypad

struct Keypad: View {
    var onKey: (String) -> Void      // "0"..."9", ".", "del"
    private let keys = ["1","2","3","4","5","6","7","8","9",".","0","del"]
    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 3), spacing: 0) {
            ForEach(keys, id: \.self) { k in
                Button { onKey(k) } label: {
                    Group {
                        if k == "del" { Image(systemName: "delete.left").font(.system(size: 22, weight: .light)).foregroundStyle(P.text) }
                        else { Text(k).pFont(28, .light, tracking: -0.02) }
                    }.frame(maxWidth: .infinity).frame(height: 56)
                }.buttonStyle(.plain)
            }
        }
    }
}

// MARK: - 4.25 Destructive

struct DestructiveButton: View {
    let title: String
    var body: some View {
        Text(title).pFont(16, .medium, color: .white)
            .frame(maxWidth: .infinity).frame(height: 52)
            .background(Capsule().fill(P.destructive))
    }
}

// MARK: - 4.26 Composer pill (Ask screens). Sits 108 pt above the bottom edge, 18 pt side margins.

struct ComposerPill: View {
    let placeholder: String
    var body: some View { AskPill(placeholder: placeholder, height: 54).padding(.horizontal, 18) }
}

// MARK: - 4.27 Banner row (offline)

struct BannerRow: View {
    let title: String
    let sub: String
    let action: String
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "wifi.slash").font(.system(size: 17)).foregroundStyle(P.goldText)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).pFont(15, .medium)
                Text(sub).pFont(12.5, color: P.text2)
            }
            Spacer()
            Text(action).pFont(14.5, .medium, color: P.forest)
        }
        .padding(.vertical, 12)
        .overlay(alignment: .top) { Rectangle().fill(P.gold).frame(height: 0.5) }
        .overlay(alignment: .bottom) { Rectangle().fill(P.hairline).frame(height: 0.5) }
    }
}

// MARK: - 4.28 Skeleton. 1.4 s linear sweep, repeats. Only on the loading screen.

struct SkeletonBlock: View {
    var width: CGFloat? = nil
    var height: CGFloat
    var radius: CGFloat = 8
    var onDark = false
    @State private var phase: CGFloat = -1
    var body: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(onDark ? Color.white.opacity(0.14) : Color(hex: 0x0F2F2A, opacity: 0.09))
            .frame(width: width, height: height)
            .overlay(
                GeometryReader { g in
                    LinearGradient(colors: [.white.opacity(0), .white.opacity(onDark ? 0.12 : 0.55), .white.opacity(0)],
                                   startPoint: .leading, endPoint: .trailing)
                        .frame(width: g.size.width * 0.4)
                        .offset(x: phase * g.size.width)
                }.clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            )
            .onAppear { withAnimation(.linear(duration: 1.4).repeatForever(autoreverses: false)) { phase = 1.2 } }
    }
}

// MARK: - 4.22 Charts. Fixed design space, scaled horizontally to the real width. Design width 342.

/// Daily spending bars against the even pace. Screen 11.
struct DailyBarsChart: View {
    let days: [Double] = [38, 12, 64, 20, 76, 6, 52, 164, 22, 82, 18, 50]   // Nov 1 to Nov 12
    let pace: Double = 1600.0 / 30
    var body: some View {
        Canvas { ctx, size in
            let k = size.width / 342
            let H: CGFloat = 132, plotW: CGFloat = 296, slot = plotW / 30, bw = slot * 0.6
            func y(_ v: Double) -> CGFloat { H - CGFloat(v / 200) * H }
            for (v, t) in [(0.0, "$0"), (100.0, "$100"), (200.0, "$200")] {
                var g = Path(); g.move(to: CGPoint(x: 0, y: y(v))); g.addLine(to: CGPoint(x: plotW * k, y: y(v)))
                ctx.stroke(g, with: .color(P.hairline), lineWidth: 0.5)
                ctx.draw(lbl(t, 10, .regular, P.text2), at: CGPoint(x: size.width, y: y(v)), anchor: .trailing)
            }
            for i in 0..<30 {
                let x0 = (CGFloat(i) * slot + (slot - bw) / 2) * k
                if i < days.count {
                    let r = CGRect(x: x0, y: y(days[i]), width: bw * k, height: H - y(days[i]))
                    ctx.fill(Path(roundedRect: r, cornerRadius: 2), with: .color(days[i] > pace ? P.forest : P.underPace))
                } else {
                    ctx.fill(Path(roundedRect: CGRect(x: x0, y: H - 2, width: bw * k, height: 2), cornerRadius: 1), with: .color(P.hairline))
                }
            }
            var pl = Path(); pl.move(to: CGPoint(x: 0, y: y(pace))); pl.addLine(to: CGPoint(x: plotW * k, y: y(pace)))
            ctx.stroke(pl, with: .color(P.gold), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
            ctx.draw(lbl("Even pace, $53 a day", 10.5, .medium, P.goldText), at: CGPoint(x: 13 * slot * k, y: y(pace) - 7), anchor: .leading)
            ctx.draw(lbl("$164", 11, .medium, P.text), at: CGPoint(x: (7 * slot + slot / 2) * k, y: y(164) - 6), anchor: .bottom)
            ctx.draw(lbl("Nov 1", 10.5, .regular, P.text2), at: CGPoint(x: 0, y: H + 20), anchor: .leading)
            ctx.draw(lbl("Today", 10.5, .medium, P.text), at: CGPoint(x: (11 * slot + slot / 2) * k, y: H + 20), anchor: .center)
            ctx.draw(lbl("Nov 30", 10.5, .regular, P.text2), at: CGPoint(x: plotW * k, y: H + 20), anchor: .trailing)
        }
        .frame(height: 158)
    }
}

/// Six months with November projected. Screen 12.
struct SixMonthChart: View {
    let months: [(String, Double)] = [("Jun", 1455), ("Jul", 1386), ("Aug", 1318), ("Sep", 1402), ("Oct", 1300)]
    var body: some View {
        Canvas { ctx, size in
            let k = size.width / 342
            let H: CGFloat = 150, plotW: CGFloat = 296, slot = plotW / 6, bw: CGFloat = 30
            func y(_ v: Double) -> CGFloat { H - CGFloat(v / 1800) * H }
            var base = Path(); base.move(to: CGPoint(x: 0, y: H)); base.addLine(to: CGPoint(x: plotW * k, y: H))
            ctx.stroke(base, with: .color(P.hairline), lineWidth: 0.5)
            ctx.draw(lbl("$0", 10, .regular, P.text2), at: CGPoint(x: size.width, y: H), anchor: .trailing)
            for (i, m) in months.enumerated() {
                let cx = (CGFloat(i) * slot + slot / 2) * k
                let r = CGRect(x: cx - bw / 2 * k, y: y(m.1), width: bw * k, height: H - y(m.1))
                ctx.fill(Path(roundedRect: r, cornerRadius: 4), with: .color(P.pastBar))
                ctx.draw(lbl(m.1.formatted(.number.grouping(.automatic)), 9.5, .regular, P.text), at: CGPoint(x: cx, y: y(m.1) + 14), anchor: .center)
                ctx.draw(lbl(m.0, 10.5, .regular, P.text2), at: CGPoint(x: cx, y: H + 20), anchor: .center)
            }
            let cx = (5 * slot + slot / 2) * k
            let proj = CGRect(x: cx - bw / 2 * k, y: y(1510), width: bw * k, height: H - y(1510))
            ctx.stroke(Path(roundedRect: proj, cornerRadius: 4), with: .color(P.forest), style: StrokeStyle(lineWidth: 1.3, dash: [3, 3]))
            ctx.fill(Path(roundedRect: CGRect(x: cx - bw / 2 * k, y: y(604), width: bw * k, height: H - y(604)), cornerRadius: 4), with: .color(P.forest))
            ctx.draw(lbl("1,510", 9.5, .medium, P.text), at: CGPoint(x: cx, y: y(1510) + 14), anchor: .center)
            ctx.draw(lbl("604", 10.5, .medium, .white), at: CGPoint(x: cx, y: y(604) + 15), anchor: .center)
            ctx.draw(lbl("Nov", 10.5, .medium, P.text), at: CGPoint(x: cx, y: H + 20), anchor: .center)
            var pl = Path(); pl.move(to: CGPoint(x: 0, y: y(1600))); pl.addLine(to: CGPoint(x: plotW * k, y: y(1600)))
            ctx.stroke(pl, with: .color(P.gold), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
            ctx.draw(lbl("Plan $1,600", 10.5, .medium, P.goldText), at: CGPoint(x: size.width, y: y(1600) + 3.5), anchor: .trailing)
        }
        .frame(height: 176)
    }
}

/// Goal growth with projection. Screen 21.
struct GoalChart: View {
    let history: [Double] = [1890, 2010, 2130, 2250, 2370, 2490]   // Jun to Nov
    let target: Double = 5000
    var body: some View {
        Canvas { ctx, size in
            let k = size.width / 342
            func x(_ i: Int) -> CGFloat { (6 + CGFloat(i) * 316 / 26) * k }
            func y(_ v: Double) -> CGFloat { 140 - CGFloat((v - 1500) / 4000) * 140 }
            for (v, t) in [(2000.0, "$2k"), (3000.0, "$3k"), (4000.0, "$4k")] {
                var g = Path(); g.move(to: CGPoint(x: 0, y: y(v))); g.addLine(to: CGPoint(x: 300 * k, y: y(v)))
                ctx.stroke(g, with: .color(P.hairline), lineWidth: 0.5)
                ctx.draw(lbl(t, 10, .regular, P.text2), at: CGPoint(x: size.width, y: y(v)), anchor: .trailing)
            }
            var tl = Path(); tl.move(to: CGPoint(x: 0, y: y(target))); tl.addLine(to: CGPoint(x: 300 * k, y: y(target)))
            ctx.stroke(tl, with: .color(P.gold), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
            ctx.draw(lbl("Goal $5,000", 10.5, .medium, P.goldText), at: CGPoint(x: 0, y: y(target) - 6), anchor: .bottomLeading)
            var pr = Path(); pr.move(to: CGPoint(x: x(5), y: y(history[5]))); pr.addLine(to: CGPoint(x: x(26), y: y(target)))
            ctx.stroke(pr, with: .color(P.forest), style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [1, 5]))
            var ln = Path()
            for (i, v) in history.enumerated() { let p = CGPoint(x: x(i), y: y(v)); i == 0 ? ln.move(to: p) : ln.addLine(to: p) }
            ctx.stroke(ln, with: .color(P.forest), style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))
            let n = CGPoint(x: x(5), y: y(history[5]))
            ctx.fill(Path(ellipseIn: CGRect(x: n.x - 5, y: n.y - 5, width: 10, height: 10)), with: .color(P.forest))
            ctx.stroke(Path(ellipseIn: CGRect(x: n.x - 5, y: n.y - 5, width: 10, height: 10)), with: .color(Color(hex: 0xF4F8F2)), lineWidth: 2.2)
            let e = CGPoint(x: x(26), y: y(target))
            ctx.stroke(Path(ellipseIn: CGRect(x: e.x - 3.4, y: e.y - 3.4, width: 6.8, height: 6.8)), with: .color(P.forest), lineWidth: 1.6)
            ctx.draw(lbl("$2,490", 11, .medium, P.text), at: CGPoint(x: n.x + 10, y: n.y + 18), anchor: .leading)
            ctx.draw(lbl("Jun '26", 10.5, .regular, P.text2), at: CGPoint(x: 0, y: 160), anchor: .leading)
            ctx.draw(lbl("Today", 10.5, .medium, P.text), at: CGPoint(x: n.x, y: 160), anchor: .center)
            ctx.draw(lbl("Aug '28", 10.5, .regular, P.text2), at: CGPoint(x: e.x + 14 * k, y: 160), anchor: .trailing)
        }
        .frame(height: 168)
    }
}

/// Month calendar, one circle per day. Screen 13. Nov 1, 2026 is a Sunday, so there is no leading offset.
struct SpendCalendar: View {
    let days: [Double?]                  // index 0 = Nov 1; nil for future days
    let today: Int                       // 12
    let expected: Set<Int>               // [13]
    let pace: Double = 1600.0 / 30
    private let cols = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)
    var body: some View {
        VStack(spacing: 0) {
            LazyVGrid(columns: cols, spacing: 0) {
                ForEach(Array("SMTWTFS".enumerated()), id: \.offset) { _, c in Text(String(c)).pFont(11.5, color: P.text2).frame(maxWidth: .infinity) }
            }
            LazyVGrid(columns: cols, spacing: 4) {
                ForEach(1...30, id: \.self) { d in
                    VStack(spacing: 5) {
                        Text("\(d)").pFont(11.5, d == today ? .medium : .regular, color: d <= today ? P.text : P.text2.opacity(0.75))
                        ZStack {
                            if let v = days[d - 1] {
                                let dia = 8 + (v / 164).squareRoot() * 24
                                Circle().fill(v > pace ? P.forest : P.underPace).frame(width: dia, height: dia)
                            } else if expected.contains(d) {
                                Circle().strokeBorder(P.gold, lineWidth: 1.5).frame(width: 14, height: 14)
                            }
                        }.frame(height: 30)
                    }
                    .padding(.top, 7).frame(height: 58)
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(d == today ? P.gold : .clear, lineWidth: 1))
                }
            }.padding(.top, 14)
        }
    }
}

// MARK: - 4.31 Goal card, 4.32 Debt card, 4.33 Add card (screen 20)

struct GoalCard: View {
    let name: String
    let amount: String        // "$2,490"
    let target: String        // "$5,000"
    let percent: Int
    let status: String
    let monthly: String       // "$120"
    let account: String       // "Savings ••8841"
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 18) {
                ZStack {
                    Circle().stroke(P.track, lineWidth: 7)
                    Circle().trim(from: 0, to: CGFloat(percent) / 100)
                        .stroke(P.forest, style: StrokeStyle(lineWidth: 7, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    HStack(alignment: .firstTextBaseline, spacing: 0) {
                        Text("\(percent)").pFont(16, .light, tracking: -0.02)
                        Text("%").pFont(10, .light, tracking: -0.02)
                    }
                }
                .frame(width: 62, height: 62).padding(7)
                VStack(alignment: .leading, spacing: 0) {
                    Text(name).pFont(17, .medium, tracking: -0.02)
                    HStack(alignment: .firstTextBaseline, spacing: 0) {
                        Text(amount).pFont(30, .extraLight, tracking: -0.04)
                        Text(" of \(target)").pFont(14, color: P.text2)
                    }.padding(.top, 4)
                    HStack(spacing: 7) {
                        Circle().fill(P.positive).frame(width: 7, height: 7)
                        Text(status).pFont(13, color: P.text2)
                    }.padding(.top, 7)
                }
                Spacer(minLength: 0)
            }
            Rectangle().fill(P.hairline).frame(height: 0.5).padding(.top, 16)
            HStack {
                Text("\(monthly) a month").pFont(13, color: P.text2)
                Spacer()
                Text(account).pFont(13, color: P.text2)
            }.padding(.top, 12)
        }
        .padding(.init(top: 20, leading: 20, bottom: 16, trailing: 20))
        .background(RoundedRectangle(cornerRadius: 28, style: .continuous).fill(Color.white.opacity(0.74)))
        .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).strokeBorder(Color.white.opacity(0.9), lineWidth: 1))
        .shadow(color: P.text.opacity(0.08), radius: 12, x: 0, y: 8)   // tune: CSS 0 18 32 -20 spread
        .padding(.horizontal, 18)
    }
}

struct DebtRow: Identifiable {
    var id: String { name }
    let name: String; let owed: Int; let paid: Int; let start: Int
}

struct DebtCard: View {
    let total: String         // "$1,057"
    let delta: String         // "$186 less than Oct 14"
    let rows: [DebtRow]
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("You owe").pFont(14, color: .white.opacity(0.7))
            Text(total).pFont(46, .extraLight, tracking: -0.045, color: .white).padding(.top, 2)
            Text(delta).pFont(13.5, color: P.lime).padding(.top, 4)
            VStack(spacing: 0) {
                ForEach(Array(rows.enumerated()), id: \.element.id) { i, r in
                    VStack(alignment: .leading, spacing: 0) {
                        if i > 0 { Rectangle().fill(Color.white.opacity(0.16)).frame(height: 0.5).padding(.bottom, 13) }
                        HStack(alignment: .firstTextBaseline) {
                            Text(r.name).pFont(15, color: .white)
                            Spacer()
                            (Text("$\(r.owed)").font(.custom(OutfitWeight.medium.fontName, size: 15)).foregroundColor(.white)
                             + Text(" owed").font(.custom(OutfitWeight.regular.fontName, size: 15)).foregroundColor(.white.opacity(0.6)))
                        }
                        Capsule().fill(Color.white.opacity(0.16)).frame(height: 5).padding(.top, 9)
                            .overlay(alignment: .leading) {
                                GeometryReader { g in Capsule().fill(P.lime).frame(width: g.size.width * min(1, max(0, CGFloat(r.paid) / CGFloat(max(1, r.start))))) }
                                    .frame(height: 5).padding(.top, 9)
                            }
                        Text("$\(r.paid) paid down of $\(r.start)").pFont(12, color: .white.opacity(0.6)).padding(.top, 6)
                    }.padding(.vertical, i == 0 ? 0 : 0).padding(.bottom, 13)
                }
            }.padding(.top, 14)
        }
        .padding(.init(top: 24, leading: 24, bottom: 12, trailing: 24))
        .background(MintActivityHeroSurface())
        .overlay(RoundedRectangle(cornerRadius: 34, style: .continuous).strokeBorder(P.gold.opacity(0.55), lineWidth: 1))
        .padding(.horizontal, 18)
    }
}

struct AddGoalCard: View {
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "plus").font(.system(size: 16, weight: .regular))
            Text("New goal").pFont(16, .medium, color: P.forest)
        }
        .foregroundStyle(P.forest)
        .frame(maxWidth: .infinity).frame(height: 64)
        .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).strokeBorder(P.text.opacity(0.2), lineWidth: 1.5))
        .padding(.horizontal, 18)
    }
}
