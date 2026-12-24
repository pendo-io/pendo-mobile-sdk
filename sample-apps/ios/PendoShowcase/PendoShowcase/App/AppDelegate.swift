import UIKit

/// Pendo is initialized here, as early as possible in the app lifecycle.
///
/// The SwiftUI `App` adopts this delegate with `@UIApplicationDelegateAdaptor`.
final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        // Step 2 of the Pendo integration: establish a connection on launch.
        PendoService.shared.configure()
        return true
    }

    /// Step 4: pairing mode. Pendo's designer opens the app through the `pendo-…` URL scheme.
    /// In a pure SwiftUI lifecycle this is forwarded from `.onOpenURL` (see `PendoShowcaseApp`).
    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
        if PendoService.shared.handle(url: url) {
            return true
        }
        return false
    }
}
