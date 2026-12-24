import SwiftUI
import Pendo

struct SettingsView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var pendo: PendoService
    @EnvironmentObject private var shop: ShopStore
    @EnvironmentObject private var tasks: TaskStore
    @EnvironmentObject private var library: LibraryStore

    @AppStorage("settings.pushEnabled") private var pushEnabled = true
    @AppStorage("settings.emailDigest") private var emailDigest = false
    @AppStorage("settings.orderUpdates") private var orderUpdates = true
    @AppStorage("settings.haptics") private var haptics = true
    @AppStorage("settings.language") private var language = "English"
    @AppStorage("flags.newCheckout") private var newCheckout = true
    @AppStorage("flags.aiSuggestions") private var aiSuggestions = false
    @AppStorage("flags.compactLists") private var compactLists = false
    @AppStorage("settings.analyticsConsent") private var analyticsConsent = true

    @State private var confirmReset = false
    @State private var toast: String?

    private let languages = ["English", "Español", "Français", "Deutsch", "日本語"]

    var body: some View {
        Form {
            Section("Appearance") {
                Picker("Theme", selection: Binding(get: { appState.theme }, set: { appState.setTheme($0) })) {
                    ForEach(AppState.Theme.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .pendoTag("settings-theme")
                Picker("Language", selection: $language) {
                    ForEach(languages, id: \.self) { Text($0) }
                }
                .pendoTag("settings-language")
                Toggle("Haptic feedback", isOn: $haptics)
            }

            Section("Notifications") {
                Toggle("Push notifications", isOn: $pushEnabled).pendoTag("settings-push")
                Toggle("Order updates", isOn: $orderUpdates).disabled(!pushEnabled)
                Toggle("Weekly email digest", isOn: $emailDigest)
            }

            Section {
                flagToggle("New checkout experience", key: "new_checkout", isOn: $newCheckout)
                flagToggle("AI task suggestions", key: "ai_suggestions", isOn: $aiSuggestions)
                flagToggle("Compact lists", key: "compact_lists", isOn: $compactLists)
            } header: {
                Text("Beta features")
            } footer: {
                Text("Toggling a flag sends a track event and updates visitor metadata, so you can target guides at beta users.")
            }

            Section {
                Toggle("Share usage analytics", isOn: $analyticsConsent)
                    .pendoTag("settings-analytics-consent")
                    .onChange(of: analyticsConsent) { granted in
                        // A simple consent model: pause guides and end the session when the user opts out.
                        if granted {
                            pendo.resumeGuides()
                            appState.restoreSession()
                        } else {
                            pendo.pauseGuides(dismissVisible: true)
                            pendo.endSession()
                        }
                    }
            } header: {
                Text("Privacy")
            } footer: {
                Text("Turning this off ends the Pendo session and pauses guides until you turn it back on.")
            }

            Section {
                Button("Reset demo data", role: .destructive) { confirmReset = true }
                    .pendoTag("settings-reset")
            } footer: {
                Text("Restores starter tasks and clears your cart, orders, favorites and bookmarks.")
            }
        }
        .navigationTitle("Settings")
        .toast($toast)
        .confirmationDialog("Reset all demo data?", isPresented: $confirmReset, titleVisibility: .visible) {
            Button("Reset", role: .destructive) {
                shop.reset(); tasks.reset(); library.reset()
                toast = "Demo data reset"
            }
        }
    }

    private func flagToggle(_ title: String, key: String, isOn: Binding<Bool>) -> some View {
        Toggle(title, isOn: isOn)
            .pendoTag("settings-flag-\(key)")
            .onChange(of: isOn.wrappedValue) { value in
                pendo.track(.featureFlagToggled(name: key, isOn: value))
                pendo.setVisitorData(["flag_\(key)": value])
            }
    }
}
