# Install Vitals

This repository contains an Xcode project. A signed build is required to install it on a physical phone.

## Get the project

Download the [source ZIP](https://github.com/mkk1985/iphone-vitals/archive/refs/heads/main.zip) or clone it from Terminal on your Mac.

```bash
git clone https://github.com/mkk1985/iphone-vitals.git
cd iphone-vitals
open Vitals.xcodeproj
```

## Try the simulator

Choose the Vitals scheme and an iPhone simulator running iOS 17 or later, then press Command-R. If the battery value is unavailable, that is expected on a simulator. To see sample data, add `--vitals-preview` and `dashboard` as two separate launch arguments in Product → Scheme → Edit Scheme → Run → Arguments. Change the second argument to `guide` to open the information sheet. Remove both arguments to restore normal readings.

## Install on your own iPhone

Requires iOS 17 or later and a Mac with Xcode that supports the installed iOS version.

1. Download and unzip the entire repository and open Vitals.xcodeproj on your Mac.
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

## Troubleshooting

| Symptom | Check |
| --- | --- |
| No developer team | Add your Apple Account in Xcode, then choose your Personal Team or development team. |
| Bundle ID already in use | Change the target identifier to a unique value for your build. |
| iPhone unavailable | Unlock and trust the phone. Verify that Xcode supports its iOS version. |
| App stops opening after signing expires | Reconnect the phone and run it from Xcode again. |
| Simulator screenshots fail | Confirm an iPhone Pro Max simulator is installed and shut down before cloning it. |

## Reproduce the screenshots

From the repository root, use a simulator build. The script creates a temporary clone, runs the sample dashboard and guide, checks that each view appeared, then deletes the clone. It replaces the two PNGs in `docs/screenshots`, so save any local changes to them first.

```bash
xcodebuild -project Vitals.xcodeproj -target Vitals -configuration Debug \
  -sdk iphonesimulator CONFIGURATION_BUILD_DIR="$PWD/build/simulator" build
bash Scripts/screenshots.sh "$PWD/build/simulator/Vitals.app"
```

Check that the first screenshot shows **Sample readings** and the second shows **Readings**. The full-resolution originals are also available in the Actions artifact for 14 days after a successful capture.
