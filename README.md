# MYB Keyboard

MYB stands for **Mind Your Business**. This native iPhone keyboard shuffles character positions at the start of each visible keyboard session, on demand, and on a configurable timer. It uses SwiftUI for the host app and UIKit for the keyboard extension. All processing happens on the iPhone using Apple frameworks.

## Using the keyboard

- Tap **123** for digits and symbols, then **ABC** to return to letters. Shift applies to the next letter. Functional keys stay in the same positions across shuffles and pages.
- Tap the shuffle icon to rearrange the current page. Use the top row to choose **Off**, **5s**, **10s**, **15s**, **30s**, or **60s** for automatic shuffles. The default is **10s**. The selection stays in memory for the lifetime of the keyboard controller.
- The timer runs while the keyboard is visible. If a shuffle becomes due while any touch is active, it waits until the final touch has ended and its input has been handled. Multiple pending shuffles are applied together.
- Use the globe to switch keyboards. On devices where iOS provides its own switch key, MYB leaves that slot empty.

## Build and test on a Mac

Use **Xcode 16 or newer** with a supported iOS SDK. The minimum deployment target is **iOS 16**.

1. Open `MYBKeyboard.xcodeproj` and select the shared **MYB Keyboard** scheme.
2. Select an installed iPhone simulator. Choose **Product → Build** (⌘B) to build the host and its embedded extension.
3. Choose **Product → Test** (⌘U) to run the XCTest suite. The tests use the host app to load the test bundle and compile the same core sources used by the keyboard extension. Timer tests use a controlled clock.

To run from Terminal, first list available destinations and then substitute an installed simulator's UUID.

```sh
xcodebuild -project MYBKeyboard.xcodeproj -scheme 'MYB Keyboard' -showdestinations
xcodebuild -project MYBKeyboard.xcodeproj -scheme 'MYB Keyboard' \
  -destination 'platform=iOS Simulator,id=SIMULATOR_UUID' CODE_SIGNING_ALLOWED=NO test
```

## Sign and install on a physical iPhone

1. In Xcode, add your Apple Account in **Xcode → Settings → Accounts**.
2. In the project editor, open **Signing & Capabilities** for both **MYB Keyboard** and **MYBKeyboardExtension**. Enable **Automatically manage signing** and select the same development team for both targets.
3. Set a host bundle identifier unique to your team, such as `com.yourname.mybkeyboard`. Set the extension identifier to the host ID with `.keyboard` appended, such as `com.yourname.mybkeyboard.keyboard`.
4. Connect and unlock your iPhone, accept the trust prompt if shown, and select the iPhone as the run destination for **MYB Keyboard**. If Xcode asks you to register the device, use its **Register** button.
5. If prompted, enable **Settings → Privacy & Security → Developer Mode** on the iPhone, restart it, and confirm Developer Mode after unlocking. Run the app from Xcode (⌘R). The app and its embedded keyboard extension install together. [Apple device setup](https://developer.apple.com/documentation/xcode/running-your-app-on-simulated-or-physical-devices) · [Apple Developer Mode instructions](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device)
6. On the iPhone, open **Settings → General → Keyboard → Keyboards → Add New Keyboard**. Select **MYB Keyboard**. Full Access is unnecessary. [Apple keyboard settings instructions](https://support.apple.com/guide/iphone/add-or-change-keyboards-iph73b71eb/ios)
7. Open **MYB Keyboard** and tap the text area under **Try the keyboard**. Touch and hold the globe or keyboard switch key and select **MYB Keyboard**.

### Device checks

1. Type letters, uppercase letters, digits, punctuation, and spaces. Verify Delete removes the previous character and Return inserts a newline in the test area.
2. Turn automatic rotation **Off**. Confirm that the labels stay in place until you tap Shuffle. Tap Shuffle and verify the character keys move while the controls stay fixed.
3. Select **5s**. Press and hold a character key longer than five seconds. Verify the layout stays fixed and that releasing over the key inserts the original label before the deferred shuffle. Repeat with two fingers and release them separately, then test cancelling a press by dragging outside its key.
4. Dismiss and reopen the keyboard. Verify it starts a new shuffle. Try the globe, portrait and landscape, light and dark appearances, and VoiceOver on the controls.
5. Try a secure field and, if available, an app that blocks custom keyboards. Verify iOS supplies an eligible keyboard in those contexts.

## Privacy and threat model

The keyboard sets `RequestsOpenAccess = false` and uses no App Group. It sends characters, Delete, and Return to the receiving app through `UITextDocumentProxy`. It reads no surrounding text, uses no clipboard, and keeps no keystroke history, stored layouts, analytics, telemetry, tracking, or network connections. The host app holds its test text in memory and clears it when the app moves to the background. [Apple keyboard sandbox documentation](https://developer.apple.com/documentation/uikit/configuring-open-access-for-a-custom-keyboard)

MYB addresses an external observer who sees finger movements or touch coordinates and assumes a known keyboard layout. A fresh, system-random permutation on each shuffle disrupts fixed coordinate-to-character mappings. Shuffling alone offers no guarantee of confidentiality. An observer who can read the on-screen labels can map touches back to characters. Timing and language patterns remain potential signals, and fixed rotation intervals are predictable. The receiving app can still access any text entered into it. [Apple Swift system RNG documentation](https://developer.apple.com/documentation/swift/systemrandomnumbergenerator)

iOS can substitute the system keyboard in secure fields and other restricted contexts, including certain phone-pad fields. Apps can reject third-party keyboards entirely. The MVP supports English letters and common symbols, with no predictive text or autocorrection. [Apple custom keyboard restrictions](https://developer.apple.com/library/archive/documentation/General/Conceptual/ExtensibilityPG/CustomKeyboard.html)

## Project structure

| Path | Contents |
| --- | --- |
| `MYBKeyboard.xcodeproj` | Host, embedded keyboard extension, unit test target, and shared scheme |
| `HostApp/` | SwiftUI onboarding, privacy information, and an in-memory test area |
| `KeyboardExtension/` | UIKit keys, input controller, session and touch handling, layout and rotation engines |
| `Tests/` | XCTest coverage for layouts, configuration, timer lifecycle, rotation deferral, and input consistency |
