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

---

# Practice 13 — Architecture & Testing Notes

## Level 2: Why a model must not construct its own repository
If `UsersModel` constructs `HttpUserRepository` directly inside its constructor, a unit test cannot pass `FakeUserRepository(fail: true)` — the very first `arrange` line cannot be written without hitting the real network or disk.

## Level 4: Extracted `StatelessWidget` vs `_build...()` helper methods
An extracted `StatelessWidget` can be `const`, gets its own `BuildContext` and rebuild scope, and appears by name in Flutter DevTools, whereas a `_build...()` method runs inside the parent's `build()` and forces the whole parent widget to rebuild.

## Level 5: Annotated Stack Trace (`"lat": -37.3159` as `double` instead of `String`)

```text
type 'double' is not a subtype of type 'String' in type cast
#0      new Geo.fromJson (package:users_api/features/users/user.dart:8:35)
#1      new Address.fromJson (package:users_api/features/users/user.dart:38:14)
#2      new User.fromJson (package:users_api/features/users/user.dart:103:24)
#3      HttpUserRepository.getAll.<anonymous closure> (package:users_api/features/users/user_repository.dart:...)
#4      HttpUserRepository._parse (package:users_api/features/users/user_repository.dart:...)
<asynchronous suspension>
#5      UsersModel.load (package:users_api/features/users/users_model.dart:21:22)
<asynchronous suspension>
```

1. **Message:** `type 'double' is not a subtype of type 'String' in type cast` — Dart expected a `String` for `json['lat'] as String` (user 1, field `address.geo.lat`), but received `-37.3159` (`double`).
2. **Your first frame:** `#0 new Geo.fromJson (package:users_api/features/users/user.dart:8:35)` — line 8, column 35 is the exact `as String` cast.
3. **Path & `<asynchronous suspension>`:** `Geo.fromJson` → `Address.fromJson` → `User.fromJson` → `HttpUserRepository._parse` → `<asynchronous suspension>` → `UsersModel.load`.

`#0` (`Geo.fromJson`) is the right place to throw because the JSON contract was violated (`lat` must be a string), and the wrong place to fix because `fromJson` should fail loudly while `HttpUserRepository._parse` translates `TypeError` into `BadResponseException` so the screen shows `GenericError` instead of crashing.

---

# Practice 14 — Ship It Notes

## Level 1: Version (`1.0.1+2`)
- **`1.0.1` (`versionName`):** human-readable semantic version (`MAJOR.MINOR.PATCH`) shown to users in the store and on the About screen.
- **`+2` (`versionCode`):** strictly increasing integer read by Google Play / App Store. **This half (`versionCode`) must increase on every single upload**, or the store rejects the build even if `versionName` changed.

## Level 2: Signing Key Security
- **Backup location:** `C:\Users\toleg\upload-keystore.jks` (outside the git repo) — backed up separately off the laptop (cloud drive / external storage; password stored only in a password manager, never in git).
- **Release APK certificate (`apksigner verify --print-certs releases/1.0.1+2/app-arm64-v8a-release.apk`):**
  ```text
  Signer #1 certificate DN: CN=Alibi, OU=MobileDev, O=Thenbhd, L=Almaty, ST=Almaty, C=KZ
  Signer #1 certificate SHA-256 digest: 63b009a29bdd16a4e427bc6d134e7991363b8a983629cfff13bac9e9f930bb07
  Signer #1 certificate SHA-1 digest: 577429114ffeb92aa36ab8540edd770252d17d19
  ```
  *(Note: AGP 8+ signs with APK Signature Scheme v2/v3 by default, so `apksigner verify --print-certs` verifies it; `keytool -printcert -jarfile` only reads v1 JAR signatures.)*
- **If a classmate got your `.jks` + `applicationId`:** they could sign a malicious APK with `kz.thenbhd.users`, and Android would accept it as a valid update over your users' installed app (inheriting all local data, preferences, and secure storage).
- **What Play App Signing changes:** Google holds the actual app signing key; your local `.jks` is only an *upload key*. If it is lost or leaked, you can ask Google Play Support to reset the upload key without losing the ability to update the app.
- **Two commands to scrub a committed secret from git history:**
  1. `git filter-repo --invert-paths --path android/key.properties` (or `bfg --delete-files key.properties`)
  2. `git push --force --all` (and rotate/revoke the leaked key immediately, because git history once pushed must be treated as compromised).

## Level 3: Runtime Developer Host Switch
- **Why it cannot use `fromEnvironment`:** `String.fromEnvironment` is evaluated at **compile time** (`const`) and baked into the binary; it cannot be changed by a user or QA tester while the app is running.
- **Why it must be behind `kDebugMode`:** in a release build, letting anyone redirect `API_HOST` to an arbitrary server would expose the `Authorization: Bearer` token to an attacker's host (and let users break the app).

## Level 5: Release APK Size & Obfuscation Symbols
- **APK sizes:**
  - `app-debug.apk`: **93.7 MB** (`98,235,043` bytes)
  - `app-arm64-v8a-release.apk` (`--split-per-abi --obfuscate`, R8 minification): **17.3 MB** (~81% smaller)
  - `app-armeabi-v7a-release.apk`: **14.6 MB**, `app-x86_64-release.apk`: **18.7 MB**
- **Without `build/symbols`:** a crash stack trace from an obfuscated release build contains only memory addresses and scrambled identifiers (e.g. `virt 00000000001a2b3c`), not Dart file names or line numbers.
- **Command to turn it back into readable file names and line numbers:**
  ```bash
  flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/app.android-arm64.symbols
  ```

---

# Practice 15 — Interview Day Notes

## Level 1: Ninety Seconds on GitHub
- **Contribution graph observation:** If a repository's last two months show only one giant green square (a single final push), a reviewer concludes the work was dumped at the deadline (or copied) rather than built iteratively with working commits. Spreading commits per feature/level makes `git log --oneline` readable like a development plan.
- **My 90-second self-review (incognito):**
  - *Visible immediately:* repo tree (`lib/core`, `lib/features`, `test/`), README run commands including `USE_FAKES=true`, architecture summary, test count (14+ tests), and signed `v1.0.1` APK release.
  - *Still to polish on GitHub UI:* ensure profile bio (`Flutter developer · KBTU · 2026`), photo, 2 pinned repos, and 3 repo topics (`flutter`, `dart`, `provider`) are set.
- **Classmate 90-second review (3 sentences):** *(fill after reviewing a classmate's profile in class)*

## Level 2: CV Feedback (`docs/cv.pdf`)
- **Reviewer 1 (developer) — "What would you ask me first?":** *(fill after sharing `docs/cv.pdf`)*
- **Reviewer 2 (non-developer) — "What would you ask me first?":** *(fill after sharing `docs/cv.pdf`)*

## Level 3: Voice Recording Notes (5 Questions)
- Two things to improve after listening to the recording: *(e.g. cut filler words, keep every answer strictly to 3 sentences under 40 seconds)*

## Level 4: Three Live-Coding Warm-Ups (`warmups/`)
- **Warm-up 1 (`warmups/warmup1_counter/main.dart`):** Two-screen counter with `CounterModel extends ChangeNotifier`, `ChangeNotifierProvider` above `MaterialApp`, `watch` in `build`, `read` in `onPressed`.
- **Warm-up 2 (`warmups/warmup2_states/main.dart`):** `ItemsRepository` interface + `FakeItemsRepository`, `sealed class ItemsState` with 4 branches (`loading`, `error + Retry`, `empty`, `data`), constructor-injected `ItemsModel` with no `mounted`.
  - *Attempt 1 time:* ___ min · *Attempt 2 time (2 days later):* ___ min · *Difference:* ___ min.
- **Warm-up 3 (`warmups/warmup3_form/main.dart` + `test/warmups/warmup3_validators_test.dart`):** Two-field `Form` + `GlobalKey<FormState>`, disposed `TextEditingController`s, and pure validator functions covered by unit tests.
- **Minute-18 wrap-up line for an interviewer:** *"The core flow is running and tested; next I would extract the form submission into a `ChangeNotifier` and add a widget test for the error banner — would you like me to start?"*



