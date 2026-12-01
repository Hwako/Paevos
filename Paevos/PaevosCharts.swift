import SwiftUI

// Both charts are drawn in a fixed design space and scaled horizontally to the real width.
// Design widths: hero 310, cushion 342. Heights: hero 104 (plot 82 + labels), cushion 144 (plot 120 + labels).

private func label(_ s: String, size: CGFloat, weight: OutfitWeight = .regular, color: Color) -> Text {
    Text(s).font(.custom(weight.fontName, size: size)).foregroundColor(color)
}

// MARK: - Hero line on the forest card

struct HeroLineChart: View {
    // Nov 5 ... Nov 12
    let values: [Double] = [3330, 3296, 3204, 3260, 3236, 3352, 3390, 3418]
    let afterPayment: Double = 3276
    var body: some View {
        Canvas { ctx, size in
            let k = size.width / 310
            let H: CGFloat = 82
            func y(_ v: Double) -> CGFloat { H - CGFloat((v - 3150) / 300) * H }
            func x(_ i: Int) -> CGFloat { CGFloat(i) * 238 / 7 * k }

            // grid + axis labels
            for (v, t) in [(3200.0, "$3.2k"), (3400.0, "$3.4k")] {
                var g = Path(); g.move(to: CGPoint(x: 0, y: y(v))); g.addLine(to: CGPoint(x: 284 * k, y: y(v)))
                ctx.stroke(g, with: .color(.white.opacity(0.12)), lineWidth: 0.5)
                ctx.draw(label(t, size: 10, color: .white.opacity(0.5)), at: CGPoint(x: size.width, y: y(v)), anchor: .trailing)
            }
            // line
            var line = Path()
            for (i, v) in values.enumerated() {
                let p = CGPoint(x: x(i), y: y(v))
                i == 0 ? line.move(to: p) : line.addLine(to: p)
            }
            ctx.stroke(line, with: .color(P.lime), style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
            // projection to Friday
            let end = CGPoint(x: x(7), y: y(values[7]))
            let fri = CGPoint(x: 284 * k, y: y(afterPayment))
            var proj = Path(); proj.move(to: end); proj.addLine(to: fri)
            ctx.stroke(proj, with: .color(P.goldLight), style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [3, 4]))
            // dots
            ctx.fill(Path(ellipseIn: CGRect(x: end.x - 4.5, y: end.y - 4.5, width: 9, height: 9)), with: .color(P.lime))
            ctx.stroke(Path(ellipseIn: CGRect(x: end.x - 4.5, y: end.y - 4.5, width: 9, height: 9)), with: .color(Color(hex: 0x0E3B33)), lineWidth: 2)
            ctx.stroke(Path(ellipseIn: CGRect(x: fri.x - 4, y: fri.y - 4, width: 8, height: 8)), with: .color(P.goldLight), lineWidth: 1.6)
            // x labels
            ctx.draw(label("Nov 5", size: 10.5, color: .white.opacity(0.5)), at: CGPoint(x: 0, y: H + 15), anchor: .leading)
            ctx.draw(label("Today", size: 10.5, color: .white), at: CGPoint(x: end.x, y: H + 15), anchor: .center)
            ctx.draw(label("Fri", size: 10.5, color: P.goldLight), at: CGPoint(x: fri.x, y: H + 15), anchor: .center)
        }
        .frame(height: 104)
    }
}

// MARK: - November cushion chart (light background)

struct CushionChart: View {
    // dollars under an even pace of $53.33 a day, Nov 1 ... Nov 12
    let cushion: [Double] = [15, 57, 46, 79, 57, 104, 105, 49, 94, 89, 91, 36]
    let projectedEnd: Double = 90
    var body: some View {
        Canvas { ctx, size in
            let k = size.width / 342
            let H: CGFloat = 120
            func px(_ day: Int) -> CGFloat { (4 + CGFloat(day - 1) * 280 / 29) * k }
            func py(_ v: Double) -> CGFloat { H - CGFloat(v) / 130 * H }

            // grid + right labels
            for (v, t) in [(0.0, "Even pace"), (50.0, "$50 under"), (100.0, "$100 under")] {
                var g = Path(); g.move(to: CGPoint(x: 0, y: py(v))); g.addLine(to: CGPoint(x: 292 * k, y: py(v)))
                ctx.stroke(g, with: .color(P.hairline), lineWidth: 0.5)
                ctx.draw(label(t, size: 10, color: P.text2), at: CGPoint(x: size.width, y: py(v)), anchor: .trailing)
            }
            // today vertical
            var v = Path(); v.move(to: CGPoint(x: px(12), y: 0)); v.addLine(to: CGPoint(x: px(12), y: H))
            ctx.stroke(v, with: .color(P.text2), style: StrokeStyle(lineWidth: 0.5, dash: [2, 3]))

            // line points: starts at (Nov 1, 0)
            var pts: [CGPoint] = [CGPoint(x: px(1), y: py(0))]
            for (i, c) in cushion.enumerated() { pts.append(CGPoint(x: px(i + 1), y: py(c))) }
            var area = Path(); area.move(to: pts[0]); pts.dropFirst().forEach { area.addLine(to: $0) }
            area.addLine(to: CGPoint(x: px(12), y: py(0))); area.addLine(to: CGPoint(x: px(1), y: py(0))); area.closeSubpath()
            ctx.fill(area, with: .color(P.lime.opacity(0.55)))
            var line = Path(); line.move(to: pts[0]); pts.dropFirst().forEach { line.addLine(to: $0) }
            ctx.stroke(line, with: .color(P.forest), style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))

            // projection to Nov 30
            let today = CGPoint(x: px(12), y: py(36)), end = CGPoint(x: px(30), y: py(projectedEnd))
            var proj = Path(); proj.move(to: today); proj.addLine(to: end)
            ctx.stroke(proj, with: .color(P.forest), style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [1, 5]))
            ctx.fill(Path(ellipseIn: CGRect(x: today.x - 5, y: today.y - 5, width: 10, height: 10)), with: .color(P.forest))
            ctx.stroke(Path(ellipseIn: CGRect(x: today.x - 5, y: today.y - 5, width: 10, height: 10)), with: .color(Color(hex: 0xF4F8F2)), lineWidth: 2.2)
            ctx.stroke(Path(ellipseIn: CGRect(x: end.x - 3.2, y: end.y - 3.2, width: 6.4, height: 6.4)), with: .color(P.forest), lineWidth: 1.6)

            // value labels
            ctx.draw(label("$36", size: 11, weight: .medium, color: P.text), at: CGPoint(x: today.x + 10, y: today.y + 19), anchor: .leading)
            ctx.draw(label("$90", size: 10.5, color: P.text), at: CGPoint(x: end.x, y: end.y + 19), anchor: .center)
            ctx.draw(label("Nov 8", size: 10.5, color: P.text2), at: CGPoint(x: px(8), y: py(49) + 17), anchor: .center)
            // x labels
            ctx.draw(label("Nov 1", size: 10.5, color: P.text2), at: CGPoint(x: 0, y: H + 20), anchor: .leading)
            ctx.draw(label("Today", size: 10.5, color: P.text), at: CGPoint(x: px(12), y: H + 20), anchor: .center)
            ctx.draw(label("Nov 30", size: 10.5, color: P.text2), at: CGPoint(x: px(30), y: H + 20), anchor: .center)
        }
        .frame(height: 144)
    }
}
