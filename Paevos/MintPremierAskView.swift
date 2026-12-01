import SwiftUI

struct MintPremierAskView: View {
    @Binding var tab: Int
    let store: MintAskStore
    @State private var amount = "250"
    @State private var showsAfford = false
    @State private var message = ""
    @State private var pendingPlan: MintAskPlan?
    @State private var showsHistory = false
    @State private var savedNotice = false
    @FocusState private var composerFocused: Bool

    var body: some View {
        NavigationStack {
        PaevosPage {
            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        if store.exchanges.isEmpty {
                            FinalAskLanding(store: store, message: $message, history: { showsHistory = true }, send: send) { value in
                                amount = value
                                showsAfford = true
                            }
                        } else {
                            conversationHeader
                            ForEach(store.exchanges) { exchange in
                                VStack(alignment: .leading, spacing: 18) {
                                    HStack {
                                        Spacer(minLength: 48)
                                        Text(exchange.question).pFont(MintAskToken.body, color: .white)
                                            .padding(18).background(P.forest, in: RoundedRectangle(cornerRadius: MintAskToken.cardRadius))
                                    }
                                    MintAskAnswerCard(answer: exchange.answer)
                                    if exchange.answer.kind == .over { makeItFit(exchange.answer) }
                                }.id(exchange.id)
                            }
                            if let answer = store.exchanges.last?.answer, answer.amount != nil {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        followUp("What about $150?")
                                        Button("Plan for it") {
                                            pendingPlan = .init(id: UUID().uuidString, title: "Plan for this purchase",
                                                                detail: "Save a note to review a \(MintAskStore.money(answer.amount ?? 0)) purchase. This does not change your budget.")
                                        }.buttonStyle(.bordered).tint(P.forest)
                                    }.pFont(MintAskToken.subtitle)
                                }
                            }
                        }
                        Color.clear.frame(height: 8).id("conversation-bottom")
                    }.padding(.horizontal, 18).padding(.top, 5).padding(.bottom, 12)
                }
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: store.exchanges.count) { _, _ in
                    withAnimation { proxy.scrollTo("conversation-bottom", anchor: .bottom) }
                }
                .safeAreaInset(edge: .bottom, spacing: 14) {
                    VStack(spacing: 24) {
                        if !store.exchanges.isEmpty {
                            MintAskComposer(text: $message, isFollowUp: true, send: send)
                                .focused($composerFocused).padding(.horizontal, 18)
                        }
                        PaevosTabBar(selection: $tab)
                    }.padding(.bottom, MintNavToken.inset)
                }
            }
        }
        .buttonStyle(.plain)
        .sheet(item: $pendingPlan) { plan in
            NavigationStack {
                PaevosPage {
                    VStack(alignment: .leading, spacing: 22) {
                        TabHeader(title: "Confirm plan")
                        Text(plan.title).pFont(MintAskToken.title, .medium)
                        Text(plan.detail).pFont(MintAskToken.body)
                        Text("Paevos never moves money. This saves a planning note only.")
                            .pFont(MintAskToken.subtitle, color: P.text2)
                        Button {
                            store.confirm(plan)
                            pendingPlan = nil
                            savedNotice = true
                        } label: { PrimaryButton(title: "Save planning note") }
                        Button("Cancel") { pendingPlan = nil }.pFont(MintAskToken.body, .medium)
                        Spacer()
                    }.padding(24)
                }
                .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { pendingPlan = nil } } }
            }.presentationDetents([.medium, .large])
        }
        .navigationDestination(isPresented: $showsHistory) {
            FinalRecentQuestions(store: store) { exchange in
                store.reopen(exchange)
                showsHistory = false
            }
        }
        .sheet(isPresented: $showsAfford) {
            FinalAffordSheet(store: store, initialAmount: amount) { value in
                showsAfford = false
                store.ask("Can I afford a \(MintAskStore.money(value)) purchase?", amount: value)
            }
        }
        .alert("Planning note saved", isPresented: $savedNotice) {
            Button("Done", role: .cancel) {}
        } message: { Text("You can find it in Recent questions. Your money and budget have not changed.") }
        .task {
            #if DEBUG
            guard store.exchanges.isEmpty else { return }
            let args = ProcessInfo.processInfo.arguments
            if args.contains("--ask-yes-v5") { store.ask("Can I afford a $90 dinner on Saturday?", amount: 90) }
            if args.contains("--ask-no-v5") { store.ask("Can I afford a $1,200 laptop?", amount: 1200) }
            if args.contains("--ask-why-v5") { store.ask("Why was Nov 8 so high?") }
            #endif
        }
        .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var conversationHeader: some View {
        HStack {
            RoundButton(systemName: "arrow.left") { store.clearConversation() }.accessibilityLabel("Back to Ask")
            Spacer()
            Text("Ask Paevos").pFont(MintAskToken.body, .medium)
            Spacer()
            RoundButton(systemName: "plus") { store.clearConversation() }.accessibilityLabel("New conversation")
        }.padding(.horizontal, 6)
    }

    private func followUp(_ title: String) -> some View {
        Button(title) { store.ask(title) }.buttonStyle(.bordered).tint(P.forest)
    }

    private func makeItFit(_ answer: MintAskAnswer) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Make it fit").pFont(19, .medium).padding(.horizontal, 6)
            MintAskCard {
                VStack(spacing: 0) {
                    ForEach(store.options(for: answer)) { option in
                        Button { pendingPlan = option } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(option.title).pFont(MintAskToken.body, .medium)
                                    Text(option.detail).pFont(MintAskToken.caption, color: P.text2)
                                }
                                Spacer()
                                Image(systemName: "chevron.right").foregroundStyle(P.text2)
                            }.padding(.vertical, 12)
                        }
                    }
                }
            }
            Text("Nothing changes until you choose an option and confirm.")
                .pFont(MintAskToken.caption, color: P.text2)
        }
    }

    private func send() {
        let question = message.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !question.isEmpty else { return }
        store.ask(question)
        message = ""
        composerFocused = false
    }
}
