# Pendo Showcase (native iOS sample app)

A native SwiftUI + UIKit iOS app with the **Pendo Mobile SDK** already integrated. It has realistic flows to tag as Pages and Features in Pendo, target with guides and record with Session Replay.

- iOS 16.0+, Xcode 15+ (Xcode 16 recommended), Swift 5
- Pendo SDK added with Swift Package Manager from `https://github.com/pendo-io/pendo-mobile-sdk` (Up to Next Major from 3.15.3)
- No backend. All data is local and kept on the device.

## Quick start

1. Open `PendoShowcase.xcodeproj` in Xcode. Xcode fetches the Pendo package on its own.
2. Add your keys in `Config/Pendo.xcconfig`:
   ```
   PENDO_APP_KEY = <your Public App ID>
   PENDO_SCHEME_ID = pendo-xxxxxxxx
   ```
   Both are in Pendo under **Settings > Subscription settings > (your app) > App Details**. To keep keys out of git, put them in `Config/Pendo.local.xcconfig` instead. That file is git-ignored and overrides the defaults.
3. Choose your team under **Signing & Capabilities** (or run on a simulator) and press **Run**.
4. In the Xcode console, look for `Pendo Mobile SDK was successfully integrated and connected to the server.`

Without a key, the app still runs. It shows a "Pendo isn't configured" banner on Home, and SDK calls are logged as no-ops in the Pendo Console. You can also paste a key at runtime in **Profile > Pendo Console > Launch settings** and relaunch the app.

## What's in the app

| Tab | Features | Pendo usage |
| --- | --- | --- |
| **Onboarding** | 4-page intro carousel | `.trackPage` per step, `Onboarding Completed` event |
| **Sign in** | Email sign-in and sign-up, 3 demo personas (Admin/Enterprise, Manager/Business, Member/Free), guest mode | `startSession` with visitor and account metadata, anonymous sessions, password field `.block` |
| **Home** | Greeting, dismissible announcements, stats, weekly progress chart (Swift Charts), quick actions, deals, featured reading, notifications | `.pendoTag` on custom tappable views, pull-to-refresh calls `screenContentChanged()`, visitor name masked in replay |
| **Shop** | Catalogue with search, categories, sort and filters; product detail; favourites; cart with promo codes (`WELCOME10`, `PENDO20`, `HOLIDAY25`); 4-step checkout; order confirmation and history | A funnel of events (`Product Viewed`, `Added To Cart`, `Checkout Started`, `Checkout Step Completed`, `Order Placed`). Each checkout step is its own page (`checkout-step-1-cart` … `checkout-step-4-review`). Address is masked and card details are blocked in replay. Menu triggers are tagged. |
| **Tasks** | Task list with filters (All/Today/Upcoming/Overdue/Done), category and sort, search, swipe actions, an editor with subtasks and due dates, Pomodoro focus timer | `Task Created`, `Task Completed`, `Focus Session Finished` events |
| **Learn** | Featured carousel, categories, search, article reader with text size, bookmarks, "was this helpful?" | `Article Opened`, `Article Rated`, `Search Performed` events; a page per article |
| **Profile** | Profile editing, settings (theme, notifications, beta feature flags, analytics consent, demo data reset), help center and FAQ, feedback form with NPS, About | `setVisitorData` and `setAccountData` on profile and flag changes. Opting out of analytics calls `pauseGuides` and `endSession`. |
| **Pendo Console** | SDK status, key source, visitor, account and device IDs, start or end sessions, a custom track event composer, a metadata composer, pause/resume/dismiss guides, rescan screen, debug logs, launch options (key override, offline mode, SwiftUI text collection), live activity log with export | Every public `PendoManager` API |
| **UIKit Lab** | UIKit screen: buttons, segmented control, switch, slider, custom gesture tiles, Session Replay privacy samples, PIN pad | `accessibilityIdentifier`s, `UIView.pendoRecognizeClickAnalytics()`, `UIView.applyPendoSRPrivacy(.mask/.unmask/.block)` |

### Deep links

`pendoshowcase://tab/<home|shop|tasks|learn|profile>`, `pendoshowcase://product/<id>` (e.g. `p-aurora-buds`), `pendoshowcase://article/<id>` (e.g. `a-pairing`). Useful as guide button actions.

## How Pendo is integrated

| Step | Where |
| --- | --- |
| 1. Add the SDK (SPM) | Project > Package Dependencies |
| 2. `setup` on launch (with `PendoOptions`, debug mode set before setup) | `App/AppDelegate.swift` → `Pendo/PendoService.swift` `configure()` |
| 3. `startSession` (identified, anonymous, restored on relaunch) | `Stores/AppState.swift` |
| 4. Pairing mode: URL scheme `$(PENDO_SCHEME_ID)` in `Info.plist`, forwarded with `.onOpenURL` → `initWith(url)` | `Resources/Info.plist`, `App/PendoShowcaseApp.swift` |
| SDK notifications (`pndDidSuccessfullyInitializeSDK`, `pndErrorInitializeSDK`) | `PendoService.observeSDKNotifications()` |
| Track event catalogue (all event names and properties) | `Pendo/AnalyticsEvent.swift` |

All SDK calls go through `PendoService`, so the app works without a key and the Console can show every call. Views use Pendo's SwiftUI modifiers (`.pendoTag`, `.trackPage`, `.applyPendoSRPrivacy`, `.pendoEnableSwiftUI`) directly.

## Project layout

```
PendoShowcase/
├── Config/Pendo.xcconfig          # PENDO_APP_KEY, PENDO_SCHEME_ID
├── PendoShowcase.xcodeproj        # generated, committed
├── generate_project.rb            # regenerates the .xcodeproj (gem install xcodeproj)
└── PendoShowcase/
    ├── App/          # @main App, AppDelegate, RootView, tab bar
    ├── Pendo/        # PendoService, PendoConfig, AnalyticsEvent
    ├── Models/       # User, Product/Cart/Order, TaskItem, Article
    ├── Stores/       # AppState, ShopStore, TaskStore, LibraryStore
    ├── Data/         # Sample catalogue, JSON persistence
    ├── Views/        # Onboarding, Auth, Home, Shop, Tasks, Learn, Profile, Developer, UIKit, Components
    └── Resources/    # Info.plist, Assets.xcassets
```

If you add or remove files outside Xcode, run `ruby generate_project.rb` to rebuild the project file. Files added from inside Xcode need no extra step.

## Testing with Pendo

1. **Tag pages and features:** set `PENDO_SCHEME_ID`, then in Pendo choose *Tag Pages* (or *Test Guide*) and scan the QR code with the device camera. The pairing link opens the app.
2. **Segments:** sign in with different demo personas to get different `role` and `plan` visitor metadata and `tier` account metadata. Turning on beta flags in Settings sets `flag_<name>` visitor metadata.
3. **Track events:** every event in `AnalyticsEvent.swift` can be used in Pendo for Track Event analytics, funnels and guide activation.
4. **Offline mode:** turn it on in the Pendo Console, relaunch, then try it in airplane mode.
