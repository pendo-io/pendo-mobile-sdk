import SwiftUI
import Pendo

struct LoginView: View {
    @EnvironmentObject private var appState: AppState

    @State private var name = ""
    @State private var email = ""
    @State private var company = ""
    @State private var password = ""
    @State private var role: User.Role = .member
    @State private var plan: User.Plan = .pro
    @State private var mode: Mode = .signIn
    @State private var showError = false
    @FocusState private var focusedField: Field?

    enum Mode: String, CaseIterable, Identifiable {
        case signIn = "Sign in", signUp = "Create account"
        var id: String { rawValue }
    }

    enum Field { case name, email, company, password }

    private var isEmailValid: Bool {
        let parts = email.split(separator: "@")
        return parts.count == 2 && parts[1].contains(".")
    }

    private var canSubmit: Bool {
        isEmailValid && password.count >= 4 && (mode == .signIn || !name.trimmingCharacters(in: .whitespaces).isEmpty)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    header

                    Picker("Mode", selection: $mode) {
                        ForEach(Mode.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .pendoTag("login-mode-picker")

                    form

                    Button(mode.rawValue, action: submit)
                        .buttonStyle(PrimaryButtonStyle(isEnabled: canSubmit))
                        .disabled(!canSubmit)
                        .pendoTag("login-submit")

                    personas

                    Button("Continue as guest") { appState.continueAsGuest() }
                        .buttonStyle(SecondaryButtonStyle())
                        .pendoTag("login-guest")

                    Text("Guests start an anonymous Pendo session. Signing in starts an identified session with visitor and account metadata.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(24)
            }
            .background(Color.screenBackground.ignoresSafeArea())
            .scrollDismissesKeyboard(.interactively)
            .alert("Check your details", isPresented: $showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Enter a valid email and a password with at least 4 characters.")
            }
        }
    }

    private var header: some View {
        VStack(spacing: 10) {
            Image(systemName: "chart.bar.doc.horizontal.fill")
                .font(.system(size: 44))
                .foregroundStyle(.white)
                .frame(width: 84, height: 84)
                .background(LinearGradient.brand, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            Text("Pendo Showcase").font(.largeTitle.bold())
            Text("Sign in to sync your tasks, orders and bookmarks.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.top, 12)
    }

    @ViewBuilder
    private var form: some View {
        VStack(spacing: 12) {
            if mode == .signUp {
                field("Full name", text: $name, symbol: "person", field: .name)
                    .textContentType(.name)
                field("Company", text: $company, symbol: "building.2", field: .company)
                    .textContentType(.organizationName)
                HStack {
                    Picker("Role", selection: $role) {
                        ForEach(User.Role.allCases) { Text($0.rawValue).tag($0) }
                    }
                    Picker("Plan", selection: $plan) {
                        ForEach(User.Plan.allCases) { Text($0.rawValue).tag($0) }
                    }
                }
                .pickerStyle(.menu)
                .frame(maxWidth: .infinity)
                .card(padding: 6)
            }
            field("Email", text: $email, symbol: "envelope", field: .email)
                .textContentType(.emailAddress)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            HStack {
                Image(systemName: "lock").foregroundStyle(.secondary).frame(width: 22)
                SecureField("Password", text: $password)
                    .textContentType(mode == .signUp ? .newPassword : .password)
                    .focused($focusedField, equals: .password)
                    .submitLabel(.go)
                    .onSubmit(submit)
            }
            .card(padding: 14)
            // Passwords are always masked by the SDK's safety rail; blocking also drops taps on the field.
            .applyPendoSRPrivacy(.block)
        }
    }

    private func field(_ title: String, text: Binding<String>, symbol: String, field: Field) -> some View {
        HStack {
            Image(systemName: symbol).foregroundStyle(.secondary).frame(width: 22)
            TextField(title, text: text)
                .focused($focusedField, equals: field)
                .submitLabel(.next)
        }
        .card(padding: 14)
    }

    private var personas: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Quick demo personas").font(.footnote.weight(.semibold)).foregroundStyle(.secondary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(User.demoPersonas) { persona in
                        Button {
                            appState.signIn(persona, method: "demo_persona")
                        } label: {
                            HStack(spacing: 10) {
                                AvatarView(initials: persona.initials, size: 36)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(persona.name).font(.subheadline.bold())
                                    Text("\(persona.role.rawValue) · \(persona.plan.rawValue)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .card(padding: 12)
                        }
                        .buttonStyle(.plain)
                        .pendoTag("login-persona-\(persona.role.rawValue.lowercased())")
                    }
                }
                .padding(.vertical, 4)
            }
        }
    }

    private func submit() {
        guard canSubmit else { showError = true; return }
        let displayName = mode == .signUp ? name : email.split(separator: "@").first.map { String($0).capitalized } ?? email
        let user = User.make(name: displayName, email: email, company: company, role: role, plan: plan)
        appState.signIn(user, method: mode == .signUp ? "sign_up" : "email")
    }
}
