import Foundation

/// Resolves the Pendo configuration for the app.
///
/// Priority (highest first):
/// 1. A key pasted at runtime in Profile > Pendo Console (stored in UserDefaults; applied on next launch,
///    because the SDK reads its configuration once, when `setup` runs).
/// 2. `PENDO_APP_KEY` from `Config/Pendo.xcconfig` (or `Pendo.local.xcconfig`), surfaced through Info.plist.
struct PendoConfig {
    static let placeholderKey = "YOUR_API_KEY_HERE"

    enum DefaultsKey {
        static let appKeyOverride = "pendo.appKeyOverride"
        static let debugMode = "pendo.debugMode"
        static let offlineMode = "pendo.offlineMode"
        static let disableTextCollection = "pendo.disableTextCollectionSwiftUI"
    }

    let appKey: String?
    let schemeId: String?
    let source: Source
    let debugMode: Bool
    let offlineMode: Bool
    let disableTextCollectionSwiftUI: Bool

    enum Source: String {
        case runtimeOverride = "Pendo Console override"
        case buildSettings = "Config/Pendo.xcconfig"
        case missing = "Not configured"
    }

    var isConfigured: Bool { appKey != nil }

    /// Pairing is only possible if a real scheme ID (with the required `pendo-` prefix) was registered.
    var isPairingConfigured: Bool {
        guard let schemeId else { return false }
        return schemeId.hasPrefix("pendo-") && !schemeId.contains("YOUR_SCHEME_ID")
    }

    static func load(bundle: Bundle = .main, defaults: UserDefaults = .standard) -> PendoConfig {
        let plistKey = clean(bundle.object(forInfoDictionaryKey: "PendoAppKey") as? String)
        let override = clean(defaults.string(forKey: DefaultsKey.appKeyOverride))
        let schemeId = clean(bundle.object(forInfoDictionaryKey: "PendoSchemeID") as? String)

        let key: String?
        let source: Source
        if let override {
            key = override; source = .runtimeOverride
        } else if let plistKey {
            key = plistKey; source = .buildSettings
        } else {
            key = nil; source = .missing
        }

        #if DEBUG
        let defaultDebug = true
        #else
        let defaultDebug = false
        #endif

        return PendoConfig(
            appKey: key,
            schemeId: schemeId,
            source: source,
            debugMode: defaults.object(forKey: DefaultsKey.debugMode) as? Bool ?? defaultDebug,
            offlineMode: defaults.bool(forKey: DefaultsKey.offlineMode),
            disableTextCollectionSwiftUI: defaults.bool(forKey: DefaultsKey.disableTextCollection)
        )
    }

    /// Treats empty values, unresolved build settings and the documented placeholder as "missing".
    private static func clean(_ value: String?) -> String? {
        guard let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty else { return nil }
        if trimmed == placeholderKey || trimmed.hasPrefix("$(") { return nil }
        return trimmed
    }
}
