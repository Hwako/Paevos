import SwiftUI

struct CloudSignInView: View {
    @ObservedObject var cloud: PaevosCloudStore
    @Environment(\.dismiss) private var dismiss
    @State private var email = ""
    @State private var password = ""
    @State private var createAccount = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                HandoffSheetHeader(title: createAccount ? "Create account" : "Sign in")
                HandoffMark(branded: true)
                HandoffOnboardingTitle(title: createAccount ? "Your money.\nYour space." : "Welcome back.", subtitle: "Sign in securely with your email.")
                VStack(alignment: .leading, spacing: 10) {
                    HandoffLabel(title: "EMAIL")
                    TextField("you@example.com", text: $email).textContentType(.emailAddress)
                        .keyboardType(.emailAddress).textInputAutocapitalization(.never).autocorrectionDisabled()
                        .padding(16).handoffSurface(radius: Handoff.fieldRadius)
                    HandoffLabel(title: "PASSWORD").padding(.top, 10)
                    SecureField("Password", text: $password).textContentType(createAccount ? .newPassword : .password)
                        .padding(16).handoffSurface(radius: Handoff.fieldRadius)
                }
                HandoffPrimaryButton(title: createAccount ? "Create account" : "Sign in") {
                    Task {
                        let address = email.trimmingCharacters(in: .whitespacesAndNewlines)
                        if createAccount { await cloud.signUp(email: address, password: password) }
                        else { await cloud.signIn(email: address, password: password) }
                        if cloud.userID != nil { password = ""; dismiss() }
                    }
                }.disabled(cloud.isBusy || email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || password.isEmpty)
                Button(createAccount ? "Already have an account? Sign in" : "Create an account") {
                    createAccount.toggle(); cloud.message = nil
                }.font(Handoff.body).frame(minHeight: 44)
                if cloud.isBusy { ProgressView() }
                if let message = cloud.message { Text(message).font(Handoff.body).foregroundStyle(.secondary) }
                Text("Device-only plans stay separate from cloud plans. Signing in does not move or merge your records.")
                    .font(Handoff.caption).foregroundStyle(.secondary)
            }.padding(Handoff.margin)
        }.background(Handoff.background).scrollDismissesKeyboard(.interactively)
    }
}
