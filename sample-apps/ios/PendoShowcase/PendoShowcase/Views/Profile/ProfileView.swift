import SwiftUI
import Pendo

struct ProfileView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var pendo: PendoService
    @EnvironmentObject private var shop: ShopStore
    @EnvironmentObject private var tasks: TaskStore
    @EnvironmentObject private var library: LibraryStore

    @State private var showEditProfile = false
    @State private var confirmSignOut = false

    var body: some View {
        NavigationStack {
            List {
                Section { header }

                Section {
                    HStack {
                        stat("\(shop.orders.count)", "Orders")
                        Divider()
                        stat("\(tasks.tasks.filter(\.isCompleted).count)", "Tasks done")
                        Divider()
                        stat("\(library.readArticles.count)", "Articles read")
                    }
                    .padding(.vertical, 6)
                }

                Section("Activity") {
                    NavigationLink { OrderHistoryView() } label: { Label("Order history", systemImage: "shippingbox") }
                    NavigationLink { FavoritesView() } label: { Label("Favorites", systemImage: "heart") }
                    NavigationLink { BookmarksView() } label: { Label("Bookmarks", systemImage: "bookmark") }
                }

                Section("App") {
                    NavigationLink { SettingsView() } label: { Label("Settings", systemImage: "gearshape") }
                        .pendoTag("profile-settings")
                    NavigationLink { HelpCenterView() } label: { Label("Help center", systemImage: "questionmark.circle") }
                        .pendoTag("profile-help")
                    NavigationLink { FeedbackView() } label: { Label("Send feedback", systemImage: "bubble.left.and.bubble.right") }
                        .pendoTag("profile-feedback")
                }

                Section {
                    NavigationLink { PendoConsoleView() } label: {
                        HStack {
                            Label("Pendo Console", systemImage: "waveform.path.ecg")
                            Spacer()
                            StatusDot(status: pendo.status)
                        }
                    }
                    .pendoTag("profile-pendo-console")
                    NavigationLink { UIKitLabView().navigationTitle("UIKit Lab").ignoresSafeArea(edges: .bottom) } label: { Label("UIKit Lab", systemImage: "square.stack.3d.up") }
                        .pendoTag("profile-uikit-lab")
                    NavigationLink { AboutView() } label: { Label("About", systemImage: "info.circle") }
                } header: {
                    Text("Developer")
                } footer: {
                    Text("Inspect SDK calls, track custom events, control guides and test UIKit integration.")
                }

                Section {
                    Button(appState.isGuest ? "Sign in or create account" : "Sign out", role: appState.isGuest ? nil : .destructive) {
                        if appState.isGuest { appState.signOut() } else { confirmSignOut = true }
                    }
                    .pendoTag("profile-sign-out")
                }
            }
            .navigationTitle("Profile")
            .navigationDestination(for: ShopRoute.self) { route in
                if case .product(let product) = route { ProductDetailView(product: product) }
            }
            .navigationDestination(for: Article.self) { ArticleDetailView(article: $0) }
            .sheet(isPresented: $showEditProfile) { EditProfileView() }
            .confirmationDialog("Sign out?", isPresented: $confirmSignOut, titleVisibility: .visible) {
                Button("Sign out", role: .destructive) { appState.signOut() }
            } message: {
                Text("This ends your Pendo session. Your local data stays on this device.")
            }
        }
    }

    private var header: some View {
        HStack(spacing: 14) {
            AvatarView(initials: appState.currentUser?.initials ?? "G", size: 64)
            VStack(alignment: .leading, spacing: 4) {
                Text(appState.currentUser?.name ?? "Guest").font(.title3.bold())
                Text(appState.currentUser?.email ?? "Anonymous visitor").font(.subheadline).foregroundStyle(.secondary)
                if let user = appState.currentUser {
                    HStack(spacing: 6) {
                        Badge(text: user.role.rawValue, color: .blue)
                        Badge(text: user.plan.rawValue)
                        Text(user.accountName).font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
            // Personal details are masked in Session Replay.
            .applyPendoSRPrivacy(.mask)
            Spacer()
            if appState.currentUser != nil {
                Button("Edit") { showEditProfile = true }
                    .buttonStyle(.borderless)
                    .pendoTag("profile-edit")
            }
        }
        .padding(.vertical, 6)
    }

    private func stat(_ value: String, _ title: String) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.title3.bold())
            Text(title).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct StatusDot: View {
    let status: PendoService.Status

    var color: Color {
        switch status {
        case .connected: return .green
        case .connecting: return .yellow
        case .failed: return .red
        case .notConfigured: return .gray
        }
    }

    var body: some View {
        HStack(spacing: 6) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(status.label).font(.caption).foregroundStyle(.secondary)
        }
    }
}

struct EditProfileView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var draft: User?

    var body: some View {
        NavigationStack {
            Form {
                if let binding = Binding($draft) {
                    Section("Profile") {
                        TextField("Full name", text: binding.name)
                        LabeledContent("Email", value: binding.wrappedValue.email)
                    }
                    .applyPendoSRPrivacy(.mask)
                    Section("Workspace") {
                        TextField("Company", text: binding.accountName)
                        Picker("Role", selection: binding.role) {
                            ForEach(User.Role.allCases) { Text($0.rawValue).tag($0) }
                        }
                        Picker("Plan", selection: binding.plan) {
                            ForEach(User.Plan.allCases) { Text($0.rawValue).tag($0) }
                        }
                    }
                    Section {
                        Text("Saving sends the new values to Pendo with setVisitorData and setAccountData, so segments update right away.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Edit profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if let draft { appState.updateProfile(draft) }
                        dismiss()
                    }
                    .pendoTag("edit-profile-save")
                }
            }
            .onAppear { if draft == nil { draft = appState.currentUser } }
        }
    }
}

struct AboutView: View {
    private var appVersion: String {
        let info = Bundle.main.infoDictionary
        return "\(info?["CFBundleShortVersionString"] as? String ?? "?") (\(info?["CFBundleVersion"] as? String ?? "?"))"
    }

    var body: some View {
        List {
            Section {
                VStack(spacing: 10) {
                    Image(systemName: "chart.bar.doc.horizontal.fill")
                        .font(.system(size: 40))
                        .foregroundStyle(.white)
                        .frame(width: 80, height: 80)
                        .background(LinearGradient.brand, in: RoundedRectangle(cornerRadius: 20))
                    Text("Pendo Showcase").font(.title2.bold())
                    Text("Version \(appVersion)").foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical)
            }
            Section("Built with") {
                LabeledContent("UI", value: "SwiftUI + UIKit")
                LabeledContent("Analytics & guides", value: "Pendo Mobile SDK")
                LabeledContent("Minimum iOS", value: "16.0")
            }
            Section("Links") {
                Link("Pendo Mobile SDK on GitHub", destination: URL(string: "https://github.com/pendo-io/pendo-mobile-sdk")!)
                Link("iOS API documentation", destination: URL(string: "https://github.com/pendo-io/pendo-mobile-sdk/blob/master/api-documentation/native-ios-apis.md")!)
                Link("Pendo Help Center", destination: URL(string: "https://support.pendo.io")!)
            }
        }
        .navigationTitle("About")
    }
}
