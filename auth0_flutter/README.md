![Auth0 Flutter SDK](https://cdn.auth0.com/website/sdks/banners/flutter-banner.png)

[![Package](https://img.shields.io/pub/v/auth0_flutter.svg)](https://pub.dartlang.org/packages/auth0_flutter)
[![Codecov](https://codecov.io/gh/auth0/auth0-flutter/branch/main/graph/badge.svg)](https://codecov.io/gh/auth0/auth0-flutter)
[![License](https://img.shields.io/github/license/auth0/auth0-flutter)](https://www.apache.org/licenses/LICENSE-2.0)
![Build Status](https://img.shields.io/github/actions/workflow/status/auth0/auth0-flutter/main.yml?style=flat)

<div>
📚 <a href="#documentation">Documentation</a> • 🚀 <a href="#getting-started">Getting started</a> • 🌐 <a href="#api-reference">API reference</a> • 💬 <a href="#feedback">Feedback</a>
</div>

## What's New

> 📖 **Migrating from auth0_flutter v2?** See the [v3 Migration Guide](V3_MIGRATION_GUIDE.md) for the raised platform requirements, changed defaults, and breaking changes.

**auth0_flutter** supports **Passkeys** on Android, iOS, and Web. On mobile, use `Auth0.api.passkeyLoginChallenge`/`passkeySignupChallenge`/`passkeyCredentialExchange`; on web, use the equivalent `Auth0Web.passkeyLoginChallenge`/`passkeySignupChallenge`/`getTokenByPasskey` (requires `auth0-spa-js` v2.24.0+). See the [Auth0 passkeys documentation](https://auth0.com/docs/authenticate/database-connections/passkeys) for setup instructions.

## Documentation

- Quickstarts: [Native](https://auth0.com/docs/quickstart/native/flutter/interactive) / [Web](https://auth0.com/docs/quickstart/spa/flutter/interactive) / [Windows](https://auth0.com/docs/quickstart/native/flutter-windows) - our interactive guide for quickly adding login, logout and user information to your app using Auth0
- [Sample app](https://github.com/auth0-samples/auth0-flutter-samples/tree/main/sample) - a full-fledged sample app integrated with Auth0
- [API documentation](https://pub.dev/documentation/auth0_flutter/latest/) - documentation auto-generated from the code comments that explains all the available features
- [Examples](https://github.com/auth0/auth0-flutter/blob/main/auth0_flutter/EXAMPLES.md) - examples that demonstrate the different ways in which this SDK can be used
- [FAQ](https://github.com/auth0/auth0-flutter/blob/main/auth0_flutter/FAQ.md) - frequently asked questions about the SDK
- [Docs Site](https://auth0.com/docs) - explore our Docs site and learn more about Auth0

## Getting Started

### Requirements

| Flutter     | Android         | iOS               | macOS             | Windows                          |
| :---------- | :-------------- | :---------------- | :---------------- | :------------------------------- |
| SDK 3.41.0+ | Android API 26+ | iOS 15+           | macOS 12+         | Windows 10+                      |
| Dart 3.11.0+ | Java 17+        | Swift 5.9+        | Swift 5.9+        | C++ 17, Visual Studio 2022       |
|             |                 | Xcode 15.x / 16.x | Xcode 15.x / 16.x | vcpkg (for dependencies)         |

### Installation

Add auth0_flutter into your project:

```sh
flutter pub add auth0_flutter
```

> 💡 **iOS/macOS dependency management:** [Swift Package Manager](https://docs.flutter.dev/packages-and-plugins/swift-package-manager) (SPM) is the **recommended** way to use auth0_flutter on iOS and macOS. If you have SPM enabled in Flutter (`flutter config --enable-swift-package-manager`), the plugin and its native dependencies are resolved via SPM automatically. Otherwise, CocoaPods is used as a fallback — no extra setup is required either way.
>
> ⚠️ **CocoaPods builds stay on Auth0.swift 3.2.0.** [Auth0.swift is no longer released to CocoaPods](https://github.com/auth0/Auth0.swift#readme), so with CocoaPods, auth0_flutter uses Auth0.swift 3.2.0, which will not receive further updates. Features that need a newer Auth0.swift, such as the [My Account profile API](EXAMPLES.md#managing-the-users-profile-beta), are only available with SPM; with CocoaPods they fail with an `UNSUPPORTED_PLATFORM` error. To keep receiving new features and fixes on iOS and macOS, enable SPM.

### Configure Auth0

#### 📱 Mobile/macOS

Head to the [Auth0 Dashboard](https://manage.auth0.com/#/applications/) and create a new **Native** application.

<details>
  <summary>Using an existing <strong>Native</strong> application?</summary>

Select the **Settings** tab of your [application's page](https://manage.auth0.com/#/applications/) and ensure that **Application Type** is set to `Native`. Avoid using other application types, as they have different configurations and may cause errors.

Scroll down and select the **Show Advanced Settings** link. Under **Advanced Settings**, select the **OAuth** tab and verify the following:

- Ensure that **JsonWebToken Signature Algorithm** is set to `RS256`
- Ensure that **OIDC Conformant** is enabled

Finally, if you made any changes don't forget to scroll to the end and press the **Save Changes** button.

</details>

##### Configure the callback and logout URLs

The callback and logout URLs are the URLs that Auth0 invokes to redirect back to your app. Auth0 invokes the callback URL after authenticating the user, and the logout URL after removing the session cookie.

> 💡 On iOS 17.4+ and macOS 14.4+ it is possible to use Universal Links as callback and logout URLs. When enabled, auth0_flutter will fall back to using a custom URL scheme on older iOS / macOS versions.
>
> Whenever possible, Auth0 recommends using Universal Links as a secure way to link directly to content within your iOS app. Custom URL schemes can be subject to [client impersonation attacks](https://datatracker.ietf.org/doc/html/rfc8252#section-8.6).
>
> **This feature requires Xcode 15.3+ and a paid Apple Developer account**.

Under the **Application URIs** section of the **Settings** page, configure the following URLs for your application for both **Allowed Callback URLs** and **Allowed Logout URLs**:

- Android: `SCHEME://YOUR_DOMAIN/android/YOUR_PACKAGE_NAME/callback`
- iOS: `https://YOUR_DOMAIN/ios/YOUR_BUNDLE_ID/callback,YOUR_BUNDLE_ID://YOUR_DOMAIN/ios/YOUR_BUNDLE_ID/callback`
- macOS: `https://YOUR_DOMAIN/macos/YOUR_BUNDLE_ID/callback,YOUR_BUNDLE_ID://YOUR_DOMAIN/macos/YOUR_BUNDLE_ID/callback`
- Windows: `YOUR_SCHEME://callback` (direct, no server) **or** `https://YOUR_HOSTED_DOMAIN/callback` (intermediary server — see below)

<details>
  <summary>Example</summary>

If your Auth0 domain was `company.us.auth0.com` and your package name (Android) or bundle ID (iOS/macOS) was `com.company.myapp`, then these values would be:

- Android: `https://company.us.auth0.com/android/com.company.myapp/callback`
- iOS: `https://company.us.auth0.com/ios/com.company.myapp/callback,com.company.myapp://company.us.auth0.com/ios/com.company.myapp/callback`
- macOS: `https://company.us.auth0.com/macos/com.company.myapp/callback,com.company.myapp://company.us.auth0.com/macos/com.company.myapp/callback`
- Windows (direct): `myapp://callback`
- Windows (intermediary server): `https://your-app.example.com/callback`

</details>

> 💡 **Windows**: Always pass `appCustomURL` — the custom-scheme URL your Windows app is registered to listen on (e.g. `myapp://callback`). Choose a scheme name unique to your application. You have two options for what to register in the Auth0 dashboard:
>
> - **Direct (recommended for most apps):** Pass only `appCustomURL`. Register your custom scheme (e.g. `myapp://callback`) in the dashboard. Auth0 redirects straight to the custom scheme and the plugin picks it up immediately.
>
> - **Intermediary server (better browser UX):** Also pass `redirectUrl` (login) or `returnTo` (logout) pointing to an HTTPS server you control. Register that HTTPS URL in the dashboard. Auth0 redirects to your server, which redirects onward to your custom scheme. This lets the server show a "Returning you to the app…" page and close cleanly, avoiding any hanging browser tab.

Take note of the **client ID** and **domain** values under the **Basic Information** section. You'll need these values in the next step.

##### Security Considerations for Custom URL Schemes

> ⚠️ **Important Security Information**
>
> Custom URL schemes (nonverifiable callback URIs) can be vulnerable to **app impersonation attacks**, where malicious apps could potentially intercept OAuth authorization codes by registering the same custom scheme on a device.
>
> **Recommended Best Practices:**
>
> - **Use HTTPS-based schemes whenever possible:**
>   - iOS 17.4+ / macOS 14.4+: Use Universal Links
>   - Android: Use Android App Links with HTTPS schemes
>   - These verifiable schemes cryptographically bind your app to your domain, preventing impersonation
>
> - **If you must use custom URL schemes:**
>   - Implement additional security measures such as PKCE (Proof Key for Code Exchange), which is automatically enabled in this SDK
>   - Consider using short-lived authorization codes
>   - Implement additional client-side validation
>   - Be aware that custom schemes offer no protection against malicious apps on the same device
>
> - **For Windows applications:** A custom URL scheme is required. Choose a scheme unique to your app (e.g. `myapp://`). When using the direct pattern, PKCE (automatically enabled) is your primary protection. When using the intermediary server pattern, also ensure the server endpoint validates the `state` parameter and uses HTTPS
>
> 📖 For more details about app impersonation risks and mitigation strategies, see [Auth0's Security Guidance: Measures Against App Impersonation](https://auth0.com/docs/secure/security-guidance/measures-against-app-impersonation)

#### 🌐 Web

Head to the [Auth0 Dashboard](https://manage.auth0.com/#/applications/) and create a new **Single Page** application.

<details>
  <summary>Using an existing <strong>Single Page</strong> application?</summary>

Select the **Settings** tab of your [application's page](https://manage.auth0.com/#/applications/) and ensure that **Application Type** is set to `Single Page Application`.

Then, scroll down and select the **Show Advanced Settings** link. Under **Advanced Settings**, select the **OAuth** tab and verify the following:

- Ensure that **JsonWebToken Signature Algorithm** is set to `RS256`
- Ensure that **OIDC Conformant** is enabled

If you made any changes don't forget to scroll to the end and press the **Save Changes** button.

Finally, head over to the **Credentials** tab and ensure that **Authentication Methods** is set to `None`.

</details>

Next, configure the following URLs for your application under the **Application URIs** section of the **Settings** page:

- Allowed Callback URLs: `http://localhost:3000`
- Allowed Logout URLs: `http://localhost:3000`
- Allowed Web Origins: `http://localhost:3000`

> 💡 These URLs should reflect the origins that your app is running on. **Allowed Callback URLs** may also include a path, depending on where you're calling auth0_flutter's `onLoad()` method –[see below](#-web-2).

> 💡 Make sure to use port `3000` when running your app: `flutter run -d chrome --web-port 3000`.

> 💡 Compile with WASM by running the app: `flutter run -d chrome --web-port 3000 --wasm`.

Take note of the **client ID** and **domain** values under the **Basic Information** section. You'll need these values in the next step.

### Configure the SDK

#### 📱 Mobile/macOS/Windows

Start by importing `auth0_flutter/auth0_flutter.dart`.

```dart
import 'package:auth0_flutter/auth0_flutter.dart';
```

Then, instantiate the `Auth0` class, providing your domain and client ID values from the previous step:

```dart
final auth0 = Auth0('YOUR_AUTH0_DOMAIN', 'YOUR_AUTH0_CLIENT_ID');
```

##### Android: Configure manifest placeholders

Open the `android/app/build.gradle` file and add the following manifest placeholders inside **android > defaultConfig**.

```groovy
// android/build.gradle

android {
    // ...
    defaultConfig {
        // ...
        // Add the following line
        manifestPlaceholders += [auth0Domain: "YOUR_AUTH0_DOMAIN", auth0Scheme: "https"]
    }
    // ...
}
```

<details>
  <summary>Example</summary>

If your Auth0 domain was `company.us.auth0.com`, then the manifest placeholders line would be:

```groovy
manifestPlaceholders = [auth0Domain: "company.us.auth0.com", auth0Scheme: "https"]
```

</details>

<details>
  <summary>Not using web authentication?</summary>

If you don't plan to use web authentication, you will notice that the compiler will still prompt you to provide the `manifestPlaceholders` values, since the `RedirectActivity` included in this library will require them, and the Gradle tasks won't be able to run without them.

Re-declare the activity manually using `tools:node="remove"` in the `android/src/main/AndroidManifest.xml` file to make the [manifest merger](https://developer.android.com/studio/build/manage-manifests/#merge-manifests) remove it from the final manifest file. Additionally, one more unused activity can be removed from the final APK by using the same process. A complete snippet to achieve this is:

```xml
<!-- android/src/main/AndroidManifest.xml -->

<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:tools="http://schemas.android.com/tools"
    package="com.company.myapp">
    <application android:theme="@style/AppTheme">
        <!-- ... -->
        <activity
            android:name="com.auth0.android.provider.AuthenticationActivity"
            tools:node="remove"/>
        <!-- Optional: Remove RedirectActivity -->
        <activity
            android:name="com.auth0.android.provider.RedirectActivity"
            tools:node="remove"/>
        <!-- ... -->
    </application>
</manifest>
```

</details>

> 💡 `https` schemes require enabling [Android App
> Links](https://auth0.com/docs/get-started/applications/enable-android-app-links-support). You can
> read more about setting this value in the [Auth0.Android SDK
> README](https://github.com/auth0/Auth0.Android#a-note-about-app-deep-linking).

> Whenever possible, Auth0 recommends using [Android App Links](https://auth0.com/docs/applications/enable-android-app-links) as a secure way to link directly to content within your app. Custom URL schemes can be subject to [client impersonation attacks](https://datatracker.ietf.org/doc/html/rfc8252#section-8.6).

> 💡 If your Android app is using [product flavors](https://developer.android.com/studio/build/build-variants#product-flavors), you might need to specify different manifest placeholders for each flavor.

##### Android: Biometric authentication

> ⚠️ On Android, your app's `MainActivity.kt` file must extend `FlutterFragmentActivity` instead of `FlutterActivity` for biometric prompts to work.

##### iOS/macOS: Configure the associated domain

> ⚠️ This step requires a paid Apple Developer account. It is needed to use Universal Links as callback and logout URLs.
> Skip this step to use a custom URL scheme instead.

Select the **Settings** tab of your [application's page](https://manage.auth0.com/#/applications/), scroll to the end, and open **Advanced Settings > Device Settings**. In the **iOS** section, set **Team ID** to your [Apple Team ID](https://developer.apple.com/help/account/manage-your-team/locate-your-team-id/), and **App ID** to your app's bundle identifier.

![Screenshot of the iOS section inside the Settings page of the Auth0 application](https://github.com/auth0/Auth0.swift/assets/5055789/7eb5f6a2-7cc7-4c70-acf3-633fd72dc506)

This will add your app to your Auth0 tenant's `apple-app-site-association` file.

Next, open your app in Xcode by running `open ios/Runner.xcworkspace` (or `open macos/Runner.xcworkspace` for macOS). Go to the **Signing and Capabilities** [tab](https://developer.apple.com/documentation/xcode/adding-capabilities-to-your-app#Add-a-capability) of the **Runner** target settings, and press the **+ Capability** button. Then select **Associated Domains**.

![Screenshot of the capabilities library inside Xcode](https://github.com/auth0/Auth0.swift/assets/5055789/3f7b0a70-c36c-46bf-9441-29f98724204a)

Under **Associated Domains**, add the following [entry](https://developer.apple.com/documentation/xcode/configuring-an-associated-domain#Define-a-service-and-its-associated-domain):

```text
webcredentials:YOUR_AUTH0_DOMAIN
```

<details>
  <summary>Example</summary>

If your Auth0 Domain were `example.us.auth0.com`, then this value would be:

```text
webcredentials:example.us.auth0.com
```
</details>

If you have a [custom domain](https://auth0.com/docs/customize/custom-domains), replace `YOUR_AUTH0_DOMAIN` with your custom domain.

> ⚠️ For the associated domain to work, your app must be signed with your team certificate **even when building for the iOS simulator**. Make sure you are using the Apple Team whose Team ID is configured in the **Settings** page of your application.

##### Windows: Configure protocol handler

> ⚠️ **Runner integration required.** The Windows authentication flow depends on callback plumbing that must be added to your app's runner (`windows/runner/main.cpp`). The Flutter plugin itself does not automatically receive protocol-scheme activations from the OS — your runner must capture the custom-scheme callback URI and pass it to the plugin via the `PLUGIN_STARTUP_URL` environment variable. Copy the reference implementation from the [example runner](example/windows/runner/main.cpp) and adapt it to your own `wWinMain`. Update the callback prefix constant to match your chosen scheme. The key pieces are:
>
> 1. **Single-instance mutex** — ensures a second launch triggered by the OS protocol handler forwards its URI to the already-running instance rather than starting a new one.
> 2. **Pipe server** — the already-running instance listens on a named pipe (`\\.\pipe\auth0flutter_pipe`) for the URI forwarded by the second launch, validates it, and writes it to `PLUGIN_STARTUP_URL`.
> 3. **Startup URI capture** — on first launch the runner writes `argv[1]` (the protocol-scheme URI, if present) directly to `PLUGIN_STARTUP_URL` before Flutter starts.
>
> Without this integration, `login()` will always time out with `USER_CANCELLED` on a standard consumer app because the callback never reaches the waiting plugin.

You have two options for how Auth0 delivers the callback to your app:

---

###### Option A — Direct custom-scheme redirect (recommended)

Register your custom scheme directly as the callback URL in your Auth0 dashboard:

- **Allowed Callback URLs**: `myapp://callback`
- **Allowed Logout URLs**: `myapp://callback`

Pass `appCustomURL` (the custom scheme your app listens on). No `redirectUrl` is needed — `appCustomURL` is used as the `redirect_uri` automatically:

```dart
final credentials = await auth0.windowsWebAuthentication().login(
  appCustomURL: 'myapp://callback',
);
```

Auth0 redirects straight to the custom scheme. The Windows OS hands the URL to your app and authentication completes immediately. The browser may leave a blank or protocol-handler tab open afterwards — this is a browser behaviour, not an error, and does not affect the login result.

---

###### Option B — Intermediary server redirect (better browser UX)

If leaving a blank tab open is unacceptable for your users, you can route the callback through a lightweight HTTPS server you control. The server receives the Auth0 redirect and immediately redirects onward to your custom scheme (e.g. `myapp://callback`), giving it the opportunity to show a clean "Returning you to the app…" page before the tab closes.

Register your server endpoint in the Auth0 dashboard:

- **Allowed Callback URLs**: `https://your-app.example.com/callback`
- **Allowed Logout URLs**: `https://your-app.example.com/logout`

Pass both `appCustomURL` (what the app listens on) and `redirectUrl` (what Auth0 redirects to):

```dart
final credentials = await auth0.windowsWebAuthentication().login(
  appCustomURL: 'myapp://callback',
  redirectUrl: 'https://your-app.example.com/callback',
);
```

Minimal server implementation (Node.js/Express). Replace `myapp` with your chosen scheme:

```javascript
app.get('/callback', (req, res) => {
  const { code, state, error, error_description } = req.query;
  if (error) {
    res.redirect(`myapp://callback?error=${error}&error_description=${encodeURIComponent(error_description)}`);
  } else {
    res.redirect(`myapp://callback?code=${code}&state=${state}`);
  }
});
```

> ⚠️ Validate the `state` parameter on your server before forwarding to your custom scheme to prevent open-redirect abuse. The SDK also validates `state` client-side as part of PKCE, but defence-in-depth is recommended.

---

Both options use PKCE automatically — no additional configuration is required for security.

#### 🌐 Web

Start by importing `auth0_flutter/auth0_flutter_web.dart`.

```dart
import 'package:auth0_flutter/auth0_flutter_web.dart';
```

Then, instantiate the `Auth0Web` class, providing your domain and client ID values from the previous step:

```dart
final auth0Web = Auth0Web('YOUR_AUTH0_DOMAIN', 'YOUR_AUTH0_CLIENT_ID');
```

> ⚠️ You should have only one instance of this class.

Finally, in your `index.html` add the following `<script>` tag:

```html
<script src="https://cdn.auth0.com/js/auth0-spa-js/2.30/auth0-spa-js.production.js" defer></script>
```

> ⚠️ If you use [Custom Token Exchange](EXAMPLES.md#custom-token-exchange) with delegation/impersonation (an actor token), you must reference `auth0-spa-js` **2.20.0 or later**. Actor-token support was added to the underlying SPA SDK in [2.20.0](https://github.com/auth0/auth0-spa-js/releases/tag/v2.20.0); older versions silently drop the actor token, so the returned ID token has no `act` claim and `credentials.user.actor` is `null`.

> ⚠️ Enforcement of the [`session_expiry` upstream-IdP session ceiling](EXAMPLES.md#-session-expiry-from-an-upstream-idp) requires `auth0-spa-js` **2.22.0 or later** on the web. Support was added to the underlying SPA SDK in [2.22.0](https://github.com/auth0/auth0-spa-js/releases/tag/v2.22.0).

> ⚠️ [Passkeys on the web](EXAMPLES.md#passkeys-on-the-web) (`passkeySignupChallenge`/`passkeyLoginChallenge`/`getTokenByPasskey`) require `auth0-spa-js` **2.24.0 or later**. The passkey API was added to the underlying SPA SDK in [2.24.0](https://github.com/auth0/auth0-spa-js/releases/tag/v2.24.0); older versions do not expose it.

> ⚠️ [Identifier verification during passkey signup on the web](EXAMPLES.md#identifier-verification-on-the-web) (`verificationRequired`, `deliveryMethod`, and `verification`) requires `auth0-spa-js` **2.29.0 or later**. Support was added to the underlying SPA SDK in [2.29.0](https://github.com/auth0/auth0-spa-js/releases/tag/v2.29.0).

> ⚠️ The [My Account API on the web](EXAMPLES.md#my-account-on-the-web) (`Auth0Web.myAccount`) requires `auth0-spa-js` **2.21.1 or later**. The `MyAccountApiClient` was added to the underlying SPA SDK in [2.21.0](https://github.com/auth0/auth0-spa-js/releases/tag/v2.21.0), and enrollment verification was fixed in [2.21.1](https://github.com/auth0/auth0-spa-js/releases/tag/v2.21.1); with older versions, calls fail with a `MyAccountException`. `getUserProfile` and `updateUserProfile` require **2.30.0 or later**, where they were [added](https://github.com/auth0/auth0-spa-js/releases/tag/v2.30.0).

### Logging in

#### 📱 Mobile/macOS

Present the [Universal Login](https://auth0.com/docs/authenticate/login/auth0-universal-login) page in the `onPressed` callback of your **Login** button.

```dart
// Use a Universal Link callback URL on iOS 17.4+ / macOS 14.4+
// useHTTPS is ignored on Android
final credentials = await auth0.webAuthentication().login(useHTTPS: true);

// Access token -> credentials.accessToken
// User profile -> credentials.user
```

auth0_flutter automatically stores the user's credentials using the built-in [Credentials Manager](#credentials-manager) instance. You can access this instance through the `credentialsManager` property:

```dart
final credentials = await auth0.credentialsManager.credentials();
```

#### 🪟 Windows

Windows uses `windowsWebAuthentication()`. `appCustomURL` is always required — it is the custom-scheme URL your Windows app listens on. `redirectUrl` is optional and only needed when using an intermediary HTTPS server (see [Windows configuration](#windows-configure-protocol-handler) above).

```dart
// Option A — direct custom-scheme redirect (simplest)
// appCustomURL is used as redirect_uri automatically
final credentials = await auth0.windowsWebAuthentication().login(
  appCustomURL: 'myapp://callback',
);

// Option B — intermediary HTTPS server (cleaner browser UX)
// Auth0 redirects to redirectUrl; your server redirects on to appCustomURL
final credentials = await auth0.windowsWebAuthentication().login(
  appCustomURL: 'myapp://callback',
  redirectUrl: 'https://your-app.example.com/callback',
);

// Access token -> credentials.accessToken
// User profile -> credentials.user
```

Logging out also requires `appCustomURL`. `returnTo` is optional — if omitted, `appCustomURL` is used as the `returnTo` value in the Auth0 logout URL:

```dart
// Option A — direct custom-scheme redirect (simplest)
// appCustomURL is used as returnTo automatically
await auth0.windowsWebAuthentication().logout(
  appCustomURL: 'myapp://callback',
);

// Option B — intermediary HTTPS server
// Auth0 redirects to returnTo; your server redirects on to appCustomURL
await auth0.windowsWebAuthentication().logout(
  appCustomURL: 'myapp://callback',
  returnTo: 'https://your-app.example.com/logout',
);
```

> ⚠️ **Credentials are not automatically stored on Windows.** You must manually store and manage the `credentials` object returned from `login()` (e.g., using `shared_preferences` or secure storage).

For other comprehensive examples, see the [EXAMPLES.md](EXAMPLES.md) document.

#### 🌐 Web

Start by calling the `onLoad()` method in your app's `initState()`.

```dart
@override
  void initState() {
    super.initState();

    if (kIsWeb) {
      auth0Web.onLoad().then((final credentials) => {
        if (credentials != null) {
          // Logged in!
          // auth0_flutter automatically stores the user's credentials in the
          // built-in cache.
          //
          // Access token -> credentials.accessToken
          // User profile -> credentials.user
        } else {
          // Not logged in
        }
      });
    }
  }
```

Then, redirect to the [Universal Login](https://auth0.com/docs/authenticate/login/auth0-universal-login) page in the `onPressed` callback of your **Login** button.

```dart
if (kIsWeb) {
  await auth0Web.loginWithRedirect(redirectUrl: 'http://localhost:3000');
}
```

<details>
  <summary>Using a popup</summary>

Instead of redirecting to the Universal Login page, you can open it in a popup window.

```dart
if (kIsWeb) {
  final credentials = await auth0Web.loginWithPopup();
}
```

To provide your own popup window, create it using the `window.open()` HTML API and set `popupWindow` to the result.
You may want to do this if certain browsers (like Safari) block the popup by default; in this scenario, creating your own and passing it to `loginWithPopup()` may fix it.

```dart
final popup = window.open('', '', 'width=400,height=800');
final credentials = await auth0Web.loginWithPopup(popupWindow: popup);
```

> ⚠️ This requires that `dart:html` be imported into the plugin package, which may generate [the warning](https://dart-lang.github.io/linter/lints/avoid_web_libraries_in_flutter.html) 'avoid_web_libraries_in_flutter'.

</details>

> 💡 You need to import the `'flutter/foundation.dart'` library to access the `kIsWeb` constant. If your app does not support other platforms, you can remove this condition.

For other comprehensive examples, see the [EXAMPLES.md](EXAMPLES.md) document.

### Using DPoP (Demonstrating Proof of Possession)

Auth0 Flutter SDK supports [DPoP (Demonstrating Proof of Possession)](https://datatracker.ietf.org/doc/html/rfc9449), a security mechanism that cryptographically binds access tokens to your client, preventing token theft and replay attacks.

**Quick Start:**

```dart
// Mobile (Android/iOS)
final credentials = await auth0
    .webAuthentication()
    .login(useDPoP: true, useHTTPS: true);

// Web
final auth0Web = Auth0Web(
  'YOUR_AUTH0_DOMAIN',
  'YOUR_AUTH0_CLIENT_ID',
  useDPoP: true,
);
```

**Key Benefits:**
- 🔒 Enhanced security through cryptographic token binding
- 🛡️ Protection against token theft and replay attacks
- 🌐 Full cross-platform support (Web, Android, iOS)

**Platform Support:**

| Feature | Web | iOS | Android |
|---------|-----|-----|---------|
| Login with DPoP | ✅ | ✅ | ✅ |
| CredentialsManager with DPoP | ✅ | ✅ | ✅ |
| Token Refresh with DPoP | ✅ | ✅ | ✅ |
| Manual DPoP APIs (`getDPoPHeaders()`, `clearDPoPKey()`) | ✅ | ✅ | ✅ |

> **Note:** In most cases, DPoP is managed automatically when `useDPoP: true` is enabled. Manual DPoP APIs are available for advanced use cases where you need direct control over DPoP proof generation.

📖 **For complete DPoP documentation, examples, and troubleshooting, see [MIGRATION_GUIDE.md](MIGRATION_GUIDE.md)**

### iOS SSO Alert Box

![Screenshot of the SSO alert box](https://user-images.githubusercontent.com/5055789/198689762-8f3459a7-fdde-4c14-a13b-68933ef675e6.png)

Check the [FAQ](FAQ.md) for more information about the alert box that pops up **by default** when using web authentication on iOS.

> 💡 See also [this blog post](https://developer.okta.com/blog/2022/01/13/mobile-sso) for a detailed overview of Single Sign-On (SSO) on iOS.

### Android: Handle Process Death During Login

On Android, some device manufacturers (Samsung, Xiaomi, Huawei, Oppo, Vivo) aggressively kill backgrounded apps to reclaim memory. If the OS kills your app while the user is completing authentication in the browser, the SDK automatically recovers the PKCE state and completes the token exchange when the app is restored.

To receive the recovered credentials, listen to the `onCredentialsRecovered` stream early in your app lifecycle:

```dart
late StreamSubscription<Credentials> _processDeathSub;

@override
void initState() {
  super.initState();
  _processDeathSub = auth0
      .webAuthentication()
      .onCredentialsRecovered
      .listen((credentials) {
    // User was authenticated after process death recovery
    setState(() {
      _isLoggedIn = true;
      _credentials = credentials;
    });
  });
}

@override
void dispose() {
  _processDeathSub.cancel();
  super.dispose();
}
```

> ⚠️ Without this listener, the credentials are recovered internally but your app will not receive them — the user will appear logged out despite a successful login.

> 💡 This is an Android-only API. On iOS, `ASWebAuthenticationSession` handles the lifecycle automatically. On web, state is persisted in localStorage.

### Common Tasks

### 📱 Mobile/macOS

- [Check for stored credentials](EXAMPLES.md#check-for-stored-credentials) - check if the user is already logged in when your app starts up.
- [Retrieve stored credentials](EXAMPLES.md#retrieve-stored-credentials) - fetch the user's credentials from the storage, automatically renewing them if they have expired.
- [Retrieve user information](EXAMPLES.md#retrieve-user-information) - fetch the latest user information from the `/userinfo` endpoint.
- [Log in with passkeys](EXAMPLES.md#log-in-with-passkeys) - authenticate an existing user with a passkey using the platform authenticator (iOS/Android; see [Passkeys on the Web](EXAMPLES.md#passkeys-on-the-web) for the web equivalent).
- [Sign up with passkeys](EXAMPLES.md#sign-up-with-passkeys) - register a new user with a passkey using the platform authenticator (iOS/Android; see [Passkeys on the Web](EXAMPLES.md#passkeys-on-the-web) for the web equivalent).
- [Verify identifiers during passkey signup](EXAMPLES.md#verify-identifiers-during-passkey-signup) - collect and send the one-time codes that verify the user's email or phone number when signing up with a passkey, and retry after a wrong code.
- [Native to Web SSO](EXAMPLES.md#native-to-web-sso) - obtain a session transfer token to authenticate a WebView without re-prompting the user.
- [Multi-Factor Authentication (MFA)](EXAMPLES.md#-multi-factor-authentication-mfa) - complete an MFA flow mid-login using an `mfa_token`: list, challenge, enroll, and verify factors.
- [Handle Android process death](#android-handle-process-death-during-login) - recover credentials when the OS kills your app during login.

### 🪟 Windows

- **Custom Protocol Handler**: Windows uses a custom URL scheme that you choose (e.g. `myapp://`). Auth0 can redirect to it directly (no server needed) or via an intermediary HTTPS server for a cleaner browser UX — see the [Windows configuration section](#windows-configure-protocol-handler) above
- **No Credentials Manager**: Credential storage is not currently supported on Windows. Credentials must be managed manually in your app
- **C++ SDK**: The Windows implementation is built with native C++ using PKCE for secure authentication
- **Unit Tests**: Comprehensive unit tests for Windows OAuth helpers are available in `windows/test/`

### 🌐 Web

- [Handling credentials on the web](EXAMPLES.md#handling-credentials-on-the-web) - how to check and retrieve credentials on the web platform.
- [Multi-Factor Authentication (MFA)](EXAMPLES.md#-multi-factor-authentication-mfa) - complete an MFA flow mid-login using an `mfa_token`. Backed by [auth0-spa-js](https://github.com/auth0/auth0-spa-js) and requires auth0-spa-js v2.21.0+ loaded on your page.
- [Passkeys on the Web](EXAMPLES.md#passkeys-on-the-web) - authenticate with a passkey using the browser's WebAuthn API. Backed by [auth0-spa-js](https://github.com/auth0/auth0-spa-js) and requires auth0-spa-js v2.24.0+ loaded on your page.
- [My Account on the Web](EXAMPLES.md#my-account-on-the-web) - let signed-in users list, enroll, update, and delete their MFA methods. Backed by [auth0-spa-js](https://github.com/auth0/auth0-spa-js) and requires auth0-spa-js v2.21.1+ loaded on your page.

## API reference

### 📱 Mobile/macOS/Windows

#### Web Authentication

- [login](https://pub.dev/documentation/auth0_flutter/latest/auth0_flutter/WebAuthentication/login.html)
- [logout](https://pub.dev/documentation/auth0_flutter/latest/auth0_flutter/WebAuthentication/logout.html)
- [onCredentialsRecovered](https://pub.dev/documentation/auth0_flutter/latest/auth0_flutter/WebAuthentication/onCredentialsRecovered.html) - stream of credentials recovered after Android process death

> 💡 **Windows**: Always pass `appCustomURL` — the custom-scheme URL your app listens on. Pass `redirectUrl` (login) or `returnTo` (logout) only when routing through an intermediary HTTPS server. See the [Windows configuration section](#windows-configure-protocol-handler) above for both options.

#### API

- [login](https://pub.dev/documentation/auth0_flutter/latest/auth0_flutter/AuthenticationApi/login.html)
- [renewCredentials](https://pub.dev/documentation/auth0_flutter/latest/auth0_flutter/AuthenticationApi/renewCredentials.html)
- [resetPassword](https://pub.dev/documentation/auth0_flutter/latest/auth0_flutter/AuthenticationApi/resetPassword.html)
- [signup](https://pub.dev/documentation/auth0_flutter/latest/auth0_flutter/AuthenticationApi/signup.html)
- [userProfile](https://pub.dev/documentation/auth0_flutter/latest/auth0_flutter/AuthenticationApi/userProfile.html)
- [passkeyLoginChallenge](https://pub.dev/documentation/auth0_flutter/latest/auth0_flutter/AuthenticationApi/passkeyLoginChallenge.html) - request a WebAuthn assertion challenge to log in an existing user with a passkey (iOS 16.6+ / Android 9+)
- [passkeySignupChallenge](https://pub.dev/documentation/auth0_flutter/latest/auth0_flutter/AuthenticationApi/passkeySignupChallenge.html) - request a WebAuthn attestation challenge to register a new user with a passkey (iOS 16.6+ / Android 9+)
- [passkeyCredentialExchange](https://pub.dev/documentation/auth0_flutter/latest/auth0_flutter/AuthenticationApi/passkeyCredentialExchange.html) - exchange a passkey credential (assertion or attestation) for Auth0 tokens

#### Credentials Manager

> ⚠️ **Note**: Credentials Manager is available on Mobile (Android/iOS) and macOS platforms only. Windows does not currently support credential storage. On Windows, you must manually manage credentials returned from `login()`.

- [credentials](https://pub.dev/documentation/auth0_flutter/latest/auth0_flutter/DefaultCredentialsManager/credentials.html)
- [hasValidCredentials](https://pub.dev/documentation/auth0_flutter/latest/auth0_flutter/DefaultCredentialsManager/hasValidCredentials.html)
- [storeCredentials](https://pub.dev/documentation/auth0_flutter/latest/auth0_flutter/DefaultCredentialsManager/storeCredentials.html)
- [clearCredentials](https://pub.dev/documentation/auth0_flutter/latest/auth0_flutter/DefaultCredentialsManager/clearCredentials.html)
- [ssoCredentials](https://pub.dev/documentation/auth0_flutter/latest/auth0_flutter/DefaultCredentialsManager/ssoCredentials.html)
- [getApiCredentials](https://pub.dev/documentation/auth0_flutter/latest/auth0_flutter/DefaultCredentialsManager/getApiCredentials.html)
- [clearApiCredentials](https://pub.dev/documentation/auth0_flutter/latest/auth0_flutter/DefaultCredentialsManager/clearApiCredentials.html)

#### My Account API

The My Account API allows users to manage their own multi-factor authentication (MFA) methods. Available on **mobile (Android/iOS)** and **Web** (see `myAccount` in the Web API reference below and [My Account on the Web](EXAMPLES.md#my-account-on-the-web)).

The My Account API requires an access token issued for the `https://{domain}/me/` audience. The recommended approach is to log in **once** with the `offline_access` scope, then exchange the stored refresh token for a My Account–scoped token — rather than launching a second interactive login. This mirrors the other Auth0 SDKs.

```dart
// 1. Log in once for your app, requesting offline_access to get a refresh token.
final credentials = await auth0.webAuthentication().login(
  scopes: {'openid', 'profile', 'email', 'offline_access'},
);
await auth0.credentialsManager.storeCredentials(credentials);

// 2. Exchange the stored refresh token for a token scoped to the My Account API.
final myAccountCredentials = await auth0.credentialsManager.getApiCredentials(
  audience: 'https://YOUR_DOMAIN/me/',
  scope: {
    'read:me:authentication_methods',
    'create:me:authentication_methods',
    'update:me:authentication_methods',
    'delete:me:authentication_methods',
    'read:me:factors',
  },
);
```

> `getApiCredentials` returns a **separate**, audience-scoped token; it does **not** replace the application credentials stored via `storeCredentials`. Exchanging the refresh token requires [Multi-Resource Refresh Tokens (MRRT)](https://auth0.com/docs/secure/tokens/refresh-tokens/multi-resource-refresh-token) to be enabled for your tenant.

Then create the My Account client and use it:

```dart
final myAccount = auth0.myAccount(accessToken: myAccountCredentials.accessToken);

// List enrolled MFA methods
final methods = await myAccount.getAuthenticationMethods();

// Optionally filter by type
final phones = await myAccount.getAuthenticationMethods(
  type: AuthenticationMethodType.phone,
);

// List available factors
final factors = await myAccount.getFactors();

// Enroll a new phone factor
final challenge = await myAccount.enrollPhone(
  phoneNumber: '+1234567890',
  type: PhoneType.sms,
);

// Verify enrollment with OTP (phone, email, TOTP)
await myAccount.verifyOtp(
  id: challenge.id,
  authSession: challenge.authSession,
  otp: '123456',
  factorType: 'phone', // 'phone' | 'email' | 'totp'
);

// Update an existing method (e.g. rename, change preferred channel)
await myAccount.updateAuthenticationMethod(
  id: 'method_id',
  name: 'My personal phone',
  preferredAuthenticationMethod: PhoneType.voice,
);

// Delete a method
await myAccount.deleteAuthenticationMethod(id: 'method_id');
```

Other enrollment methods: `enrollEmail`, `enrollTotp`, `enrollPush`, `enrollRecoveryCode`.

Push notification and recovery code enrollments are confirmed without an OTP using `confirmEnrollment`:

```dart
final challenge = await myAccount.enrollPush();
// ...complete the out-of-band step, then:
await myAccount.confirmEnrollment(
  id: challenge.id,
  authSession: challenge.authSession,
  factorType: 'push-notification', // 'push-notification' | 'recovery-code'
);
```

##### Passkey enrollment

A signed-in user can add a passkey as a new authentication method. Like passkey login and signup, the SDK handles only the Auth0 API calls — presenting the OS passkey UI is left to your app:

```dart
// 1. Request an enrollment challenge.
final challenge = await myAccount.enrollPasskeyChallenge();

// 2. Present the OS passkey-creation UI in your app (not provided by the SDK)
//    using `challenge.authParamsPublicKey`, then build a PasskeyCredential from
//    the resulting WebAuthn attestation.
final credential = PasskeyCredential(
  id: '...',
  rawId: '...',
  type: 'public-key',
  response: PasskeyAuthenticatorResponse(
    clientDataJSON: '...',
    attestationObject: '...',
  ),
);

// 3. Submit the credential to complete enrollment.
final method = await myAccount.enrollPasskey(
  challenge: challenge,
  credential: credential,
);
```

The access token must include the `create:me:authentication_methods` scope. See [Enrolling a passkey](EXAMPLES.md#enrolling-a-passkey) for the full example.

##### User profile [Beta]

A signed-in user can read and update their own profile. Each field comes with a `profilePolicy` entry that tells whether the user can edit it:

```dart
final profile = await myAccount.getUserProfile();
final canEditGivenName =
    profile.profilePolicy?['/given_name']?.access == ProfileFieldAccess.readWrite;

final updated = await myAccount.updateUserProfile(givenName: 'Jane');
```

The access token must include the `read:me:profile` and/or `update:me:profile` scopes. On iOS and macOS this requires Swift Package Manager, and on the web auth0-spa-js v2.30.0+. See [Managing the user's profile](EXAMPLES.md#managing-the-users-profile-beta) for details.

##### DPoP

To secure My Account API requests with [DPoP](https://www.rfc-editor.org/rfc/rfc9449.html) (Demonstrating Proof-of-Possession) sender-constrained tokens, set `useDPoP` to `true` when creating the client. It defaults to `false`. The DPoP key pair is generated and stored securely on the device (Keychain on iOS, Keystore on Android).

```dart
final myAccount = auth0.myAccount(
  accessToken: credentials.accessToken,
  useDPoP: true,
);
```

Error handling:

```dart
try {
  await myAccount.getAuthenticationMethods();
} on MyAccountException catch (e) {
  print('${e.code}: ${e.message} (${e.statusCode})');
}
```

### 🌐 Web

- [loginWithRedirect](https://pub.dev/documentation/auth0_flutter/latest/auth0_flutter_web/Auth0Web/loginWithRedirect.html)
- [loginWithPopup](https://pub.dev/documentation/auth0_flutter/latest/auth0_flutter_web/Auth0Web/loginWithPopup.html)
- [onLoad](https://pub.dev/documentation/auth0_flutter/latest/auth0_flutter_web/Auth0Web/onLoad.html)
- [logout](https://pub.dev/documentation/auth0_flutter/latest/auth0_flutter_web/Auth0Web/logout.html)
- [credentials](https://pub.dev/documentation/auth0_flutter/latest/auth0_flutter_web/Auth0Web/credentials.html)
- [mfa](https://pub.dev/documentation/auth0_flutter/latest/auth0_flutter_web/Auth0Web/mfa.html) - drive a Multi-Factor Authentication flow with an `mfa_token`
- [hasValidCredentials](https://pub.dev/documentation/auth0_flutter/latest/auth0_flutter_web/Auth0Web/hasValidCredentials.html)
- [passkeySignupChallenge](https://pub.dev/documentation/auth0_flutter/latest/auth0_flutter_web/Auth0Web/passkeySignupChallenge.html) - request a WebAuthn registration challenge to sign up a new user with a passkey. Requires `auth0-spa-js` v2.24.0+.
- [passkeyLoginChallenge](https://pub.dev/documentation/auth0_flutter/latest/auth0_flutter_web/Auth0Web/passkeyLoginChallenge.html) - request a WebAuthn assertion challenge to log in an existing user with a passkey. Requires `auth0-spa-js` v2.24.0+.
- [getTokenByPasskey](https://pub.dev/documentation/auth0_flutter/latest/auth0_flutter_web/Auth0Web/getTokenByPasskey.html) - exchange a passkey credential from `navigator.credentials` for Auth0 tokens. Requires `auth0-spa-js` v2.24.0+.
- [myAccount](https://pub.dev/documentation/auth0_flutter/latest/auth0_flutter_web/Auth0Web/myAccount.html) - manage the signed-in user's authentication methods via the My Account API, with the same methods as mobile (including passkey enrollment). Requires `auth0-spa-js` v2.21.1+.

## Feedback

### Contributing

We appreciate feedback and contribution to this repo! Before you get started, please see the following:

- [Auth0's general contribution guidelines](https://github.com/auth0/open-source-template/blob/master/GENERAL-CONTRIBUTING.md)
- [Auth0's code of conduct guidelines](https://github.com/auth0/open-source-template/blob/master/CODE-OF-CONDUCT.md)

### Raise an issue

To provide feedback or report a bug, please [raise an issue on our issue tracker](https://github.com/auth0/auth0-flutter/issues).

### Vulnerability Reporting

Please do not report security vulnerabilities on the public GitHub issue tracker. The [Responsible Disclosure Program](https://auth0.com/responsible-disclosure-policy) details the procedure for disclosing security issues.

---

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: light)" srcset="https://cdn.auth0.com/website/sdks/logos/auth0_light_mode.png" width="150">
    <source media="(prefers-color-scheme: dark)" srcset="https://cdn.auth0.com/website/sdks/logos/auth0_dark_mode.png" width="150">
    <img alt="Auth0 Logo" src="https://cdn.auth0.com/website/sdks/logos/auth0_light_mode.png" width="150">
  </picture>
</p>

<p align="center">Auth0 is an easy-to-implement, adaptable authentication and authorization platform. To learn more check out <a href="https://auth0.com/why-auth0">Why Auth0?</a></p>

<p align="center">This project is licensed under the Apache 2.0 license. See the <a href="./LICENSE">LICENSE</a> file for more info.</p>
