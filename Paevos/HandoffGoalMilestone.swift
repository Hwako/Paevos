import SwiftUI

struct HandoffSavingsRing: View {
    let saved: Double
    let target: Double
    let firstSaved: Double
    let monthly: Double
    var body: some View {
        let first = min(firstSaved / max(target, 1), 1) * 0.8333
        let total = min(saved / max(target, 1), 1) * 0.8333
        ZStack {
            Circle().trim(from: 0, to: 0.8333).stroke(Handoff.rule, style: StrokeStyle(lineWidth: 18, lineCap: .round))
            Circle().trim(from: 0, to: first).stroke(Handoff.goalRing, style: StrokeStyle(lineWidth: 18, lineCap: .round))
            if total > first {
                Circle().trim(from: first, to: total).stroke(Handoff.goalRingSecond, style: StrokeStyle(lineWidth: 18, lineCap: .round))
            }
        }.rotationEffect(.degrees(120)).frame(width: 200, height: 200)
            .overlay {
                VStack(spacing: 5) {
                    HandoffLabel(title: "SAVED")
                    HandoffMoney(amount: saved, compact: true)
                    Text(max(0, target - saved).formatted(.currency(code: "USD").precision(.fractionLength(0))) + " to go" + (monthly > 0 ? " · " + monthly.formatted(.currency(code: "USD").precision(.fractionLength(0))) + "/mo" : ""))
                        .font(Handoff.caption).foregroundStyle(Handoff.secondary).fixedSize()
                }.offset(y: -2)
            }.frame(width: 240, height: 205, alignment: .top).padding(.top, 10)
    }
}

struct HandoffGoalMilestone: View {
    let name: String
    let saved: Double
    let target: Double
    var monthly: Double? = nil
    @Environment(\.colorScheme) private var scheme
    private var next: Double {
        [0.25, 0.5, 0.75, 1.0].first { $0 > saved / max(target, 1) } ?? 1
    }
    var body: some View {
        let remaining = max(0, target * next - saved)
        HStack(spacing: 12) {
            Text(next.formatted(.percent.precision(.fractionLength(0))))
                .font(Handoff.caption.weight(.bold)).foregroundStyle(Handoff.milestoneInk).frame(width: 46, height: 50)
                .background(scheme == .dark ? AnyShapeStyle(LinearGradient(colors: [Color(white: 0.9), Color(white: 0.6)], startPoint: .topLeading, endPoint: .bottomTrailing)) : AnyShapeStyle(Handoff.green), in: HandoffHexagon())
            VStack(alignment: .leading, spacing: 5) {
                Text(monthly.map { $0 > 0 ? "\(Int(ceil(remaining / $0))) deposits to your next milestone" : "Your next milestone" } ?? "Your next milestone").font(Handoff.body.weight(.semibold))
                Text(remaining.formatted(.currency(code: "USD").precision(.fractionLength(0))) + " more gets " + name + " to " + next.formatted(.percent.precision(.fractionLength(0))))
                    .font(Handoff.caption).foregroundStyle(Handoff.muted)
                HandoffProgress(value: saved / max(target * next, 1), color: Handoff.goalRing).padding(.top, 4)
            }
        }.padding(14).handoffSurface(radius: 20)
    }
}

struct HandoffHexagon: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.midX, y: rect.minY))
            for point in [CGPoint(x: rect.maxX, y: rect.height * 0.25), CGPoint(x: rect.maxX, y: rect.height * 0.75), CGPoint(x: rect.midX, y: rect.maxY), CGPoint(x: rect.minX, y: rect.height * 0.75), CGPoint(x: rect.minX, y: rect.height * 0.25)] { path.addLine(to: point) }
            path.closeSubpath()
        }
    }
}

struct HandoffSavingRow: View {
    let name: String
    let saved: Double
    let target: Double
    let monthly: Double?
    var icon: String? = nil
    let secondary: Bool
    private var months: Int? { monthly.flatMap { $0 > 0 ? Int(ceil(max(0, target - saved) / $0)) : nil } }
    var body: some View {
        HStack(alignment: .top, spacing: 15) {
            Circle().fill(secondary ? Handoff.goalSecondary : Handoff.goalPrimary).frame(width: 12, height: 12).padding(.top, 3)
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    if let months, let date = Calendar.current.date(byAdding: .month, value: months, to: Handoff.now) {
                        Text("Reach by " + date.formatted(.dateTime.month(.abbreviated).year())).font(Handoff.caption.weight(.semibold)).foregroundStyle(Handoff.muted)
                        Spacer()
                        Text("\(months) MO LEFT").font(Handoff.accountKind).tracking(0.6).padding(.horizontal, 7).padding(.vertical, 3).background(Handoff.tagFill, in: Capsule()).foregroundStyle(Handoff.tagInk)
                    } else { Text("Savings goal").font(Handoff.caption).foregroundStyle(Handoff.muted) }
                }
                HStack(alignment: .top, spacing: 12) {
                    HandoffGoalSymbol(name: name, icon: icon)
                    VStack(alignment: .leading, spacing: 9) {
                        HStack {
                            Text(name).font(Handoff.section)
                            Spacer(minLength: 3)
                            Text(saved, format: .currency(code: "USD").precision(.fractionLength(0))).font(Handoff.section)
                        }
                        HandoffProgress(value: saved / max(target, 1), color: secondary ? Handoff.goalSecondary : Handoff.progress)
                        HStack {
                            Text((monthly.map { $0.formatted(.currency(code: "USD").precision(.fractionLength(0))) + "/mo · " } ?? "") + "goal " + target.formatted(.currency(code: "USD").precision(.fractionLength(0))))
                            Spacer(minLength: 2)
                            Text((saved / max(target, 1)).formatted(.percent.precision(.fractionLength(0))) + " saved")
                        }.font(Handoff.caption).foregroundStyle(Handoff.muted)
                    }
                }
            }.padding(.bottom, 16)
        }
    }
}

struct HandoffGoalSymbol: View {
    let name: String
    var icon: String? = nil
    private var travel: Bool { icon == "airplane" || name.lowercased().contains("trip") || name.lowercased().contains("travel") }
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: travel ? 10 : 8).fill(Handoff.tagFill)
                .overlay(RoundedRectangle(cornerRadius: travel ? 10 : 8).strokeBorder(Handoff.iconTint.opacity(0.4)))
            if travel {
                VStack(spacing: 5) {
                    Circle().strokeBorder(Handoff.iconTint).frame(width: 3, height: 3)
                    Text("TRAVEL").font(.system(size: 6.5, weight: .semibold)).tracking(1).foregroundStyle(Handoff.iconTint)
                    Image(systemName: "airplane").font(.system(size: 20, weight: .light)).foregroundStyle(Handoff.iconTint)
                    Text("------").font(.system(size: 9)).foregroundStyle(Handoff.muted)
                }
            } else {
                Path { path in
                    path.move(to: .zero); path.addLine(to: CGPoint(x: 26, y: 26)); path.addLine(to: CGPoint(x: 52, y: 0))
                }.stroke(Handoff.iconTint.opacity(0.5), lineWidth: 1)
                Image(systemName: icon ?? (name.lowercased().contains("emergency") ? "shield" : "target"))
                    .font(.system(size: 13)).foregroundStyle(Handoff.background).frame(width: 24, height: 24).background(Handoff.goalPrimary, in: Circle()).offset(y: 5)
            }
        }.frame(width: 52, height: travel ? 58 : 46).rotationEffect(.degrees(travel ? -5 : 0)).accessibilityHidden(true)
    }
}
