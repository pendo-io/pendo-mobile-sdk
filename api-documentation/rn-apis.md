# React Native public developer API documentation

> [!IMPORTANT]
>The `setup` API must be called before the `startSession`, `WithPendoReactNavigation`, `WithPendoExpoRouter`, `WithPendoPaper` and `WithPendoModal` APIs. <br> 
> All other APIs must be called after both the `setup` and `startSession` APIs, otherwise they will be ignored. <br>
>The `setDebugMode` API is the exception to that rule and may be called anywhere in the code.

> [!TIP]
>Checkout out these sample apps integrated with Pendo:
>- [RN sample app](https://github.com/pendo-io/RN-demo-app-React-Navigation)
>- [RNN sample app](https://github.com/pendo-io/RN-demo-app-React-Native-Navigation)

### Pendo React Components
[WithPendoReactNavigation](#withpendoreactnavigation) <br/>
[WithPendoExpoRouter](#withpendoexporouter) <br/>
[WithPendoPaper](#withpendopaper) <br/>
[WithPendoModal](#withpendomodal) <br/>

### PendoSDK APIs

[setup](#setup) ⇒ `void` <br>
[startSession](#startsession) ⇒ `void` <br>
[setVisitorData](#setvisitordata) ⇒ `void` <br>
[setAccountData](#setaccountdata) ⇒ `void` <br>
[endSession](#endsession) ⇒ `void` <br>
[track](#track) ⇒ `void` <br>
[screenContentChanged](#screencontentchanged) ⇒ `void` <br>
[sendClickAnalytic](#sendclickanalytic) ⇒ `void` <br>
[pauseGuides](#pauseguides) ⇒ `void`<br>
[resumeGuides](#resumeguides) ⇒ `void` <br>
[dismissVisibleGuides](#dismissvisibleguides) ⇒ `void` <br>
[getDeviceId](#getdeviceid) ⇒ `Promise<string | null>` <br>
[getVisitorId](#getvisitorid) ⇒ `Promise<string | null>` <br>
[getAccountId](#getaccountid) ⇒ `Promise<string | null>` <br>
[setDebugMode](#setdebugmode) ⇒ `void`<br>

### Navigation & Types

[NavigationOptions](#navigationoptions) <br>
[NavigationLibraryType](#navigationlibrarytype) <br>
[PendoOptions](#pendooptions) <br>

### Session Replay — Privacy Configuration

[PendoReplayPrivacy](#pendoreplayprivacy) <br>
[PendoPrivacyAction](#pendoprivacyaction) <br>
[Actions & behavior](#actions--behavior) <br>
[Cascade & inheritance](#cascade--inheritance) <br>
[Safety rails](#safety-rails) <br>
[Lists & virtualization](#lists--virtualization) <br>
[Platform & architecture support](#platform--architecture-support) <br>


## Pendo React Components

### `WithPendoReactNavigation`

```typescript 
WithPendoReactNavigation(NavigationContainer)
```

>Only for apps that use React Navigation library. This function wraps the navigation container to track the navigation state. 

<details>    <summary> <b>Details</b><i> - Click to expand or collapse</i></summary>

<br>

<b>Class</b>: React.FunctionComponent<P>

| Param  | Type | Description |
| :---: | :---: | :--- |
| navigationContainer | NavigationContainer | The app NavigationContainer, required by Pendo to track the app navigation states |

<b>Example</b>:
    
```typescript
// In the file where the NavigationContainer is created

import {WithPendoReactNavigation} from 'rn-pendo-sdk'    

const PendoNavigationContainer = WithPendoReactNavigation(NavigationContainer);    

// replace the NavigationContainer tag with PendoNavigationContainer tag

<PendoNavigationContainer>
{/* Rest of your app code */}
</PendoNavigationContainer>
```
</details>

### `WithPendoExpoRouter`

```typescript 
WithPendoExpoRouter(RootLayout)
```

>Only for apps that use Expo Router library. This function wraps the root layout container to track the navigation state.

<details>    <summary> <b>Details</b><i> - Click to expand or collapse</i></summary>

<br>

<b>Class</b>: React.FunctionComponent<P>

|   Param    | Type | Description                                                 |
|:----------:| :---: |:------------------------------------------------------------|
| RootLayout | ReactNode | The app's root layout containing the expo router components |

<b>Example</b>:

In the file where your **Root Layout** is created
import `WithPendoExpoRouter`, `usePathname` and `useGlobalSearchParams`:

```typescript
import {WithPendoExpoRouter} from 'rn-pendo-sdk'
import {useGlobalSearchParams, usePathname} from 'expo-router';
```

Add the following code to the method building your **Root Layout** component. Make sure to pass **props** to your Root Layout method.

```typescript
function RootLayout(props: any): ReactNode {
    ...
    let pathname = usePathname();
    const params = useGlobalSearchParams();
    
    useEffect(() => {
        props.onExpoRouterStateChange(pathname, params);
    }, [pathname, params, props]);
    ...
}
```
Wrap your **Root Layout** component with **WithPendoExpoRouter**:
```typescript
export default WithPendoExpoRouter(RootLayout);
```
</details>

### `WithPendoPaper`

```typescript 
WithPendoPaper(BottomNavigation)
```

>Only for apps that use React Native Paper library. This function wraps the BottomNavigation component to track tab navigation state.

<details>    <summary> <b>Details</b><i> - Click to expand or collapse</i></summary>

<br>

<b>Class</b>: React.FunctionComponent<P>

| Param  | Type | Description |
| :---: | :---: | :--- |
| bottomNavigation | BottomNavigation | The React Native Paper BottomNavigation component to track |

<b>Example</b>:

```typescript
// In the file where the BottomNavigation is created

import {WithPendoPaper} from 'rn-pendo-sdk'
import {BottomNavigation} from 'react-native-paper';

const PendoBottomNavigation = WithPendoPaper(BottomNavigation);

// replace the <BottomNavigation> tag with <PendoBottomNavigation> tag

<PendoBottomNavigation
    navigationState={{index, routes}}
    onIndexChange={setIndex}
    renderScene={renderScene}
/>
```
</details>

### `WithPendoModal`

```typescript 
WithPendoModal(ModalComponent)
```

>This function wraps a modal component so the SDK can detect its visibility changes and track the modal content. It works with any navigation library.

>Supported modal types:
>- React Native built-in `<Modal>`
>- `@gorhom/bottom-sheet` BottomSheetModal (v4 and v5)
>- `@gorhom/bottom-sheet` BottomSheet (v4 and v5, from SDK 3.15.2)
>- `react-native-modalize` Modalize
>- `react-native-modal` ReactNativeModal
>- `react-native-modals` Modal / BottomModal
>- `react-native-paper` Modal / Dialog (from SDK 3.15.2)

> [!NOTE]
>A `BottomSheet` wrapped with `WithPendoModal` is a separate page whenever it is open, at any snap point. A `BottomSheet` that is not wrapped is part of the screen it is on, and its elements are tracked on that screen's page.

> [!NOTE]
>From SDK 3.15.2, the wrapped component keeps the static members of the original, so `PendoDialog.Title`, `PendoDialog.Content` and `PendoDialog.Actions` work. They are typed when you call `WithPendoModal(Dialog)` without type arguments.

<details>    <summary> <b>Details</b><i> - Click to expand or collapse</i></summary>

<br>

<b>Class</b>: React.ComponentType<P>

| Param  |    Type     | Description              |
| :---: |:-----------:|:-------------------------|
| modalComponent | ModalComponent | Modal component to track |

<b>Examples</b>:
    
```typescript
// In the file where the Modal is created

import {WithPendoModal} from 'rn-pendo-sdk';    

// React Native built-in Modal
import {Modal} from 'react-native';
const PendoModal = WithPendoModal(Modal);

// @gorhom/bottom-sheet BottomSheetModal
import {BottomSheetModal} from '@gorhom/bottom-sheet';
const PendoBottomSheetModal = WithPendoModal(BottomSheetModal);

// @gorhom/bottom-sheet BottomSheet (v5)
import BottomSheet from '@gorhom/bottom-sheet';
const PendoBottomSheet = WithPendoModal(BottomSheet);

// react-native-modalize
import {Modalize} from 'react-native-modalize';
const PendoModalize = WithPendoModal(Modalize);

// react-native-modal
import ReactNativeModal from 'react-native-modal';
const PendoReactNativeModal = WithPendoModal(ReactNativeModal);

// react-native-modals
import {Modal as RNModal} from 'react-native-modals';
const PendoRNModal = WithPendoModal(RNModal);

// react-native-paper Modal and Dialog (render them inside a Paper Portal, as usual)
import {Modal as PaperModal, Dialog} from 'react-native-paper';
const PendoPaperModal = WithPendoModal(PaperModal);
const PendoDialog = WithPendoModal(Dialog);

<PendoDialog visible={visible} onDismiss={hideDialog}>
    <PendoDialog.Title>Title</PendoDialog.Title>
    <PendoDialog.Content>{/* Dialog content */}</PendoDialog.Content>
    <PendoDialog.Actions>{/* Dialog buttons */}</PendoDialog.Actions>
</PendoDialog>

// Replace the original modal tag with the Pendo-wrapped version
<PendoModal>
    {/* Rest of your modal content */}
</PendoModal>
```
</details>

<br>

## PendoSDK APIs

### `setup`

```typescript 
static setup(appKey: string, navigationOptions: NavigationOptions, pendoOptions?: PendoOptions): void
```

>Establishes a connection with Pendo's server. Call this API in your application's main file (App.js/.ts/.tsx). The setup method can only be called once during the application lifecycle. Calling this API is required before tracking sessions or invoking session-related APIs. 

<details>    <summary> <b>Details</b><i> - Click to expand or collapse</i></summary>

<br>

<b>Class</b>: PendoSDK
<br><b>Kind</b>: static method
<br>
<b>Returns</b>: void
<br>

| Param  | Type | Description |
| :---: | :---: | :--- |
| appKey | string | Your Public App ID. Find it under `Settings` > `Subscription settings` > select your iOS or Android app > `App Details`. Both apps use the same Public App ID. |
| navigationOptions | NavigationOptions | Convey the navigation library used by your app |
| pendoOptions | PendoOptions | Optional configuration including debug mode and initialization callbacks. See [PendoOptions](#pendooptions) |


<b>Example</b>:
    
```typescript
// example using React Navigation 
const navigationOptions = {library: NavigationLibraryType.ReactNavigation}; 

PendoSDK.setup('your.app.key', navigationOptions);  
```

<b>Example with initialization callbacks</b> (SDK 3.12.0+):

```typescript
const navigationOptions = {library: NavigationLibraryType.ReactNavigation}; 

PendoSDK.setup('your.app.key', navigationOptions, {
    onInitComplete: () => {
        console.log('Pendo SDK initialized successfully');
    },
    onInitFailed: () => {
        console.error('Pendo SDK initialization failed. Check your app key.');
    },
});
```
</details>


### `startSession`

```typescript 
static startSession(visitorId?: string, accountId?: string, visitorData?: object, accountData?: object): void
```

>Starts a mobile session with the provided visitor and account information. If a session is already in progress, the current session will terminate and a new session will begin. The termination of the app will also terminate the session.

>To generate an anonymous visitor, pass `null` as the visitorId. Visitor data and Account data are optional.

> No action will be taken if the visitor and account IDs do not change when calling the startSession API during an ongoing session. 
 
<details>    <summary> <b>Details</b><i> - Click to expand or collapse</i></summary>

<br>


<b>Class</b>: PendoSDK
<br><b>Kind</b>: static method
<br>
<b>Returns</b>: void
<br>

| Param  | Type | Description |
| :---: | :---: | :--- |
| visitorId | string | The session visitor ID. For an anonymous visitor set to `null` |
| accountId | string | The session account ID |
| visitorData | object | Additional visitor metadata |
| accountData | object | Additional account metadata |


<b>Example</b>:
    
```typescript
const visitorData = {'age': '21', 'country': 'USA'};
const accountData = {'Tier': '1', 'Size': 'Enterprise'};

PendoSDK.startSession('John Doe', 'ACME', visitorData, accountData);
```

</details>

### `setVisitorData`

```typescript 
static setVisitorData(visitorData: object): void
```

>Updates the visitor metadata of the ongoing session.
  
<details>    <summary> <b>Details</b><i> - Click to expand or collapse</i></summary>

<br>


<b>Class</b>: PendoSDK
<br><b>Kind</b>: static method
<br>
<b>Returns</b>: void
<br>

| Param  | Type | Description |
| :---: | :---: | :--- |
| visitorData | object | The visitor metadata to be updated |


<b>Example</b>:
    
```typescript
const visitorData = {'age': '25', 'country': 'UK', 'birthday': '01-01-1990'};
PendoSDK.setVisitorData(visitorData);
```

</details>

### `setAccountData`

```typescript 
static setAccountData(accountData: object): void

```

>Updates the account metadata of the ongoing session.
  
<details>    <summary> <b>Details</b><i> - Click to expand or collapse</i></summary>

<br>


<b>Class</b>: PendoSDK
<br><b>Kind</b>: static method
<br>
<b>Returns</b>: void
<br>

| Param  | Type | Description |
| :---: | :---: | :--- |
| accountData | object | The account metadata to be updated |


<b>Example</b>:
    
```typescript
const accountData = {'Tier': '2', 'size': 'Mid-Market', 'signing-date': '01-01-2020'};
PendoSDK.setAccountData(accountData);

```

</details>

### `endSession`

```typescript 
static endSession(): void
```

>Ends the active session and stops collecting analytics or showing guides to the user. A new session can be started by calling the startSession API.

>This API is commonly used when the user logs out of your application.


  
<details>    <summary> <b>Details</b><i> - Click to expand or collapse</i></summary>

<br>


<b>Class</b>: PendoSDK
<br><b>Kind</b>: static method
<br>
<b>Returns</b>: void
<br>

<b>Example</b>:
    
```typescript
PendoSDK.endSession(); 
```

</details>

### `track`

```typescript
static track(name: string, params?: object): void
```

>Sends a track event with the specified properties.

<details>
<summary> <b>Details</b><i> - Click to expand or collapse</i></summary><br>

<b>Class</b>: PendoSDK<br>
<b>Kind</b>: static method<br>
<b>Returns</b>: void<br>
<br>

| Param  | Type | Description |
| :---: | :---: | :--- |
| event | string | The track event name |
| properties | object | Additional metadata to be sent as part of the track event |

<b>Example:</b>

```typescript
// optional additional properties
const additionalProperties = {'Theme': 'Dark Mode'};

PendoSDK.track('App Opened', additionalProperties);
```
</details>

### `screenContentChanged`

```typescript
static screenContentChanged(): void
```

>This method manually triggers a rescan of the current screen layout hierarchy by the SDK. This API should be called on rare occasions where the delayed appearance of some elements on the screen is not recognized by the SDK.

>If multiple Page captures were used to tag all Features in the Page (where some Features exist only in some state of the Page), verify that all of the Page captures of the screen are configured with identical Page rules and Page identifiers for correct analytics and guide behavior.


<details>
<summary> <b>Details</b><i> - Click to expand or collapse</i></summary><br>
<b>Class</b>: PendoSDK<br>
<b>Kind</b>: static method<br>
<b>Returns</b>: void<br>

<br>
Example:

```typescript
PendoSDK.screenContentChanged();
```
</details>


### `sendClickAnalytic`

```typescript
static sendClickAnalytic(nativeID: string): void
```

>The API manually sends an RAClick analytic for the view during the ongoing session. Use the API only when Pendo does not automatically recognize a clickable Feature by passing in the nativeID of the view. Call the API in your code as part of the action implementation (ex. onPress, onTouchEnd, etc).

>This API's logic is only relevant for handling issues encountered in your Android app (similar edge cases are not known to us in iOS). Calling this API will not resolve issues in your iOS app. 


<details>
<summary> <b>Details</b><i> - Click to expand or collapse</i></summary><br>
<b>Class</b>: PendoSDK<br>
<b>Kind</b>: static method<br>
<b>Returns</b>: void<br>
<br>

| Param  | Type | Description |
| :---: | :---: | :--- |
| nativeID | string | The nativeID of the view to be used by the manual triggered RAClick analytic event |

<b>Example:</b>

```typescript
PendoSDK.sendClickAnalytic(myButton.nativeID);
```
</details>


### `pauseGuides`

```typescript 
static pauseGuides(dismissGuides: boolean): void
```

>Pauses any guides from appearing during an active session. If the `dismissGuides` value is set to `true`, then any visible guide will be dismissed. Calling this API affects the current session. Starting a new session reverts this logic, enabling guides to be presented.

<details>
<summary> <b>Details</b><i> - Click to expand or collapse</i></summary><br>
<b>Class:</b> PendoSDK<br>
<b>Kind:</b> static method<br>
<b>Returns:</b> void<br>
<br>

| Param  | Type | Description |
| :---: | :---: | :--- |
| dismissGuides | boolean | Determines whether the displayed guide, if one is visible, is dismissed when pausing the display of the further guides |

<b>Example:</b>

```typescript
PendoSDK.pauseGuides(false);
```
</details>


### `resumeGuides`

```typescript 
static resumeGuides(): void
```

>Resumes displaying guides during the ongoing session. This API reverses the logic of the `pauseGuides` API.

<details>
<summary> <b>Details</b><i> - Click to expand or collapse</i></summary><br>
<b>Class:</b> PendoSDK<br>
<b>Kind:</b> static method<br>
<b>Returns:</b> void<br>
<br>
<b>Example:</b>

```typescript
PendoSDK.resumeGuides();
```
</details>

### `dismissVisibleGuides`

```typescript 
static dismissVisibleGuides(): void
```

>Dismisses any visible guide.

<details>
<summary> <b>Details</b><i> - Click to expand or collapse</i></summary><br>
<b>Class:</b> PendoSDK<br>
<b>Kind:</b> static method<br>
<b>Returns:</b> void<br>
<br>
<b>Example:</b>

```typescript
PendoSDK.dismissVisibleGuides();
```
</details>

### `getDeviceId`

```typescript 
static async getDeviceId(): Promise<string | null>
```

>Returns the device's unique Pendo-generated ID. 

<details>
<summary> <b>Details</b><i> - Click to expand or collapse</i></summary><br>
<b>Class:</b> PendoSDK<br>
<b>Kind:</b> static method<br>
<b>Returns:</b> Promise &lt;string | null&gt; <br>
<br>
<b>Example:</b>

```typescript
const deviceId = await PendoSDK.getDeviceId();
```
</details>

### `getVisitorId`

```typescript 
static async getVisitorId(): Promise<string | null>
```

>Returns the ID of the visitor in the active session.

<details>
<summary> <b>Details</b><i> - Click to expand or collapse</i></summary><br>
<b>Class:</b> PendoSDK<br>
<b>Kind:</b> static method<br>
<b>Returns:</b> Promise &lt;string | null&gt; <br>
<br>
<b>Example:</b>

```typescript
const visitorId = await PendoSDK.getVisitorId();
```
</details>

### `getAccountId`

```typescript 
static async getAccountId(): Promise<string | null>
```

>Returns the ID of the account in the active session.

<details>
<summary><b>Details</b></summary>
<br>
<b>Class:</b> PendoSDK<br>
<b>Kind:</b> static method<br>
<b>Returns:</b> Promise &lt;string | null&gt;<br>
<br>
<b>Example:</b>

```typescript
const accountId = await PendoSDK.getAccountId();
```
</details>

### `setDebugMode`

```typescript 
static setDebugMode(isDebugEnabled: boolean): void
```

>Enable/disable debug logs from Pendo SDK. To debug the Pendo SDK we recommend calling this API before calling the setup API.

>Debug logs are turned off by default. Releasing your production app with the debug logs enabled is not recommended and may have performance repercussions on your app.

<details>    <summary> <b>Details</b><i> - Click to expand or collapse</i></summary>

<br>

<b>Class</b>: PendoSDK
<br><b>Kind</b>: static method
<br>
<b>Returns</b>: void
<br>

| Param  | Type | Description |
| :---: | :---: | :--- |
| isDebugEnabled | boolean | Set to `true` to enable debug logs, `false` to disable |


<b>Example</b>:

```typescript
PendoSDK.setDebugMode(true);

// example using React Navigation 
const navigationOptions = {library: NavigationLibraryType.ReactNavigation}; 

PendoSDK.setup('your.app.key', navigationOptions);  
```
</details>

<br>

## Navigation & Types

### `NavigationOptions`

```typescript 
NavigationOptions(library: NavigationLibraryType, navigation?: any)
```

>A NavigationOptions instance is required to call the setup API and establish a connection to Pendo's server.

<details>    <summary> <b>Details</b><i> - Click to expand or collapse</i></summary>

<br>

| Param  | Type | Description |
| :---: | :---: | :--- |
| library | NavigationLibraryType | The navigation library used by the app |
| navigation | any? | The navigation property is required if and only if the React Native Navigation library is used for navigation. |


<b>Example using React Navigation</b>:

```typescript
const navigationOptions = {library: NavigationLibraryType.ReactNavigation}; 
PendoSDK.setup('your.app.key', navigationOptions);  
```

<b>Example using React Native Navigation</b>:

```typescript
import { Navigation } from "react-native-navigation";

const navigationOptions = { library: NavigationLibraryType.ReactNativeNavigation, navigation: Navigation };
PendoSDK.setup('your.app.key', navigationOptions);  
```

<b>Example using Expo Router</b>:

```typescript
const navigationOptions = {library: NavigationLibraryType.ExpoRouter};
PendoSDK.setup('your.app.key', navigationOptions);
```
</details>

### `NavigationLibraryType`

```typescript 
enum NavigationLibraryType
```

>The navigation library used in your app. The available enum options include:
> - `ReactNativeNavigation` — For apps using React Native Navigation (Wix)
> - `ReactNavigation` — For apps using React Navigation
> - `ExpoRouter` — For apps using Expo Router
> - `Paper` — For apps using React Native Paper BottomNavigation
> - `Other` — For track events only mode (no automatic screen tracking)

### `PendoOptions`

```typescript 
interface PendoOptions {
    debugMode?: boolean;
    onInitComplete?: () => void;
    onInitFailed?: () => void;
    offlineMode?: boolean;
}
```

> [!NOTE]
> The `onInitComplete` and `onInitFailed` callbacks are available starting from SDK version **3.12.0**.

>Optional configuration passed to the `setup` API.

<details>    <summary> <b>Details</b><i> - Click to expand or collapse</i></summary>

<br>

| Param  | Type | Description |
| :---: | :---: | :--- |
| debugMode | boolean | Set to `true` to enable debug logs. Equivalent to calling `setDebugMode(true)` before `setup` |
| onInitComplete | () => void | Callback invoked when the SDK successfully initializes and validates the app key |
| onInitFailed | () => void | Callback invoked when SDK initialization fails (e.g., invalid app key, network error). On Android, the SDK auto-retries when network connectivity is restored |
| offlineMode | boolean | Set to `true` to turn on [offline mode](/other/offline-mode.md). Default `false`. Read once, when `setup` runs. Available from SDK 3.15.0 |


<b>Example</b>:

```typescript
const navigationOptions = {library: NavigationLibraryType.ReactNavigation};

PendoSDK.setup('your.app.key', navigationOptions, {
    onInitComplete: () => {
        console.log('Pendo SDK initialized successfully');
    },
    onInitFailed: () => {
        console.error('Pendo SDK initialization failed');
    },
});
```
</details>

## Session Replay — Privacy Configuration

> [!IMPORTANT]
> Session Replay privacy is first configured server-side through a **preset** (for example, masking all text, or masking input fields only). The `PendoReplayPrivacy` component lets you override that preset on individual elements from your React Native code. Privacy is enforced natively: the component wraps its children in a Pendo-owned native host view, and the native SDK reads the action during the Session Replay scan and applies it to that view and its subtree.

> An element's privacy is expressed with the `PendoPrivacyAction` enum: `PendoPrivacyAction.Mask`, `PendoPrivacyAction.Unmask`, `PendoPrivacyAction.Block`, or `PendoPrivacyAction.None`. An action applies to the element it wraps and **cascades down** to its descendants, unless a descendant sets its own action (see [Cascade & inheritance](#cascade--inheritance)).

> The component works on **iOS and Android**, on both the old architecture (Paper) and the New Architecture (Fabric), with no setup in your app — see [Platform & architecture support](#platform--architecture-support).

### `PendoReplayPrivacy`

```typescript
<PendoReplayPrivacy action={PendoPrivacyAction}>
    {children}
</PendoReplayPrivacy>
```

> A React component that sets a Session Replay privacy action on the element(s) it wraps, overriding the active preset for that subtree. It accepts all standard `ViewProps`, so it can be used in place of a `View` in your layout.

<details>    <summary> <b>Details</b><i> - Click to expand or collapse</i></summary>

<br>

<b>Import</b>: `import { PendoReplayPrivacy, PendoPrivacyAction } from 'rn-pendo-sdk';`
<br><b>Kind</b>: React component (extends `ViewProps`)
<br>

| Param  | Type | Description |
| :---: | :---: | :--- |
| action | PendoPrivacyAction | The privacy action to apply (`PendoPrivacyAction.Mask`, `PendoPrivacyAction.Unmask`, `PendoPrivacyAction.Block`, or `PendoPrivacyAction.None`) |
| children | ReactNode | The element(s) the action applies to |

> [!NOTE]
> `PendoReplayPrivacy` renders a real native view and pins `collapsable={false}` internally so the privacy tag is never dropped by view flattening. Wrap the smallest subtree that needs the rule; the action cascades to all descendants.

<b>Example</b>:

```typescript
import { PendoReplayPrivacy, PendoPrivacyAction } from 'rn-pendo-sdk';

// Redact the account balance text
<PendoReplayPrivacy action={PendoPrivacyAction.Mask}>
    <Text>Balance: $42,850.00</Text>
</PendoReplayPrivacy>

// Reveal marketing copy the preset would otherwise mask
<PendoReplayPrivacy action={PendoPrivacyAction.Unmask}>
    <Text>Public marketing copy — safe to show</Text>
</PendoReplayPrivacy>

// Hide an entire payment section (text, images, and media)
<PendoReplayPrivacy action={PendoPrivacyAction.Block}>
    <View>
        {/* payment fields... */}
    </View>
</PendoReplayPrivacy>

// Remove a previously applied rule; the subtree reverts to inherited/preset behavior
<PendoReplayPrivacy action={PendoPrivacyAction.None}>
    <Text>No explicit rule — inherits preset</Text>
</PendoReplayPrivacy>
```
</details>

### `PendoPrivacyAction`

```typescript
enum PendoPrivacyAction {
    Mask = 'mask',
    Unmask = 'unmask',
    Block = 'block',
    None = 'none',
}
```

> The value passed to the `action` prop of `PendoReplayPrivacy`.

<details>    <summary> <b>Details</b><i> - Click to expand or collapse</i></summary>

<br>

<b>Kind</b>: enum
<br>

| Value | Effect |
| :---: | :--- |
| PendoPrivacyAction.Mask | Redacts the element's **text**, which is rendered as asterisks in the replay. Text-only — does not affect images or media. |
| PendoPrivacyAction.Unmask | Reveals **text** that the active preset would otherwise mask. Text-only — does not reveal a blocked image or media. |
| PendoPrivacyAction.Block | Replaces the element (text, image, container, or media) with a layout-preserving gray placeholder, so its content is never captured. |
| PendoPrivacyAction.None | Removes any privacy action previously set on the element, so it falls back to its inherited action (from an ancestor) or the active preset. Not a force-reveal — use `PendoPrivacyAction.Unmask` to reveal text under a masked ancestor. |

> [!NOTE]
> `mask` and `unmask` affect **text only**. Images and other media are controlled by `block` together with the backend preset. To hide an image or a region, use `block`.

> [!NOTE]
> The enum values (`'mask'`, `'unmask'`, `'block'`, `'none'`) are the strings sent to the native SDK, so plain JavaScript callers can pass them directly. Any other value — including an empty string, `null`, or `undefined` — is treated as `PendoPrivacyAction.None` on both platforms, so a typo silently removes the rule rather than applying an unintended one. Prefer the enum so TypeScript catches this at compile time.

</details>

## Actions & behavior

> - **mask** — redacts the element's text, rendered as asterisks. Text-only.
> - **unmask** — reveals text that the preset would otherwise mask. Text-only.
> - **block** — replaces the element with a layout-preserving gray placeholder. Works for any element type: text, image, container, or media.
> - **none** — removes any rule previously set on the element, so it falls back to its inherited action or the active preset. Not a force-reveal.
>
> `mask` and `unmask` **never** affect images or media. Image and media capture is governed by `block` and the backend preset. To hide an image or region, use `block`. `mask` does not gray out an image, and `unmask` does not lift an image block.

> [!TIP]
> Use `PendoPrivacyAction.None` to clear a rule **in place** on a wrapper whose action is dynamic, without unmounting the subtree. Removing the `PendoReplayPrivacy` wrapper entirely would remount its children and reset their state; switching the action to `PendoPrivacyAction.None` keeps the subtree mounted while reverting to inherited/preset behavior.

## Cascade & inheritance

> A privacy action set on a `PendoReplayPrivacy` element applies to that element **and cascades down** the view hierarchy to all of its descendants, until a descendant overrides it with its own `PendoReplayPrivacy` action.

> [!IMPORTANT]
> **`block` is terminal.** Once an ancestor is blocked, a descendant `unmask` (or `mask`) cannot override the inherited `block` — the blocked subtree stays a placeholder.

<b>Example</b>:

```typescript
// Container is blocked -> the whole subtree is a gray placeholder
<PendoReplayPrivacy action={PendoPrivacyAction.Block}>
    <View>
        {/* This has NO effect: a descendant cannot escape an inherited block */}
        <PendoReplayPrivacy action={PendoPrivacyAction.Unmask}>
            <Text>Still blocked</Text>
        </PendoReplayPrivacy>
    </View>
</PendoReplayPrivacy>

// Container masks all text; a specific child is revealed
<PendoReplayPrivacy action={PendoPrivacyAction.Mask}>
    <View>
        <Text>Masked by the container</Text>
        <PendoReplayPrivacy action={PendoPrivacyAction.Unmask}>
            <Text>This child's text is shown</Text>
        </PendoReplayPrivacy>
    </View>
</PendoReplayPrivacy>
```

## Safety rails

> [!CAUTION]
> Sensitive inputs are **always masked**, even under an explicit `unmask`. This safety rail cannot be overridden. It covers password fields, credit-card fields, email and phone inputs, and any field with a matching autofill/keyboard type. Use `block` if you additionally want such a field rendered as a placeholder.

## Lists & virtualization

> Unlike the native `RecyclerView` APIs, `PendoReplayPrivacy` is **declarative**: the `action` prop is applied to the native host view on every render, so it also resets when a view is recycled. As long as `action` is driven by the row's data, each item gets the correct rule — there is no imperative "reset in bind" step to remember.

> [!IMPORTANT]
> Always bind `action` to the item's data, and prefer keeping the wrapper **mounted** with `action={PendoPrivacyAction.None}` for non-sensitive rows rather than conditionally adding/removing the `PendoReplayPrivacy` wrapper. Toggling the wrapper in and out is safe in a plain `FlatList` (off-screen rows unmount), but keeping it mounted with an explicit action is more robust in recycling lists such as `FlashList`, `RecyclerListView`, or a `FlatList` with `removeClippedSubviews`.

<b>Example</b>:

```typescript
const renderItem = ({ item }: { item: Row }) => (
    // Always render the wrapper; drive the action from the item's data so a
    // recycled row can never keep a previous row's rule.
    <PendoReplayPrivacy action={item.isSensitive ? PendoPrivacyAction.Mask : PendoPrivacyAction.None}>
        <Text>{item.value}</Text>
    </PendoReplayPrivacy>
);

<FlatList data={rows} renderItem={renderItem} keyExtractor={(r) => r.id} />
```

## Platform & architecture support

> `PendoReplayPrivacy` is backed by a native view manager on **iOS and Android**, and both are registered by the Pendo SDK itself. There is nothing to add to your `MainApplication`, `AppDelegate`, or `Podfile` beyond the standard Pendo setup.

| Architecture | iOS | Android |
| :--- | :--- | :--- |
| Old architecture (Paper) | Supported | Supported |
| New Architecture (Fabric) | Supported through React Native's legacy view-manager interop | Supported through React Native's legacy view-manager interop |

> On the New Architecture the component is mounted through React Native's interop layer for legacy view managers rather than a codegen (Fabric-native) component. This is an implementation detail: the JavaScript API, the props, and the privacy behavior are identical on both architectures.

> [!NOTE]
> If Session Replay privacy is not being applied on iOS with the New Architecture, check the Pendo log for:
> `PendoRNPrivacyView is not registered with the legacy-view-manager interop. PendoReplayPrivacy will have no native backing and mask/unmask/block/none will not be applied.`
> This line is logged at info level, or as a warning when [debug mode](#setdebugmode) is on. It means the wrapper rendered but no privacy action reached the native SDK.
