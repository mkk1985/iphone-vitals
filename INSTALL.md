Requires iOS 17 or later and a Mac with Xcode that supports the installed iOS version.

1. Unzip the entire folder and open Vitals.xcodeproj on your Mac.
2. In Xcode Settings → Accounts, sign in with your Apple Account. Select the blue Vitals project, then the Vitals target → Signing & Capabilities. Select your Team and keep automatic signing enabled. If the identifier is taken, replace it with a unique reverse-domain name.
3. Connect and unlock the iPhone, trust the Mac if prompted and choose your phone as the run destination. If prompted, enable Developer Mode under Settings → Privacy & Security and follow the restart instructions.
4. Press Command-R. Once installed, open Vitals from the Home Screen. Personal Team provisioning expires periodically. Run again from Xcode to renew.

## Device checks

- Compare charge with Control Centre. Connect a charger and tap Refresh. A full battery may show Fully charged. Toggle Low Power Mode and check the label.
- The storage bar shows used space. Used plus free should match total within rounding. These are volume values and can differ from the advertised capacity.
- Memory reports physical RAM and a changing allowance for this process. The simulator can report host values or unavailable battery data.
- Check heat levels with simulated thermal conditions in Xcode. Avoid deliberately heating the phone.
- Lock and unlock the phone. The timestamp should update on return. Test large text and VoiceOver. The info button explains each value.

No external dependencies, network requests, analytics or saved samples. Disk space is used for local display only. The app uses the default development icon.
