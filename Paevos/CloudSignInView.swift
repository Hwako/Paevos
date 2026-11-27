import SwiftUI

struct CloudSignInView: View {
    @ObservedObject var cloud: PaevosCloudStore
    @Environment(\.dismiss) private var dismiss
    @State private var email = ""
    @State private var password = ""
    @State private var createAccount = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Email", text: $email).textContentType(.emailAddress)
                        .keyboardType(.emailAddress).textInputAutocapitalization(.never).autocorrectionDisabled()
                    SecureField("Password", text: $password).textContentType(createAccount ? .newPassword : .password)
                }
                Section {
                    Button(createAccount ? "Create account" : "Sign in") {
                        Task {
                            let address = email.trimmingCharacters(in: .whitespacesAndNewlines)
                            if createAccount { await cloud.signUp(email: address, password: password) }
                            else { await cloud.signIn(email: address, password: password) }
                            if cloud.userID != nil { password = ""; dismiss() }
                        }
                    }.disabled(cloud.isBusy || email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || password.isEmpty)
                    Button(createAccount ? "Already have an account? Sign in" : "Create an account") { createAccount.toggle(); cloud.message = nil }
                    if cloud.isBusy { ProgressView() }
                    if let message = cloud.message { Text(message).foregroundStyle(.secondary) }
                }
                Section { Text("Plans saved on this device stay on this device until you choose to move them.") }
            }
            .navigationTitle(createAccount ? "Create account" : "Sign in")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { Button("Done") { dismiss() } }
        }
    }
}
