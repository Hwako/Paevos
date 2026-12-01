import SwiftUI

struct AskView: View {
    @State private var selectedPrompt = false
    var body: some View {
        ZStack(alignment: .bottom) {
            MintPage()
            VStack(alignment: .leading, spacing: 0) {
                HStack { HStack(spacing: 11) { MintCoin(size: 27).frame(width: 43, height: 43).background(Pv.Mint.forestDeep, in: Circle()); VStack(alignment: .leading, spacing: 1) { Text("Ask Paevos").font(.system(size: 20, weight: .regular)); Text("Reads your accounts. Moves nothing.").font(.system(size: 11)).foregroundStyle(Pv.Mint.secondary) } }; Spacer(); Image(systemName: "line.3.horizontal").frame(width: 40, height: 40).background(.white, in: Circle()) }
                Button("Can I afford a $240 flight to Minneapolis?") { selectedPrompt = true }.font(.system(size: 13, weight: .medium)).foregroundStyle(.white).padding(.horizontal, 17).frame(height: 45).background(Pv.Mint.forest, in: Capsule()).padding(.top, 17)
                AskVerdictCard().padding(.top, 14)
                HStack(spacing: 8) { AskChip(title: "Take it from Fun"); AskChip(title: "Wait until Dec 1"); AskChip(title: "Add to a goal") }.padding(.top, 13)
                Spacer()
                HStack(spacing: 8) { AskPromptChip(title: "Can I afford a $240 flight?", selected: true); AskPromptChip(title: "Where did my money go this month?", selected: false) }.padding(.bottom, 16)
            }
            .padding(.horizontal, 21).padding(.top, 62).padding(.bottom, 86)
            AskComposer()
        }
    }
}

private struct AskVerdictCard: View { var body: some View { MintForestCard { VStack(alignment: .leading, spacing: 0) { HStack { MintSectionLabel(text: "VERDICT").foregroundStyle(.white.opacity(0.58)); Spacer(); Text("Tight").font(.system(size: 11, weight: .semibold)).foregroundStyle(Pv.Mint.ink).padding(.horizontal, 12).frame(height: 25).background(Pv.Mint.gold, in: Capsule()) }; Text("A $240 flight\nis doable.").font(.system(size: 34, weight: .thin)).tracking(-1.3).lineSpacing(-4).padding(.top, 13); Text("You would have about $42 a day for the rest of November. Your usual is $50.").font(.system(size: 13)).foregroundStyle(.white.opacity(0.65)).padding(.top, 12); VStack(spacing: 9) { AskMeter(title: "Before", value: "$604 of $1,600", width: 0.38, tint: Pv.Mint.limeDeep); AskMeter(title: "After the flight", value: "$844 of $1,600", width: 0.55, tint: Pv.Mint.gold) }.padding(13).background(.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 17)).padding(.top, 14) }.foregroundStyle(.white).padding(20) } } }
private struct AskMeter: View { let title: String; let value: String; let width: CGFloat; let tint: Color; var body: some View { VStack(spacing: 4) { HStack { Text(title); Spacer(); Text(value) }.font(.system(size: 11, weight: .medium)).foregroundStyle(.white.opacity(0.6)); GeometryReader { proxy in Capsule().fill(.white.opacity(0.15)).overlay(alignment: .leading) { Capsule().fill(tint).frame(width: proxy.size.width * width) } }.frame(height: 6) } } }
private struct AskChip: View { let title: String; var body: some View { Text(title).font(.system(size: 11, weight: .medium)).foregroundStyle(Pv.Mint.ink).padding(.horizontal, 13).frame(height: 31).background(.white.opacity(0.8), in: Capsule()) } }
private struct AskPromptChip: View { let title: String; let selected: Bool; var body: some View { Text(title).font(.system(size: 11, weight: .medium)).lineLimit(1).foregroundStyle(selected ? .white : Pv.Mint.ink).padding(.horizontal, 13).frame(height: 34).background(selected ? Pv.Mint.forest : .white.opacity(0.82), in: Capsule()) } }
private struct AskComposer: View { var body: some View { HStack { Text("Ask about a purchase or a goal").font(.system(size: 13)).foregroundStyle(Pv.Mint.secondary); Spacer(); Image(systemName: "arrow.up").font(.system(size: 14, weight: .bold)).foregroundStyle(.white).frame(width: 38, height: 38).background(Pv.Mint.forest, in: Circle()) }.padding(.leading, 19).padding(.trailing, 6).frame(height: 53).background(.white, in: Capsule()).shadow(color: Pv.Mint.ink.opacity(0.13), radius: 13, y: 7).padding(.horizontal, 21).padding(.bottom, 80) } }

#Preview { AskView() }
