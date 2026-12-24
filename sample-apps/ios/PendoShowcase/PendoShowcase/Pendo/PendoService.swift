import Combine
import Foundation
import Pendo

/// Single entry point for every Pendo SDK call in the app.
///
/// Views never talk to `PendoManager` directly (except for SwiftUI modifiers such as
/// `.pendoTag`, `.trackPage` and `.applyPendoSRPrivacy`). Routing calls through this
/// service lets the app:
///  - run safely when no API key is configured (calls become no-ops and are logged),
///  - show a live log of everything sent to Pendo in the in-app Pendo Console,
///  - expose SDK status (connected / error) driven by Pendo's NSNotifications.
@MainActor
final class PendoService: ObservableObject {
    static let shared = PendoService()

    enum Status: Equatable {
        case notConfigured
        case connecting
        case connected
        case failed

        var label: String {
            switch self {
            case .notConfigured: return "Not configured"
            case .connecting: return "Connecting…"
            case .connected: return "Connected"
            case .failed: return "Connection error"
            }
        }
    }

    @Published private(set) var config: PendoConfig = .load()
    @Published private(set) var status: Status = .notConfigured
    @Published private(set) var log: [PendoLogEntry] = []
    @Published private(set) var guidesPaused = false
    @Published private(set) var sessionVisitorId: String? = nil
    @Published private(set) var sessionAccountId: String? = nil
    @Published private(set) var isSessionActive = false

    private var isSetUp = false
    private var observers: [NSObjectProtocol] = []

    private init() {}

    // MARK: - Setup

    /// Call once on launch, from `application(_:didFinishLaunchingWithOptions:)`.
    func configure() {
        guard !isSetUp else { return }
        config = .load()
        observeSDKNotifications()

        guard let appKey = config.appKey else {
            status = .notConfigured
            record(.warning, "setup skipped", detail: "No Pendo API key. Add PENDO_APP_KEY to Config/Pendo.xcconfig or paste one in the Pendo Console.")
            return
        }

        // Debug logs must be enabled before `setup` to capture the whole initialization.
        PendoManager.shared().setDebugMode(config.debugMode)

        let options = PendoOptions()
        options.offlineMode = config.offlineMode
        if config.disableTextCollectionSwiftUI {
            options.configs = ["enableTextCollectionSwiftUI": false]
        }

        PendoManager.shared().setup(appKey, with: options)
        isSetUp = true
        status = .connecting
        record(.sdk, "setup", detail: "key …\(appKey.suffix(6)) from \(config.source.rawValue); offlineMode=\(config.offlineMode); debug=\(config.debugMode)")
    }

    // MARK: - Sessions

    /// Starts an identified session. Safe to call repeatedly (e.g. after switching users).
    func startSession(for user: User) {
        let visitorData: [String: Any] = [
            "full_name": user.name,
            "email": user.email,
            "role": user.role.rawValue,
            "plan": user.plan.rawValue,
            "signup_date": ISO8601DateFormatter().string(from: user.joinedAt),
            "app_theme": UserDefaults.standard.string(forKey: "settings.theme") ?? "system",
        ]
        let accountData: [String: Any] = [
            "name": user.accountName,
            "tier": user.plan.tier,
            "plan": user.plan.rawValue,
            "seats": user.plan.seats,
        ]
        startSession(visitorId: user.id, accountId: user.accountId, visitorData: visitorData, accountData: accountData)
    }

    /// Anonymous visitor: pass nil (or "") as the visitor ID.
    func startAnonymousSession() {
        startSession(visitorId: nil, accountId: nil, visitorData: nil, accountData: nil)
    }

    private func startSession(visitorId: String?, accountId: String?, visitorData: [String: Any]?, accountData: [String: Any]?) {
        isSessionActive = true
        sessionVisitorId = visitorId
        sessionAccountId = accountId
        guard isSetUp else {
            record(.warning, "startSession (no-op)", detail: "visitor=\(visitorId ?? "anonymous")")
            return
        }
        PendoManager.shared().startSession(visitorId, accountId: accountId, visitorData: visitorData, accountData: accountData)
        record(.sdk, "startSession", detail: "visitor=\(visitorId ?? "anonymous") account=\(accountId ?? "-")")
    }

    func endSession() {
        isSessionActive = false
        sessionVisitorId = nil
        sessionAccountId = nil
        guard isSetUp else { record(.warning, "endSession (no-op)"); return }
        PendoManager.shared().endSession()
        record(.sdk, "endSession")
    }

    func setVisitorData(_ data: [String: Any]) {
        guard isSetUp else { record(.warning, "setVisitorData (no-op)", detail: describe(data)); return }
        PendoManager.shared().setVisitorData(data)
        record(.sdk, "setVisitorData", detail: describe(data))
    }

    func setAccountData(_ data: [String: Any]) {
        guard isSetUp else { record(.warning, "setAccountData (no-op)", detail: describe(data)); return }
        PendoManager.shared().setAccountData(data)
        record(.sdk, "setAccountData", detail: describe(data))
    }

    // MARK: - Track events

    func track(_ event: AnalyticsEvent) {
        track(event.name, properties: event.properties)
    }

    func track(_ name: String, properties: [String: Any] = [:]) {
        guard isSetUp else {
            record(.warning, "track \"\(name)\" (no-op)", detail: describe(properties))
            return
        }
        PendoManager.shared().track(name, properties: properties.isEmpty ? nil : properties)
        record(.track, name, detail: describe(properties))
    }

    // MARK: - Guides

    func pauseGuides(dismissVisible: Bool) {
        guard isSetUp else { return }
        PendoManager.shared().pauseGuides(dismissVisible)
        guidesPaused = true
        record(.sdk, "pauseGuides", detail: "dismissGuides=\(dismissVisible)")
    }

    func resumeGuides() {
        guard isSetUp else { return }
        PendoManager.shared().resumeGuides()
        guidesPaused = false
        record(.sdk, "resumeGuides")
    }

    func dismissVisibleGuides() {
        guard isSetUp else { return }
        PendoManager.shared().dismissVisibleGuides()
        record(.sdk, "dismissVisibleGuides")
    }

    /// Ask the SDK to rescan the current screen, e.g. after content appears without navigation.
    func screenContentChanged() {
        guard isSetUp else { return }
        PendoManager.shared().screenContentChanged()
        record(.sdk, "screenContentChanged")
    }

    // MARK: - Pairing mode (tagging & guide testing)

    /// Returns true when the URL was a Pendo pairing link and was handed to the SDK.
    @discardableResult
    func handle(url: URL) -> Bool {
        guard let scheme = url.scheme, scheme.range(of: "pendo") != nil else { return false }
        PendoManager.shared().initWith(url)
        record(.sdk, "initWith(url)", detail: "pairing scheme=\(scheme)")
        return true
    }

    // MARK: - Diagnostics

    var deviceId: String {
        guard isSetUp else { return "—" }
        return PendoManager.shared().getDeviceId()
    }

    var sdkVisitorId: String? { isSetUp ? PendoManager.shared().visitorId : nil }
    var sdkAccountId: String? { isSetUp ? PendoManager.shared().accountId : nil }

    func setDebugMode(_ enabled: Bool) {
        UserDefaults.standard.set(enabled, forKey: PendoConfig.DefaultsKey.debugMode)
        if isSetUp { PendoManager.shared().setDebugMode(enabled) }
        config = .load()
        record(.sdk, "setDebugMode", detail: "\(enabled)")
    }

    /// Persisted settings that the SDK only reads during `setup`; they apply on the next launch.
    func saveLaunchSettings(appKeyOverride: String?, offlineMode: Bool, disableTextCollection: Bool) {
        let defaults = UserDefaults.standard
        let trimmed = appKeyOverride?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if trimmed.isEmpty {
            defaults.removeObject(forKey: PendoConfig.DefaultsKey.appKeyOverride)
        } else {
            defaults.set(trimmed, forKey: PendoConfig.DefaultsKey.appKeyOverride)
        }
        defaults.set(offlineMode, forKey: PendoConfig.DefaultsKey.offlineMode)
        defaults.set(disableTextCollection, forKey: PendoConfig.DefaultsKey.disableTextCollection)
        record(.info, "Launch settings saved", detail: "Relaunch the app to apply them.")
    }

    var savedAppKeyOverride: String {
        UserDefaults.standard.string(forKey: PendoConfig.DefaultsKey.appKeyOverride) ?? ""
    }

    func clearLog() { log.removeAll() }

    // MARK: - Private

    private func observeSDKNotifications() {
        let center = NotificationCenter.default
        observers.append(center.addObserver(forName: .pndDidSuccessfullyInitializeSDK, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in
                self?.status = .connected
                self?.record(.info, "SDK initialized", detail: "Analytics recording started and guides are ready.")
            }
        })
        observers.append(center.addObserver(forName: .pndErrorInitializeSDK, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in
                self?.status = .failed
                self?.record(.error, "SDK initialization failed", detail: "Check the API key and network connection.")
            }
        })
    }

    private func record(_ kind: PendoLogEntry.Kind, _ title: String, detail: String? = nil) {
        log.insert(PendoLogEntry(kind: kind, title: title, detail: detail), at: 0)
        if log.count > 300 { log.removeLast(log.count - 300) }
    }

    private func describe(_ dict: [String: Any]) -> String? {
        guard !dict.isEmpty else { return nil }
        return dict.keys.sorted().map { "\($0)=\(dict[$0].map { "\($0)" } ?? "nil")" }.joined(separator: ", ")
    }
}

struct PendoLogEntry: Identifiable {
    enum Kind: String {
        case sdk = "SDK"
        case track = "TRACK"
        case info = "INFO"
        case warning = "WARN"
        case error = "ERROR"
    }

    let id = UUID()
    let date = Date()
    let kind: Kind
    let title: String
    let detail: String?
}
