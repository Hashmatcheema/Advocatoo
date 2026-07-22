# Testing Advocato on iOS (Mac)

The repo already contains the `ios/` project with the required permission
strings in `ios/Runner/Info.plist` (camera, photo library, Face ID). The
`Podfile` and `Pods/` are generated on the Mac the first time you build —
that's normal, don't look for them in the repo.

## 1. One-time Mac setup

```bash
# Xcode from the App Store, then:
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
sudo xcodebuild -runFirstLaunch

# CocoaPods (dependency manager for the iOS side)
brew install cocoapods       # or: sudo gem install cocoapods

# Flutter (this project was built with Flutter 3.44 / Dart SDK ^3.11)
# https://docs.flutter.dev/get-started/install/macos
flutter doctor               # fix anything it flags for iOS
```

## 2. Get the code

```bash
git clone https://github.com/Hashmatcheema/Advocatoo.git
cd Advocatoo
git checkout feature/court-sync   # the branch with the UI/UX + fixes work
flutter pub get
```

## 3. Run on the iOS Simulator (no Apple account needed)

```bash
open -a Simulator            # boots the default simulator
flutter devices              # confirm the simulator is listed
flutter run                  # first run generates ios/Podfile + runs pod install
```

If CocoaPods complains about repo state: `cd ios && pod install --repo-update`.

Simulator caveats:
- Camera does not exist on the simulator — test document capture with
  "Gallery" (the simulator has sample photos), or on a real device.
- Local notifications fire on the simulator, but exact timing is more
  reliable on hardware.
- Court Sync makes real network calls to DSJ/LHC — works on the simulator.

## 4. Run on a physical iPhone (free Apple ID works)

1. `open ios/Runner.xcworkspace` (workspace, **not** the .xcodeproj).
2. Select the **Runner** target → *Signing & Capabilities* →
   check *Automatically manage signing* → pick your Personal Team.
3. If the bundle id collides, change it (e.g. `com.<yourname>.advocato`).
4. Plug in the iPhone, enable Developer Mode on it
   (Settings → Privacy & Security → Developer Mode), then:

```bash
flutter run --release        # release build = realistic performance
```

5. First launch on device: Settings → General → VPN & Device Management →
   trust your developer certificate.

Free-account limitation: the app signature expires after 7 days — just
`flutter run` again. A paid developer account ($99/yr) is only needed for
TestFlight/App Store.

## 5. What to test on iOS specifically

- [ ] Splash → Home, all four tabs, frosted nav bar blur (blur is cheap on iOS)
- [ ] Add case → attach a document photo (camera + gallery permission prompts
      should show the texts from Info.plist)
- [ ] Court Sync: DSJ fetch + LHC search over Wi-Fi and cellular
- [ ] Hearing reminders: enable in Settings, check the notification permission
      prompt, and that a scheduled reminder actually fires
- [ ] App Lock with Face ID (the NSFaceIDUsageDescription prompt)
- [ ] "Call client" (tel:) and WhatsApp/share flows
- [ ] Dark mode + Large Text (iOS renders Inter via google_fonts — first run
      downloads the font, so run once with network before offline testing)
- [ ] Backup export/share (share sheet is iOS-native)

## 6. Known iOS gaps (not blockers for testing)

- `SCHEDULE_EXACT_ALARM` is an Android concept; iOS notification scheduling
  is best-effort by design.
- Dynamic color ("Use system colors" in Settings) is Android-only
  (Material You); on iOS the toggle simply keeps the brand theme.
- No app icon set yet (default Flutter icon) — see
  `docs/PRODUCTION_READINESS.md`.
