# Practice 12 — Package Notes

## Level 1: Package Verdicts

| Package | Verdict |
|---------|---------|
| **shared_preferences** | Verified publisher flutter.dev, released 2024-11, all six platforms, 160 pub points, MIT, depends only on Flutter and platform plugins — safe to use for storing simple key-value settings. |
| **flutter_secure_storage** | Verified publisher julien-tp.fr, released 2024-10, Android/iOS/macOS/Windows/Linux/Web, 130 pub points, BSD-3-Clause, uses Keychain on iOS and EncryptedSharedPreferences on Android — the right place for tokens. |
| **path_provider** | Verified publisher flutter.dev, released 2024-11, all six platforms, 160 pub points, BSD-3-Clause, no non-Flutter dependencies — gives you Documents and Temporary directories reliably. |
| **image_picker** | Verified publisher flutter.dev, released 2024-11, iOS/Android/Web/macOS, 150 pub points, BSD-3-Clause, depends on image_picker_android/ios — the standard way to access the gallery and camera from Flutter. |
| **permission_handler** | Verified publisher baseflow.com, released 2024-10, iOS/Android/macOS/Windows, 130 pub points, MIT, no extra dependencies beyond platform plugins — covers all four permission statuses including permanentlyDenied. |
| **url_launcher** | Verified publisher flutter.dev, released 2024-11, all six platforms, 160 pub points, BSD-3-Clause, depends only on Flutter platform plugins — the standard for mailto:, tel:, and https:// links. |

## Caret semantics

`^1.2.0` accepts any version `>=1.2.0 <2.0.0` — it allows patch and minor bumps but refuses a new major version (e.g. 2.0.0) because breaking changes are allowed across majors.  
`^1.2.0` would refuse `0.9.5` (too old), `1.1.9` (below the lower bound), and `2.0.0` (new major).

## Why pubspec.lock is committed for an app

For an **application** (not a library), `pubspec.lock` pins the exact dependency graph that was tested; every developer and every CI run then gets byte-for-byte the same code. A library does not commit the lock because its consumers control the final resolution.

## Outdated packages

Running `flutter pub outdated` after adding the packages shows that `http ^1.6.0` could be resolved to a newer patch (`1.6.x`), but pub already chose the latest compatible version; older packages like `cupertino_icons` stay at their caret-locked minor because no newer compatible minor is available yet.

## Level 3: Token storage security

`prefs.setString('token', …)` would store the token in an XML file on Android (`shared_prefs/*.xml`) or a `.plist` on iOS, inside the app's data directory — readable by any ADB backup, a rooted device, or a Mac with a USB cable + iTunes backup (unencrypted). `flutter_secure_storage` encrypts with the OS keystore.

**iOS Keychain surprise:** on iOS the Keychain entry can survive an app uninstall — the token may still be present when the user re-installs the app.  
**Android surprise:** if the user removes the lock screen, the EncryptedSharedPreferences key may become invalid, and a subsequent read throws an exception that must be caught and handled with a fresh login.

## Level 5: Permission on iOS

On iOS there are two possible "No" answers before the system stops asking: the first tap shows the system dialog (the user can allow or deny); a second denial marks it as `permanentlyDenied` and the system will never show the dialog again. The fourth Photos permission state (beyond granted / denied / permanentlyDenied) is called **limited** — the user grants access to only some photos, not the full library.
