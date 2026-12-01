import SwiftUI

enum PaevosAdvisor {
    private static let handoffKey = "paevos.advisor.handoff"

    static func ask(_ prompt: String) {
        UserDefaults.standard.set(prompt, forKey: handoffKey)
    }

    static func takeHandoff() -> String? {
        let prompt = UserDefaults.standard.string(forKey: handoffKey)
        UserDefaults.standard.removeObject(forKey: handoffKey)
        return prompt
    }
}

struct PaevosBriefCard: View {
    let message: String
    let prompt: String
    let openAdvisor: () -> Void

    var body: some View {
        Button {
            PaevosAdvisor.ask(prompt)
            openAdvisor()
        } label: {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "sparkles")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 34, height: 34)
                    .background(
                        LinearGradient(
                            colors: [Color.mistAccent, Color.periwinkle],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        in: RoundedRectangle(cornerRadius: 11)
                    )

                VStack(alignment: .leading, spacing: 5) {
                    Text("PAEVOS")
                        .font(.caption2.weight(.bold))
                        .tracking(1)
                        .foregroundStyle(Color.mistAccent)

                    Text(message)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Color.mistInk)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)

                    Label("Ask Paevos", systemImage: "arrow.up.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.mistAccent)
                        .padding(.top, 2)
                }

                Spacer(minLength: 0)
            }
            .padding(15)
            .background(.white.opacity(0.72), in: RoundedRectangle(cornerRadius: 20))
            .overlay {
                RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(Color.periwinkle.opacity(0.22))
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Paevos update")
        .accessibilityValue(message)
        .accessibilityHint("Opens Paevos with more context about this update")
    }
}

struct PaevosInlinePrompt: View {
    let title: String
    let prompt: String
    let openAdvisor: () -> Void

    var body: some View {
        Button {
            PaevosAdvisor.ask(prompt)
            openAdvisor()
        } label: {
            Label(title, systemImage: "sparkles")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.mistAccent)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.periwinkle.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
        .accessibilityHint("Opens Paevos with context about this section")
    }
}