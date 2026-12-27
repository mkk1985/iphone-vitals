# Vitals for iPhone

[![iOS build and Swift tests](https://github.com/mkk1985/iphone-vitals/actions/workflows/ios.yml/badge.svg)](https://github.com/mkk1985/iphone-vitals/actions/workflows/ios.yml)
![iOS 17 or later](https://img.shields.io/badge/iOS-17%2B-75394E)
[![MIT License](https://img.shields.io/badge/license-MIT-2B2333)](LICENSE)

Check your iPhone’s charge, storage, thermal state and memory on a single screen. Vitals refreshes every ten seconds while active. Tap **Refresh** for an immediate reading or **ⓘ** to learn what each value means.

[Install on iPhone](INSTALL.md) · [Architecture](ARCHITECTURE.md) · [Privacy](PRIVACY.md) · [Roadmap](ROADMAP.md)

## Screenshots

| Dashboard | Reading guide |
| :---: | :---: |
| <img src="docs/screenshots/dashboard.png" width="315" alt="Vitals dashboard with sample charge, available storage, thermal state and memory"> | <img src="docs/screenshots/guide.png" width="315" alt="Reading guide explaining the battery, storage, heat and memory labels"> |

Coromandel Ink in dark mode, captured in iOS Simulator with sample metrics. Vitals follows your iPhone’s light or dark appearance. On a physical phone, the dashboard reads the device directly.

## Reading the dashboard

| Card | What to look for |
| --- | --- |
| Battery | The ring shows current charge. Check the adjacent labels for charging status and Low Power Mode. For long-term capacity, use Battery Health in Settings. |
| Storage | The headline shows free GB. The bar fills with used space on the data volume. Settings may account for reclaimable space differently. |
| Heat | iOS reports four levels of thermal pressure. Vitals labels them Normal, Warm, Serious and Critical. No temperature in degrees is inferred. |
| Memory | Physical RAM uses binary GiB. The smaller figure estimates the additional memory available to Vitals in decimal GB. It cannot tell you how much RAM other apps are using. |

Missing readings appear as a dash or an unavailable message. Vitals works offline and keeps no measurement history.

## Run locally

Use a Mac with Xcode and an iOS 17 or newer destination.

```bash
git clone https://github.com/mkk1985/iphone-vitals.git
cd iphone-vitals
open Vitals.xcodeproj
```

Select the Vitals scheme and an iPhone simulator, then press **Command-R**. To install on your own iPhone, [configure signing and select the connected device](INSTALL.md#install-on-your-own-iphone).

## Architecture

```mermaid
flowchart LR
    A[iOS device APIs] --> B[Reading snapshot]
    C[Shared Swift metrics] --> B
    B --> D[SwiftUI dashboard]
    D --> E[Reading guide]
```

The [architecture guide](ARCHITECTURE.md) covers the refresh lifecycle, native memory bridge and test boundaries.

## Tests and automation

Run `swift test --package-path Core` from the repository root with Swift 5.9 or newer. The tests cover charge boundaries, unknown readings, storage validation and binary memory conversion.

The [workflow](.github/workflows/ios.yml) starts two independent jobs for code pushes, pull requests with code changes and manual runs. Changes limited to Markdown or the screenshot folder skip both jobs.

- **Linux** runs the Swift package tests without waiting for a Mac.
- **macOS** validates the privacy manifest, builds the simulator app, launches it twice and uploads the two screenshots in the `iphone-screenshots` artifact.

For reproducible captures, use the [capture script](Scripts/screenshots.sh) with a simulator build and an installed, shut-down iPhone Pro Max simulator. Check real sensor readings separately using the [device checklist](INSTALL.md#device-checks).

## Planned enhancements

The [roadmap](ROADMAP.md) covers network connectivity, optional battery history, Home Screen widgets, Dynamic Island support, an Apple Watch companion and on-device AI insights. Each proposal includes a way to test it before release.

## License

[MIT](LICENSE) · Kalyan Maruvada
