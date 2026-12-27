# Vitals for iPhone

[![iOS build and tests](https://github.com/mkk1985/iphone-vitals/actions/workflows/ios.yml/badge.svg)](https://github.com/mkk1985/iphone-vitals/actions/workflows/ios.yml)

A SwiftUI dashboard for four questions you can answer at a glance on iOS 17 and later.

| Question | What Vitals displays |
| --- | --- |
| Is my phone charging? | Charge percentage, power source or charging status, and Low Power Mode |
| How much space is left? | Free space in GB and a bar showing used storage on the data volume |
| Is the phone getting hot? | Normal, Warm, Serious or Critical, based on iOS thermal pressure |
| How much memory is available? | Physical RAM in GiB and an estimate of the extra memory this app can allocate |

Open Vitals for a fresh snapshot. Tap **Refresh** for another reading or leave the dashboard open for automatic updates every 10 seconds. Tap the information icon for explanations.

**[Install on your iPhone](INSTALL.md)** · [Privacy](PRIVACY.md) · [MIT license](LICENSE)

## How it works

```mermaid
flowchart TD
    A[App becomes active] --> B[Capture snapshot]
    T[Refresh button or timer] --> B
    B --> C[UIDevice battery readings]
    B --> D[ProcessInfo and app memory]
    B --> E[Data volume capacity]
    C --> F[Validate and format readings]
    D --> F
    E --> F
    F --> G[SwiftUI dashboard]
    H[App becomes inactive] --> I[Stop polling]
```

The charge ring measures current charge. Battery health is available separately in Settings. iOS supplies thermal categories rather than a temperature in degrees. The app's memory allowance can change independently of physical RAM. Unavailable readings appear as a dash or an explicit message.

## Development

Open the Xcode project on a Mac. The app and Swift package share the same [metric calculations](Core/Sources/VitalsCore/Metrics.swift). Run `swift test --package-path Core` to check battery bounds, storage validation and binary memory units. The [workflow](.github/workflows/ios.yml) also checks the privacy manifest and builds an unsigned simulator app. See [device checks](INSTALL.md#device-checks) for sensor verification.

## Roadmap

- Capture dashboard screenshots on a physical iPhone with sample readings.
- Explore a Home Screen widget and document its refresh limits.
- Evaluate opt-in, on-device battery trends with a clear history control.
