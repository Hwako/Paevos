import SwiftUI
import VisionKit

struct CheckSheet: View {
    let snapshot: FinanceSnapshot
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var amount: Decimal = 0
    @State private var mode = 0
    @State private var scannedAmount: Decimal? = nil
    @State private var verdict: Verdict = .waiting
    @State private var isShowingVerdict = false
    @State private var isTypingAmount = false
    @Namespace private var verdictNamespace

    private var safeToSpend: Decimal { Engine.safeToSpend(snapshot: snapshot) }
    private var todayLimit: Decimal { Engine.perDay(snapshot: snapshot) }
    private var maximumAmount: Decimal { max(100, safeToSpend * 2) }
    private var sentence: String { Engine.verdictSentence(verdict: verdict, amount: amount, snapshot: snapshot) }

    private var newPerDay: Decimal {
        let safe = Engine.safeToSpend(snapshot: snapshot)
        let days = Decimal(Engine.daysToPayday(snapshot: snapshot))
        return max(0, safe - amount) / days
    }

    var body: some View {
        NavigationStack {
            ZStack {
                MistBackground()

                ScrollView {
                    VStack(spacing: 20) {
                    HStack {
                        Text("Check a purchase")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(Color.mistInk)
                        Spacer()
                        Picker("Mode", selection: $mode) {
                            Text("Type").tag(0)
                            Text("Scan").tag(1)
                        }
                        .pickerStyle(.segmented)
                        .frame(width: 130)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 24)

                    if mode == 0 {
                        if isShowingVerdict {
                            AffordabilityVerdictCard(
                                verdict: verdict,
                                sentence: sentence,
                                todayLimit: todayLimit,
                                amount: amount,
                                shortBy: max(0, amount - safeToSpend),
                                onDismiss: dismissVerdict
                            )
                            .matchedGeometryEffect(id: "purchase-check", in: verdictNamespace)
                            .padding(.horizontal, 20)
                            .transition(reduceMotion ? .opacity : .scale.combined(with: .opacity))
                        } else {
                            VStack(spacing: 18) {
                                AffordDial(
                                    amount: $amount,
                                    maximumAmount: maximumAmount,
                                    verdict: verdict,
                                    isTypingAmount: $isTypingAmount
                                )

                                AffordabilityTiles(
                                    todayLimit: todayLimit,
                                    amount: amount,
                                    shortBy: max(0, amount - safeToSpend)
                                )

                                Button("Check") {
                                    withAnimation(reduceMotion ? nil : .spring(response: 0.45, dampingFraction: 0.8)) {
                                        isShowingVerdict = true
                                    }
                                }
                                .buttonStyle(.glassProminent)
                                .tint(Color.mistAccent)
                                .frame(maxWidth: .infinity)
                                .accessibilityHint("Shows the full purchase forecast")
                            }
                            .matchedGeometryEffect(id: "purchase-check", in: verdictNamespace)
                            .padding(.horizontal, 20)
                            .transition(reduceMotion ? .opacity : .scale.combined(with: .opacity))
                        }
                    } else {
                        scannerView
                            .padding(.horizontal, 20)
                    }
                    }
                    .padding(.bottom, 32)
                }
            }
        }
        .presentationDetents([.large])
        .presentationCornerRadius(38)
        .presentationDragIndicator(.visible)
        .preferredColorScheme(.light)
        .onChange(of: scannedAmount) { _, newVal in
            guard let v = newVal else { return }
            amount = min(v, maximumAmount)
            mode = 0
        }
        .task(id: amount) {
            try? await Task.sleep(for: .milliseconds(70))
            guard !Task.isCancelled else { return }
            verdict = Engine.checkVerdict(amount: amount, snapshot: snapshot)
        }
        .sensoryFeedback(.selection, trigger: Int(amount.doubleValue / 5))
        .sensoryFeedback(.impact(weight: .medium), trigger: affordabilityBand)
    }

    private var affordabilityBand: Int {
        if amount > safeToSpend { return 2 }
        if amount > todayLimit { return 1 }
        return 0
    }

    private func dismissVerdict() {
        withAnimation(reduceMotion ? nil : .spring(response: 0.45, dampingFraction: 0.8)) {
            isShowingVerdict = false
        }
    }

    // MARK: - Scanner

    @ViewBuilder
    private var scannerView: some View {
        if DataScannerViewController.isSupported {
            ZStack {
                PriceScannerView(amount: $scannedAmount)
                    .frame(height: 220)
                    .clipShape(RoundedRectangle(cornerRadius: 22))

                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(Color.mistAccent.opacity(0.60), lineWidth: 2)
                    .frame(width: 210, height: 150)
            }
        } else {
            ZStack {
                RoundedRectangle(cornerRadius: 22)
                    .fill(Color.mistTrack2.opacity(0.5))
                    .frame(height: 220)

                VStack(spacing: 12) {
                    Text("Camera unavailable in Simulator")
                        .font(.system(size: 15))
                        .foregroundStyle(Color.mistInk3)

                    Button("Use $34.99") {
                        scannedAmount = 34.99
                    }
                    .buttonStyle(.glassProminent)
                    .tint(Color.mistAccent)
                }
            }
        }
    }
}

private struct AffordDial: View {
    @Binding var amount: Decimal
    let maximumAmount: Decimal
    let verdict: Verdict
    @Binding var isTypingAmount: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @FocusState private var amountFieldIsFocused: Bool

    private var progress: CGFloat {
        guard maximumAmount > 0 else { return 0 }
        return min(1, max(0, amount.doubleValue / maximumAmount.doubleValue))
    }

    private var tint: Color {
        switch verdict {
        case .fits: return Color.fitsInk
        case .tight: return Color.tightInk
        case .overPace(let reason):
            return reason == .lowDaily ? Color.tightInk : Color.overInk
        case .waiting: return Color.mistAccent
        }
    }

    private var verdictLabel: String {
        switch verdict {
        case .fits: return "Fits today"
        case .tight: return "Fits before payday"
        case .overPace(let reason):
            switch reason {
            case .lowDaily: return "Fits before payday"
            case .usesBuffer: return "Would use your buffer"
            case .pastBills: return "Would break a bill"
            }
        case .waiting: return "Drag to explore"
        }
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.mistTrack2, lineWidth: 16)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(tint.gradient, style: StrokeStyle(lineWidth: 16, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(reduceMotion ? nil : .spring(response: 0.45, dampingFraction: 0.8), value: progress)
                .animation(reduceMotion ? nil : .spring(response: 0.45, dampingFraction: 0.8), value: tint)

            VStack(spacing: 6) {
                if isTypingAmount {
                    TextField("Amount", value: $amount, format: .currency(code: "USD").precision(.fractionLength(0...2)))
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .multilineTextAlignment(.center)
                        .keyboardType(.decimalPad)
                        .focused($amountFieldIsFocused)
                        .onSubmit { isTypingAmount = false }
                } else {
                    Button {
                        isTypingAmount = true
                    } label: {
                        Text(amount, format: .currency(code: "USD").precision(.fractionLength(0...2)))
                            .font(.system(size: 38, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .contentTransition(.numericText())
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint("Double tap to type an exact amount")
                }
                Text(verdictLabel)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(tint)
            }
        }
        .frame(width: 220, height: 220)
        .contentShape(Circle())
        .gesture(DragGesture(minimumDistance: 0).onChanged(updateAmount))
        .onChange(of: isTypingAmount) { _, isTyping in
            amountFieldIsFocused = isTyping
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Purchase amount")
        .accessibilityValue("\(amount.asWholeCurrency). \(verdictLabel)")
        .accessibilityHint("Adjusts in five dollar steps. Double tap the amount to type it exactly.")
        .accessibilityAdjustableAction { direction in
            let change: Decimal = direction == .increment ? 5 : -5
            amount = min(maximumAmount, max(0, amount + change))
        }
    }

    private func updateAmount(_ value: DragGesture.Value) {
        let center = CGPoint(x: 110, y: 110)
        let deltaX = value.location.x - center.x
        let deltaY = value.location.y - center.y
        var angle = atan2(deltaY, deltaX) + .pi / 2
        if angle < 0 { angle += .pi * 2 }
        let rawValue = (angle / (.pi * 2)) * maximumAmount.doubleValue
        amount = Decimal(rawValue.rounded())
        isTypingAmount = false
    }
}

private struct AffordabilityTiles: View {
    let todayLimit: Decimal
    let amount: Decimal
    let shortBy: Decimal

    var body: some View {
        HStack(spacing: 10) {
            tile("Today", todayLimit)
            tile("Item", amount)
            tile("Short by", shortBy)
        }
    }

    private func tile(_ label: String, _ value: Decimal) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label.uppercased())
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(Color.mistInk3)
            Text(value.asWholeCurrency)
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .monospacedDigit()
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.white.opacity(0.72))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

private struct AffordabilityVerdictCard: View {
    let verdict: Verdict
    let sentence: String
    let todayLimit: Decimal
    let amount: Decimal
    let shortBy: Decimal
    let onDismiss: () -> Void

    private var title: String {
        switch verdict {
        case .fits: return "Fits today"
        case .tight: return "Better after payday"
        case .overPace: return "Worth a closer look"
        case .waiting: return "Pick an amount"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text(title)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(verdict.ink)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(verdict.fill)
                    .clipShape(Capsule())
                Spacer()
                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Color.mistInk2)
                        .frame(width: 32, height: 32)
                        .background(Color.mistTrack2)
                        .clipShape(Circle())
                }
                .accessibilityLabel("Edit amount")
            }
            Text(sentence)
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(Color.mistInk)
            AffordabilityTiles(todayLimit: todayLimit, amount: amount, shortBy: shortBy)
            HStack(spacing: 10) {
                Button("Remind me Friday") {}
                    .buttonStyle(.glass)
                Button("Set a limit") {}
                    .buttonStyle(.glassProminent)
                    .tint(Color.mistAccent)
            }
        }
        .padding(20)
        .background(Color.white.opacity(0.88))
        .clipShape(RoundedRectangle(cornerRadius: 28))
        .shadow(color: Color.mistAccent.opacity(0.12), radius: 20, y: 10)
    }
}

// MARK: - DataScanner Wrapper

struct PriceScannerView: UIViewControllerRepresentable {
    @Binding var amount: Decimal?

    func makeUIViewController(context: Context) -> DataScannerViewController {
        let scanner = DataScannerViewController(
            recognizedDataTypes: [.text()],
            qualityLevel: .balanced,
            isHighlightingEnabled: true
        )
        scanner.delegate = context.coordinator
        try? scanner.startScanning()
        return scanner
    }

    func updateUIViewController(_ uiViewController: DataScannerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, DataScannerViewControllerDelegate {
        var parent: PriceScannerView
        init(_ parent: PriceScannerView) { self.parent = parent }

        func dataScanner(_ dataScanner: DataScannerViewController, didTapOn item: RecognizedItem) {
            guard case .text(let text) = item else { return }
            let raw = text.transcript
            // Extract first numeric value (strip currency symbols and commas)
            let cleaned = raw
                .filter { $0.isNumber || $0 == "." || $0 == "," }
                .replacingOccurrences(of: ",", with: ".")
            if let value = Decimal(string: cleaned) {
                parent.amount = value
            }
        }
    }
}

#Preview {
    CheckSheet(snapshot: .mock)
}
