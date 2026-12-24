import SwiftUI
import UIKit
import Pendo

/// An in-app console for exercising and inspecting the Pendo SDK.
struct PendoConsoleView: View {
    @EnvironmentObject private var pendo: PendoService
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss

    /// True when shown as a sheet (from Home); pushed instances use the back button instead.
    var showsDoneButton = false

    // Track event composer
    @State private var eventName = "Console Test Event"
    @State private var properties: [KeyValue] = [KeyValue(key: "source", value: "pendo_console")]

    // Metadata composer
    @State private var metadataTarget: MetadataTarget = .visitor
    @State private var metadata: [KeyValue] = [KeyValue(key: "favorite_color", value: "pink")]

    // Guides
    @State private var dismissOnPause = true

    // Launch settings (applied on next launch)
    @State private var appKeyOverride = ""
    @State private var offlineMode = false
    @State private var disableTextCollection = false

    @State private var toast: String?

    enum MetadataTarget: String, CaseIterable, Identifiable {
        case visitor = "Visitor", account = "Account"
        var id: String { rawValue }
    }

    var body: some View {
        Form {
            statusSection
            sessionSection
            trackSection
            metadataSection
            guidesSection
            launchSection
            logSection
        }
        .navigationTitle("Pendo Console")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if showsDoneButton {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { UIPasteboard.general.string = diagnostics; toast = "Diagnostics copied" } label: {
                    Image(systemName: "doc.on.doc")
                }
                .accessibilityLabel("Copy diagnostics")
            }
        }
        .toast($toast)
        .onAppear {
            appKeyOverride = pendo.savedAppKeyOverride
            offlineMode = pendo.config.offlineMode
            disableTextCollection = pendo.config.disableTextCollectionSwiftUI
        }
        .trackPage(pageId: "pendo-console")
    }

    // MARK: Sections

    private var statusSection: some View {
        Section("Status") {
            LabeledContent("SDK") { StatusDot(status: pendo.status) }
            LabeledContent("API key", value: maskedKey)
            LabeledContent("Key source", value: pendo.config.source.rawValue)
            LabeledContent("Pairing scheme") {
                Text(pendo.config.isPairingConfigured ? (pendo.config.schemeId ?? "") : "Not configured")
                    .foregroundStyle(pendo.config.isPairingConfigured ? .primary : Color.orange)
            }
            LabeledContent("Session", value: pendo.isSessionActive ? "Active" : "None")
            LabeledContent("Visitor ID", value: pendo.sdkVisitorId ?? pendo.sessionVisitorId ?? (pendo.isSessionActive ? "anonymous" : "—"))
            LabeledContent("Account ID", value: pendo.sdkAccountId ?? pendo.sessionAccountId ?? "—")
            LabeledContent("Device ID") {
                Text(pendo.deviceId).font(.caption.monospaced()).lineLimit(1).truncationMode(.middle)
            }
            Toggle("Debug logs", isOn: Binding(get: { pendo.config.debugMode }, set: { pendo.setDebugMode($0) }))
                .pendoTag("console-debug-toggle")
        }
    }

    private var sessionSection: some View {
        Section {
            if let user = appState.currentUser {
                Button { pendo.startSession(for: user); toast = "Session started" } label: {
                    Label("Start session as \(user.firstName)", systemImage: "person.crop.circle.badge.checkmark")
                }
            }
            Button { pendo.startAnonymousSession(); toast = "Anonymous session started" } label: {
                Label("Start anonymous session", systemImage: "person.crop.circle.badge.questionmark")
            }
            Button(role: .destructive) { pendo.endSession(); toast = "Session ended" } label: {
                Label("End session", systemImage: "stop.circle")
            }
        } header: {
            Text("Session")
        } footer: {
            Text("startSession can be called repeatedly to switch between anonymous and identified visitors.")
        }
    }

    private var trackSection: some View {
        Section("Track event") {
            TextField("Event name", text: $eventName)
                .autocorrectionDisabled()
            KeyValueEditor(items: $properties, addTitle: "Add property")
            Button {
                pendo.track(.custom(name: eventName.trimmingCharacters(in: .whitespaces), properties: KeyValue.dictionary(properties)))
                toast = "Sent “\(eventName)”"
            } label: {
                Label("Send track event", systemImage: "paperplane.fill")
            }
            .disabled(eventName.trimmingCharacters(in: .whitespaces).isEmpty)
            .pendoTag("console-send-track")
        }
    }

    private var metadataSection: some View {
        Section {
            Picker("Target", selection: $metadataTarget) {
                ForEach(MetadataTarget.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            KeyValueEditor(items: $metadata, addTitle: "Add field")
            Button {
                let data = KeyValue.dictionary(metadata)
                if metadataTarget == .visitor { pendo.setVisitorData(data) } else { pendo.setAccountData(data) }
                toast = "\(metadataTarget.rawValue) metadata sent"
            } label: {
                Label("Send \(metadataTarget.rawValue.lowercased()) metadata", systemImage: "tray.and.arrow.up.fill")
            }
            .disabled(!pendo.isSessionActive)
        } header: {
            Text("Metadata")
        } footer: {
            Text("Numbers and true/false are sent as typed values. Fields must exist in Pendo's metadata schema to be used in segments.")
        }
    }

    private var guidesSection: some View {
        Section("Guides") {
            Toggle("Dismiss visible guides on pause", isOn: $dismissOnPause)
            if pendo.guidesPaused {
                Button { pendo.resumeGuides(); toast = "Guides resumed" } label: { Label("Resume guides", systemImage: "play.circle") }
            } else {
                Button { pendo.pauseGuides(dismissVisible: dismissOnPause); toast = "Guides paused" } label: {
                    Label("Pause guides", systemImage: "pause.circle")
                }
            }
            Button { pendo.dismissVisibleGuides(); toast = "Visible guides dismissed" } label: {
                Label("Dismiss visible guides", systemImage: "xmark.circle")
            }
            Button { pendo.screenContentChanged(); toast = "Screen rescan requested" } label: {
                Label("Rescan current screen", systemImage: "arrow.clockwise")
            }
        }
    }

    private var launchSection: some View {
        Section {
            TextField("API key override", text: $appKeyOverride, axis: .vertical)
                .font(.caption.monospaced())
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .lineLimit(1...4)
            Toggle("Offline mode (SDK 3.15+)", isOn: $offlineMode)
            Toggle("Disable SwiftUI text collection", isOn: $disableTextCollection)
            Button {
                pendo.saveLaunchSettings(appKeyOverride: appKeyOverride, offlineMode: offlineMode, disableTextCollection: disableTextCollection)
                toast = "Saved — relaunch to apply"
            } label: {
                Label("Save launch settings", systemImage: "square.and.arrow.down")
            }
        } header: {
            Text("Launch settings")
        } footer: {
            Text("The SDK reads these once, when setup runs. Quit and relaunch the app to apply. Leave the key empty to use Config/Pendo.xcconfig.")
        }
    }

    private var logSection: some View {
        Section {
            if pendo.log.isEmpty {
                Text("No SDK activity yet.").foregroundStyle(.secondary)
            }
            ForEach(pendo.log.prefix(5)) { LogRow(entry: $0) }
            NavigationLink("Full activity log (\(pendo.log.count))") { EventLogView() }
        } header: {
            Text("Recent activity")
        }
    }

    // MARK: Helpers

    private var maskedKey: String {
        guard let key = pendo.config.appKey else { return "Missing" }
        return key.count > 10 ? "\(key.prefix(4))…\(key.suffix(6))" : "••••"
    }

    private var diagnostics: String {
        """
        Pendo Showcase diagnostics
        SDK status: \(pendo.status.label)
        Key source: \(pendo.config.source.rawValue)
        Pairing configured: \(pendo.config.isPairingConfigured)
        Session active: \(pendo.isSessionActive)
        Offline mode: \(pendo.config.offlineMode)
        Debug: \(pendo.config.debugMode)
        iOS: \(UIDevice.current.systemVersion) on \(UIDevice.current.model)
        Recent: \(pendo.log.prefix(10).map { "[\($0.kind.rawValue)] \($0.title)" }.joined(separator: " | "))
        """
    }
}

// MARK: - Key/value editor

struct KeyValue: Identifiable, Hashable {
    let id = UUID()
    var key: String
    var value: String

    /// Converts text values to Bool / Int / Double when they look like one.
    static func dictionary(_ items: [KeyValue]) -> [String: Any] {
        var result: [String: Any] = [:]
        for item in items {
            let key = item.key.trimmingCharacters(in: .whitespaces)
            guard !key.isEmpty else { continue }
            let raw = item.value.trimmingCharacters(in: .whitespaces)
            if let bool = Bool(raw.lowercased()) {
                result[key] = bool
            } else if let int = Int(raw) {
                result[key] = int
            } else if let double = Double(raw) {
                result[key] = double
            } else {
                result[key] = raw
            }
        }
        return result
    }
}

struct KeyValueEditor: View {
    @Binding var items: [KeyValue]
    let addTitle: String

    var body: some View {
        ForEach($items) { $item in
            HStack {
                TextField("key", text: $item.key)
                    .font(.callout.monospaced())
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                Divider()
                TextField("value", text: $item.value)
                    .font(.callout.monospaced())
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                Button {
                    items.removeAll { $0.id == item.id }
                } label: {
                    Image(systemName: "minus.circle.fill").foregroundStyle(.red)
                }
                .buttonStyle(.borderless)
                .accessibilityLabel("Remove field")
            }
        }
        Button { items.append(KeyValue(key: "", value: "")) } label: {
            Label(addTitle, systemImage: "plus")
        }
    }
}
