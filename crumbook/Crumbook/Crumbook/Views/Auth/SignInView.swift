import SwiftUI

/// Passwordless sign-in: email, then a 6-digit code (Supabase Auth email OTP). No texting service needed in the MVP.
struct SignInView: View {
    @Environment(BakeryStore.self) private var store
    @State private var contact = ""
    @State private var isNewBakery = false
    @State private var codeSent = false
    @State private var code = ""
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    VStack(alignment: .leading, spacing: 12) {
                        Image(systemName: "birthday.cake")
                            .font(.system(size: 30, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 64, height: 64)
                            .background(Theme.accent, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        Text("Crumbook").font(.largeTitle.weight(.bold))
                        Text("Custom orders, deposits and pickups for home bakers.")
                            .font(.body)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 40)

                    if !codeSent {
                        VStack(alignment: .leading, spacing: 14) {
                            TextField("Email address", text: $contact)
                                .keyboardType(.emailAddress)
                                .textContentType(.emailAddress)
                                .autocorrectionDisabled()
                                .textInputAutocapitalization(.never)
                                .focused($focused)
                                .padding(14)
                                .background(Theme.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                            Button("Send code") {
                                withAnimation { codeSent = true }
                            }
                            .buttonStyle(PrimaryButtonStyle())
                            .disabled(!contact.contains("@"))
                            .opacity(contact.contains("@") ? 1 : 0.5)

                            Text("We'll email you a 6-digit code. No password needed.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)

                            Toggle(isOn: $isNewBakery) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("I'm new to Crumbook").font(.subheadline.weight(.semibold))
                                    Text("Set up a new bakery after signing in").font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            .padding(.top, 8)
                        }
                    } else {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("Enter the code sent to \(contact)")
                                .font(.headline)
                            TextField("6-digit code", text: $code)
                                .keyboardType(.numberPad)
                                .textContentType(.oneTimeCode)
                                .font(.title2.monospacedDigit())
                                .padding(14)
                                .background(Theme.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            Button("Verify and continue") {
                                withAnimation {
                                    // In production Supabase tells us whether this email already has a bakery.
                                    if isNewBakery {
                                        store.startNewBakery(email: contact)
                                    } else {
                                        store.isSignedIn = true
                                    }
                                }
                            }
                            .buttonStyle(PrimaryButtonStyle())
                            .disabled(code.count != 6)
                            .opacity(code.count != 6 ? 0.5 : 1)
                            Button("Use a different email") {
                                withAnimation { codeSent = false; code = "" }
                            }
                            .font(.subheadline)
                        }
                    }

                    Spacer(minLength: 20)
                    Text("By continuing you agree to the Terms of Service and Privacy Policy.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(24)
            }
            .background(Theme.background)
        }
    }
}

#Preview {
    SignInView().environment(BakeryStore())
}
