import SwiftUI

/// App-wide navigation and identity state.
@MainActor
final class AppState: ObservableObject {
    enum Tab: String, CaseIterable, Identifiable {
        case home, shop, tasks, learn, profile
        var id: String { rawValue }

        var title: String {
            switch self {
            case .home: return "Home"
            case .shop: return "Shop"
            case .tasks: return "Tasks"
            case .learn: return "Learn"
            case .profile: return "Profile"
            }
        }

        var symbol: String {
            switch self {
            case .home: return "house"
            case .shop: return "bag"
            case .tasks: return "checklist"
            case .learn: return "book"
            case .profile: return "person.crop.circle"
            }
        }
    }

    enum Theme: String, CaseIterable, Identifiable {
        case system = "System", light = "Light", dark = "Dark"
        var id: String { rawValue }
        var colorScheme: ColorScheme? {
            switch self {
            case .system: return nil
            case .light: return .light
            case .dark: return .dark
            }
        }
    }

    @Published var selectedTab: Tab = .home
    @Published private(set) var currentUser: User? = nil
    @Published private(set) var isGuest = false
    @Published var hasCompletedOnboarding: Bool {
        didSet { UserDefaults.standard.set(hasCompletedOnboarding, forKey: Keys.onboarding) }
    }
    @Published var theme: Theme {
        didSet { UserDefaults.standard.set(theme.rawValue, forKey: Keys.theme) }
    }
    /// Set by deep links; observed by the matching tab to push a detail screen.
    @Published var pendingProductId: String? = nil
    @Published var pendingArticleId: String? = nil

    private let pendo: PendoService

    private enum Keys {
        static let onboarding = "app.hasCompletedOnboarding"
        static let guest = "app.isGuest"
        static let theme = "settings.theme"
        static let userFile = "user.json"
    }

    init(pendo: PendoService? = nil) {
        self.pendo = pendo ?? .shared
        let defaults = UserDefaults.standard
        hasCompletedOnboarding = defaults.bool(forKey: Keys.onboarding)
        theme = Theme(rawValue: defaults.string(forKey: Keys.theme) ?? "") ?? .system
        currentUser = Persistence.load(User.self, from: Keys.userFile)
        isGuest = currentUser == nil && defaults.bool(forKey: Keys.guest)
    }

    var isSignedIn: Bool { currentUser != nil || isGuest }

    /// Re-establishes the Pendo session for a returning user on launch.
    func restoreSession() {
        if let currentUser {
            pendo.startSession(for: currentUser)
        } else if isGuest {
            pendo.startAnonymousSession()
        }
    }

    func signIn(_ user: User, method: String) {
        currentUser = user
        isGuest = false
        Persistence.save(user, to: Keys.userFile)
        UserDefaults.standard.set(false, forKey: Keys.guest)
        pendo.startSession(for: user)
        pendo.track(.signedIn(method: method))
    }

    func continueAsGuest() {
        currentUser = nil
        isGuest = true
        UserDefaults.standard.set(true, forKey: Keys.guest)
        pendo.startAnonymousSession()
        pendo.track(.signedIn(method: "guest"))
    }

    /// Updates profile fields and pushes the change to Pendo as visitor/account metadata.
    func updateProfile(_ user: User) {
        let previous = currentUser
        currentUser = user
        Persistence.save(user, to: Keys.userFile)
        if previous?.id != user.id || previous?.accountId != user.accountId {
            pendo.startSession(for: user)
        } else {
            pendo.setVisitorData(["full_name": user.name, "role": user.role.rawValue, "plan": user.plan.rawValue])
            pendo.setAccountData(["name": user.accountName, "plan": user.plan.rawValue, "tier": user.plan.tier])
        }
    }

    func signOut() {
        pendo.track(.signedOut)
        pendo.endSession()
        currentUser = nil
        isGuest = false
        selectedTab = .home
        Persistence.delete(Keys.userFile)
        UserDefaults.standard.set(false, forKey: Keys.guest)
    }

    func setTheme(_ newTheme: Theme) {
        guard newTheme != theme else { return }
        theme = newTheme
        pendo.track(.themeChanged(theme: newTheme.rawValue))
        pendo.setVisitorData(["app_theme": newTheme.rawValue.lowercased()])
    }

    // MARK: - Deep links: pendoshowcase://tab/shop, pendoshowcase://product/<id>, pendoshowcase://article/<id>

    func handleDeepLink(_ url: URL) {
        guard url.scheme == "pendoshowcase", let host = url.host else { return }
        let value = url.pathComponents.dropFirst().first
        switch host {
        case "tab":
            if let value, let tab = Tab(rawValue: value) { selectedTab = tab }
        case "product":
            selectedTab = .shop
            pendingProductId = value
        case "article":
            selectedTab = .learn
            pendingArticleId = value
        default:
            return
        }
        pendo.track(.deepLinkOpened(route: "\(host)/\(value ?? "")"))
    }
}
