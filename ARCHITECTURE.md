# Architecture

Vitals is a single iOS target. The Xcode target compiles the same [Metrics.swift](Core/Sources/VitalsCore/Metrics.swift) file that Swift Package Manager tests on Linux. There is no backend, database or third-party runtime dependency.

```mermaid
flowchart TD
    Start[Active scene or manual refresh] --> Capture[Reading.capture]
    Capture --> Battery[UIDevice]
    Capture --> System[ProcessInfo]
    Capture --> Volume[URL resource values]
    Capture --> Memory[Memory.h]
    Battery --> Snapshot[Validated reading]
    System --> Snapshot
    Volume --> Snapshot
    Memory --> Snapshot
    Metrics[Metrics.swift] --> Snapshot
    Snapshot --> Screen[SwiftUI Dashboard]
    Screen --> Guide[Information sheet]
    Stop[Inactive scene] --> Cancel[Cancel timer and battery monitoring]
```

## Reading lifecycle

1. SwiftUI starts a task keyed to the scene phase. The active scene enables battery monitoring before sampling.
2. The main actor gathers a snapshot. Missing readings remain optional so an unknown battery cannot be mistaken for an empty battery. The storage validator rejects impossible capacity pairs before the view calculates usage.
3. Dashboard state replaces the previous reading. The timer sleeps for ten seconds between samples. Manual refresh requests a new reading immediately.
4. A scene change cancels the task. Returning to the foreground starts a fresh sample. There is no background service.

## Boundaries

- The [SwiftUI target](Vitals.swift) owns presentation and Apple framework calls. The four thermal levels map to Normal, Warm, Serious and Critical.
- The [C bridge](Memory.h) exposes the process memory allowance. It is an estimate that can change at any time.
- The [core tests](Core/Tests/VitalsCoreTests/MetricsTests.swift) exercise pure numeric logic without importing UIKit.
- Simulator launch arguments can select a fixed sample snapshot for [screen capture](Scripts/screenshots.sh). That branch is compiled out on physical devices.
- The [workflow](.github/workflows/ios.yml) starts Linux and macOS independently. Linux tests cannot certify that SwiftUI compiles. A successful simulator build cannot verify physical sensor readings.
