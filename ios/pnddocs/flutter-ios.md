# Flutter iOS

> [!TIP]
> Prefer not to do this by hand? Ask Claude Code, Cursor, or Codex to
> install Pendo for you — see [Install via AI assistant](../../README.md#install-via-claude-code-cursor-or-codex-beta).

>[!WARNING]
>**CocoaPods Deprecation Notice:** CocoaPods has announced that their registry will become read-only in December 2026. Pendo will stop publishing new SDK versions to CocoaPods. While existing versions will remain functional, we recommend migrating your iOS project to Swift Package Manager (SPM) to continue receiving updates. See our [CocoaPods to SPM Migration Guide](/migration-docs/cocoapods-to-spm-migration.md) for details.

>[!IMPORTANT]
>[Flutter Obfuscation issue](https://github.com/pendo-io/pendo-mobile-sdk/issues/196#issue-2605284796)<br><br>
>Migration from the track-event solution to the low-code solution:
> 1. Refer to [Step 2](#step-2-pendo-sdk-integration) in the installation guide, and verify the addition of the navigationObserver and clickListener.
> 2. The migration process will take up to 24 hours to complete and be reflected in Pendo, during the processing time, you will not be able to tag Pages and Features.

>[!IMPORTANT]
>Requirements:
>- Flutter: ">=3.22.0"
>- SDK: ">=3.4.0 < 4.0.0"
>- iOS dependency manager: CocoaPods (default) or Swift Package Manager (requires Flutter 3.24 or later)
>
>Supported Navigation Libraries:
>
>- GoRouter 13.0 or higher
>- AutoRoute 7.0 or higher

## Step 1. Add Pendo dependency 
In the root folder of your flutter app add the Pendo package: `flutter pub add pendo_sdk`.

On Flutter 3.44 or later, we recommend also adding the companion package `pendo_sdk_ui`, especially in new apps. Your app needs it as soon as it, or a package it depends on, shows widgets from the `material_ui` or `cupertino_ui` packages. To add it: `flutter pub add pendo_sdk_ui`.

`pendo_sdk_ui` registers itself when the app starts, so there is no code to add. Keep it on the same minor version as `pendo_sdk`: `pendo_sdk_ui` 3.15.x works with any `pendo_sdk` 3.15.x from 3.15.3. See [pendo_sdk_ui](/other/flutter-notes-known-issues-limitations.md#pendo_sdk_ui-for-material_ui-and-cupertino_ui) for details.

### iOS dependency manager

The Pendo Flutter plugin supports both **CocoaPods** and **Swift Package Manager (SPM)** for iOS. Flutter automatically uses whichever your host app is configured for — the plugin is fully compatible with either, and you do not need to change anything in the plugin itself.

<details open>
<summary><b>CocoaPods (default)</b></summary>

No additional steps. Flutter runs `pod install` automatically the first time you build for iOS, and the Pendo native SDK is pulled from CocoaPods.

If you want to install pods manually before your first build:

```sh
cd ios
pod install
```
</details>

<details>
<summary><b>Swift Package Manager</b></summary>

> [!IMPORTANT]
> Swift Package Manager support in the Pendo Flutter plugin requires **Flutter 3.24 or later** on the host application.

**1. Enable SPM** (one-time, per machine):

```sh
flutter config --enable-swift-package-manager
```

**2. Build the app:**

```sh
flutter build ios
```

Flutter generates the SPM scaffolding automatically under `ios/Flutter/ephemeral/Packages/` and resolves the plugin and its native Pendo dependency from the [Pendo iOS Swift Package](https://github.com/pendo-io/pendo-mobile-sdk). The native Pendo `XCFramework` is downloaded from Pendo's artifactory on first resolution. No `Podfile` is needed.

**3. Migrating an existing project from CocoaPods to SPM:**

If your iOS project previously used CocoaPods, remove the CocoaPods artifacts before the first SPM build:

```sh
cd ios
rm -rf Podfile Podfile.lock Pods
cd ..
flutter clean
flutter build ios
```

> [!TIP]
> To verify SPM is in use after building, look for `ios/Flutter/ephemeral/Packages/FlutterGeneratedPluginSwiftPackage/` — this is Flutter's generated SPM project. If you see `ios/Pods/` and no `Packages/` directory, the build is still using CocoaPods.

</details>

## Step 2. Integrate with the Pendo SDK

>[!NOTE]
>Find your Public App ID under `Settings` > `Subscription settings` > select your iOS or Android app > `App Details`. Both apps use the same Public App ID.

1. For optimal integration place the following code at the beginning of your app's execution:
    ```dart
    import 'package:pendo_sdk/pendo_sdk.dart';
    var pendoKey = 'YOUR_API_KEY_HERE';
    await PendoSDK.setup(pendoKey);
    ```

2. Initialize the Pendo Session where your visitor is being identified (e.g., login, register, etc.).
    ```dart
    import 'package:pendo_sdk/pendo_sdk.dart';
    final String visitorId = 'John Smith';
    final String accountId = 'Acme Inc.';
    final dynamic visitorData = {'Age': '25', 'Country': 'USA'};
    final dynamic accountData = {'Tier': '1', 'Size': 'Enterprise'};

    await PendoSDK.startSession(visitorId, accountId, visitorData, accountData);
    ```

>[!TIP]
>To begin a session for an  <a href="https://support.pendo.io/hc/en-us/articles/360032202751" target="_blank">anonymous visitor</a>, pass ```null``` or an empty string ```''``` as the Visitor ID. You can call the `startSession` API more than once and transition from an anonymous session to an identified session (or even switch between multiple identified sessions). 

3. Add Navigation Observers <br>
    When using `Flutter Navigator API` add PendoNavigationObserver for each app Navigator:
    ```dart
    import 'package:pendo_sdk/pendo_sdk.dart';
    // Observes the MaterialApp/CupertinoApp main Navigator
    return MaterialApp(
        ...
        navigatorObservers: [
            PendoNavigationObserver()
        ],); 

    // Observes the nested widget Navigator
    return Navigator(
        ...
        observers: [
            PendoNavigationObserver()
        ],);
    ```
> [!TIP]
> The Pendo SDK uses the `Route` name to uniquely identify each `Route`. Pendo highly recommends that you give a unique name to each route in the `RouteSettings`. The unique names must also be applied to the `showModalBottomSheet` api.

<ins>**Navigation Types:**<ins><br>

* **_GoRouter_**

    When using `GoRouter`, change the `setup` API call to include the correct navigation library, like so:
    ```dart
    PendoSDK.setup(pendoKey, navigationLibrary: NavigationLibrary.GoRouter);
    ```
    When using `GoRouter`, apply the `addPendoListenerToDelegate()` to your `GoRouter` instance.
    Make sure to add it once (e.g., adding it in the build method will be less desired)
    ```dart
    import 'package:pendo_sdk/pendo_sdk.dart';

    final GoRouter _router = GoRouter()..addPendoListenerToDelegate()

    class _AppState extends State<App> {
        @override
        Widget build(BuildContext context) {
            return PendoActionListener(
                child: MaterialApp.router(
                routerConfig: _router,
                ),
            );
        }
    }
    ```

> [!TIP]
> Pendo SDK uses routerDelegate listener to track route change analytics, make sure your route is included in the GoRouter routes     

* **_AutoRoute_**

    When using `AutoRoute`, change the `setup` API call to include the correct navigation library, like so:
    ```dart
    PendoSDK.setup(pendoKey, navigationLibrary: NavigationLibrary.AutoRoute);
    ```

    When using `AutoRoute`, apply the `addPendoListenerToDelegate()` to your `AutoRoute.config()` instance. <br>
    Make sure to add it once (e.g., adding it in the build method will be less desired)<br>

    ```dart
    import 'package:pendo_sdk/pendo_sdk.dart';

    @AutoRouterConfig()
    class AppRouter extends RootStackRouter {
        @override
        List<AutoRoute> get routes => [];
    }

    final AppRouter _router = AppRouter()..config().addPendoListenerToDelegate();

    class _AppState extends State<App> {
        @override
        Widget build(BuildContext context) {
            return PendoActionListener(
                child: MaterialApp.router(
                routerConfig: _router.config(),
                ),
            );
        }
    }
    ```
> [!TIP]
> Pendo SDK uses routerDelegate listener to track route change analytics, make sure your route is included in the AutoRoute routes.

4. Add a click listener<br>
Wrap the main widget with a PendoActionListener in the root of the project:
    ```dart
    import 'package:pendo_sdk/pendo_sdk.dart';

    Widget build(BuildContext context) {
        return PendoActionListener( // Use the PendoActionListener to track action clicks 
            child: MaterialApp(
                title: 'Title',
                home: Provider(
                create: (context) => MyHomePageStore()..initList(),
                    child: MyHomePage(title: Strings.appName),
                ),
                navigatorObservers: [PendoNavigationObserver()], // Use Pendo Observer to track the Navigator stack transitions
            );
        )
    }
    ```

> [!TIP]
> You can use track events to programmatically notify Pendo of custom events of interest:<br>

```dart
 import 'package:pendo_sdk/pendo_sdk.dart';
 await PendoSDK.track('name', { 'firstProperty': 'firstPropertyValue', 'secondProperty': 'secondPropertyValue'});
```

> [!NOTE]
> **Offline mode (optional, SDK 3.15.0+).** With offline mode on, Pendo keeps working when the device can't reach Pendo:
> guides set to show offline still appear, and analytics are saved on the device and sent when the connection returns.
> It's opt-in and off by default. To turn it on, pass `{'offlineMode': true}` in `pendoOptions`:
>
> ```dart
> await PendoSDK.setup(pendoKey, pendoOptions: {'offlineMode': true});
> ```
>
> The SDK reads this option once, when `setup` runs. For requirements, guide setup and limitations, see [Offline mode](/other/offline-mode.md).

## Step 3. Mobile device connectivity and testing

>[!NOTE]
> Find your scheme ID under `Settings` > `Subscription settings` > select your iOS or Android app > `App Details`. Both apps use the same scheme ID.

These steps enable  <a href="https://support.pendo.io/hc/en-us/articles/360033487792-Creating-a-Mobile-Guide#test-guide-on-device-0-6" target="_blank">guide testing capabilities</a>.

1. **Add Pendo URL scheme to **info.plist** file:**

   Under App Target > Info > URL Types, create a new URL by clicking the + button.  
   Set **Identifier** to pendo-pairing or any name of your choosing.  
   Set **URL Scheme** to `YOUR_SCHEME_ID_HERE`.

   >[!IMPORTANT]
   >Use the complete scheme ID exactly as it appears in Subscription settings, including the `pendo-` prefix (for example, `pendo-a1b2c3d4`). From SDK `3.14`, pairing links whose scheme does not start with `pendo-`, or does not match a scheme registered here, are rejected.

    <img src="https://user-images.githubusercontent.com/56674958/144723345-15c54098-28db-414c-90da-ef4a5256ae6a.png" width="500" height="300" alt="Mobile Tagging">

2. **To enable pairing from the device:**

    In the AppDelegate file add or modify the **openURL** function:

    <details open>
    <summary> <b>Swift Instructions</b><i> - Click to expand or collapse</i></summary>

    ```swift
    import Pendo

    @UIApplicationMain
    class AppDelegate:  FlutterAppDelegate {
        override func application(_ app: UIApplication,open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
            if url.scheme?.range(of: "pendo") != nil {
                PendoManager.shared().initWith(url)
                return true
            }
            // your code here...
            return true
        }
    }
    ```
    </details>

    <details>
    <summary> <b>Objective-C Instructions</b><i> - Click to expand or collapse</i></summary>

    ```objectivec
    @import Pendo;
    //your code
    - (BOOL)application:(UIApplication *)app openURL:(NSURL *)url options:(NSDictionary<UIApplicationOpenURLOptionsKey,id> *)options {
        if ([[url scheme] containsString:@"pendo"]) {
            [[PendoManager sharedManager] initWithUrl:url];
            return YES;
        }
        //  your code here ...
        return YES;
    }
    ```
    </details>

## Step 4. Verify installation

1. Test using Xcode:  
Run the app while attached to Xcode.  
Review the Xcode console and look for the following message:  
`Pendo Mobile SDK was successfully integrated and connected to the server.`
2. In the Pendo UI, go to `Settings` > `Subscription Settings`.
3. Select your application from the list.
4. Select the `Install Settings tab` and follow the instructions under `Verify Your Installation` to ensure you have successfully integrated the Pendo SDK.
5. Confirm that you can see your app as `Integrated` under <a href="https://app.pendo.io/admin" target="_blank">subscription settings</a>.


## Using custom navigation widgets
`With the release of version 3.6.2 custom navigation widget support was added.`

To integrate custom navigation widgets (e.g., TabBar, BottomNavigationBar, PageView), follow these steps:

1. Implement `PendoCustomNavigationWidget` in your `StatefulWidget` class.

2. Implement `PendoNavigationState` in the corresponding state class.

3. Override `getPendoCustomNavigationInfo()` to provide details about the current navigation state.

Example:

```dart
class CUSTOM_STATEFULL_WIDGET extends StatefulWidget implements PendoCustomNavigationWidget { // Added for Pendo Support
...
}

class _CUSTOM_STATEFULL_WIDGET_STATE extends State<CUSTOM_STATEFULL_WIDGET> implements PendoNavigationState { // Added for Pendo Support

// Override this method to let Pendo get the info about the current selected state
@override
  List<PendoCustomNavigationInfo> getPendoCustomNavigationInfo() {
    List<PendoCustomNavigationInfo> info = [];

    info.add(PendoCustomNavigationInfo(
      navigationWidgetType: PendoNavigationWidgetType.Top, // specifies widget location on the screen. this must be provided
      currentSelectedIndex: 1, // current selected index, optional
      numberOfIndexes: 5, // total number of indexes, optional
      currentSelectedTitle: 'first item', // unique title, optional
      selectedIconCode: 1234)); // unique number representing the image on the selected item, optional
    info.add(PendoCustomNavigationInfo(
      navigationWidgetType: PendoNavigationWidgetType.Middle,
      currentSelectedIndex: 2, 
      numberOfIndexes: 3,
      currentSelectedTitle: 'second item', 
      selectedIconCode: 2468));
    info.add(PendoCustomNavigationInfo(
      navigationWidgetType: PendoNavigationWidgetType.Bottom,
      currentSelectedIndex: 3, 
      numberOfIndexes: 6,
      currentSelectedTitle: 'third item', 
      selectedIconCode: 1357));

    return info;
  }
}
```

## Session Replay privacy configuration
Use the `PendoSRPrivacy` wrapper widget (or its `.applyPendoSRPrivacy()` extension method) to control how individual widgets and subtrees are captured in Session Replay, on top of the `maxPrivacy`/`onlyInput` presets. See [Session Replay — Privacy Configuration](/api-documentation/flutter-apis.md#session-replay--privacy-configuration) in the API documentation for the full reference and examples.

Painted widgets and blurs (`pendo_sdk` 3.15.3 and later):
- App-painted toggles and the app's own `CustomPaint` drawings are recorded automatically and follow the image (`img`) privacy selector. Where text is masked, `CustomPaint` drawings are left out. A `CustomPaint` that draws text itself, for example a label drawn with `TextPainter`, is left unrecorded. An app-painted toggle that draws text, for example an "ON"/"OFF" label, is recorded without its image where text is masked; a toggle that draws no text, or whose text isn't masked, is recorded as an image.
- A `CustomPaint` the user draws on, such as a signature field, isn't recorded by default. A finished signature that is only shown is recorded, so to hide it, wrap it in `PendoSRPrivacy` with the `mask` or `block` action.
- A blur (`ImageFiltered`) changes only how the replay looks. The text under it is still recorded. To hide values, use the privacy selectors, not a blur.
- If Session Replay can't draw one of your custom painters, record it as a cached image with [`setSnapshotableWidgetTypes`](/api-documentation/flutter-apis.md#setsnapshotablewidgettypes). Where its text is masked, including text it paints itself, a registered widget is recorded without its image, and so is one that holds typed text or blocked content. Under `maxPrivacy`, for example, a registered chart with text labels is not in the replay as an image. Letters drawn as paths and text inside an image file aren't recognized as text: hide those with the `block` action or the `img` selector.

## Limitations
- [Notes, Known Issues & Limitations](/other/flutter-notes-known-issues-limitations.md).
- To support hybrid mode in Flutter, please open a ticket.

## Developer documentation

- API documentation available [here](/api-documentation/flutter-apis.md).
- See [Native application with Flutter components](/other/native-with-flutter-components.md) integration instructions.


## Troubleshooting

- For technical issues, please [review open issues](https://github.com/pendo-io/pendo-mobile-sdk/issues) or [submit a new issue](https://github.com/pendo-io/pendo-mobile-sdk/issues).
- See our [release notes](https://developers.pendo.io/category/mobile-sdk/).
- For additional documentation, visit our [Help Center](https://support.pendo.io/hc/en-us/categories/23324531103771-Mobile-implementation).

