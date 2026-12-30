

## Navigation Libraries
The Page recognition solution supports the standard Flutter Navigator, GoRouter and AutoRoute libraries. Integration with additional navigation frameworks is planned for future releases.

## Clickable Widgets
Our implementation supports basic touch interactions (touchDown and touchUp) on a range of standard Flutter widgets, including:<br>
InkResponse, InkWell, GestureDetector<br>
ButtonStyleButton, FloatingActionButton, IconButton, MaterialButton<br>
PopupMenuButton, DropdownButton, Checkbox, Chip, ChoiceChip, FilterChip, InputChip, Switch, Radio, ListTile<br>
TabBar, BottomNavigationBar, SelectableText, TextField<br>

## Known Issues
Drag and Swipe gestures support is planned for future releases.

## pendo_sdk_ui for material_ui and cupertino_ui
Flutter's Material and Cupertino widgets also ship as the `material_ui` and `cupertino_ui` packages (Flutter 3.44 and later). Their widgets have the same names as the Flutter SDK's but are different types, so `pendo_sdk` alone does not recognize them. The companion package `pendo_sdk_ui` adds Pendo support for them, next to `pendo_sdk` (see Step 1 of the [Android](/android/pnddocs/flutter-android.md#step-1-install-pendo-sdk) or [iOS](/ios/pnddocs/flutter-ios.md#step-1-add-pendo-dependency) guide).
- **Required** when the app, directly or through a package it depends on, shows widgets from these packages.
- **Recommended** for every other app on Flutter 3.44 or later, especially new apps. Apps that use only `package:flutter/material.dart` and `package:flutter/cupertino.dart` don't need it yet, and with it installed they are ready when they start using the new packages.

**What it covers:** feature clicks and tagging, page identification (tabs, bottom navigation, drawers, dialogs), guides, and Session Replay for `material_ui` and `cupertino_ui` widgets.

**Requirements:** Flutter 3.44 or later, `material_ui` ^1.0.0 and `cupertino_ui` ^1.0.0. On an older Flutter, `flutter pub get` fails with pub's SDK version error.

**Setup:** none. `pendo_sdk_ui` registers itself when the app starts. Keep calling `PendoSDK.setup()` and the rest of the `pendo_sdk` API as before. Widget tests and add-to-app hosts that skip the plugin registrant call [`PendoSdkUi.register()`](/api-documentation/flutter-apis.md#pendosdkuiregister).

**Versions:**
- `pendo_sdk_ui` shares the minor version with `pendo_sdk`: `pendo_sdk_ui` 3.15.x works with `pendo_sdk` 3.15.x, from 3.15.3. Its own patch number is independent, and the lowest `pendo_sdk` patch it needs changes only in a new minor.
- Patches ship separately. A `pendo_sdk` patch doesn't need a new `pendo_sdk_ui`, and the other way round.
- A new minor ships both packages. Upgrade them together: `flutter pub upgrade pendo_sdk pendo_sdk_ui`.
- If you take `pendo_sdk` from a JFrog pub repository, take `pendo_sdk_ui` from the same URL.
- If the app's `pendo_sdk` is on another minor, or is older than the lowest patch `pendo_sdk_ui` needs, `pendo_sdk` logs one error at setup and disables `pendo_sdk_ui`. The app keeps running with `pendo_sdk` alone.

**Missing-companion warning:** in debug builds, or with Pendo debug mode on, `pendo_sdk` logs one error per package when a screen shows `material_ui` or `cupertino_ui` widgets and `pendo_sdk_ui` is not installed. The error names the exact `pubspec.yaml` line to add. Without `pendo_sdk_ui`, analytics, guides and Session Replay may be incomplete on those screens.

**Painters Session Replay doesn't record:** with `pendo_sdk_ui` installed and Pendo debug mode on (`await PendoSDK.setDebugMode();`), `pendo_sdk` logs one line per painter type that Session Replay doesn't record, starting with `[Pendo SR]` and naming the widget and its painter. When a replay misses something or draws it wrong, reproduce it with debug mode on and send us those lines. Use a build without `--obfuscate` for this, because the lines name your own classes. To record such a painter as an image, see [`setSnapshotableWidgetTypes`](/api-documentation/flutter-apis.md#setsnapshotablewidgettypes).

**Limitations:**
- Session Replay doesn't recognize letters drawn as paths, or text inside an image file, as text, so text masking doesn't hide them; use the `block` action or the `img` selector. A blur doesn't hide the text under it either. See "Session Replay privacy configuration" in the [Android](/android/pnddocs/flutter-android.md#session-replay-privacy-configuration) or [iOS](/ios/pnddocs/flutter-ios.md#session-replay-privacy-configuration) guide.
