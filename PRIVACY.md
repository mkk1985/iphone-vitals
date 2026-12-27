# Privacy in Vitals

The iPhone app works offline. It has no account system, advertising, tracking, analytics SDK or network client. It does not request HealthKit access.

| Input | Purpose | Lifetime |
| --- | --- | --- |
| Battery level, charging state and Low Power Mode | Draw the charge ring and status labels | Current in-memory snapshot |
| Volume capacity and available bytes | Display used and free space on this device | Current in-memory snapshot |
| Thermal state | Show the system’s heat category | Current in-memory snapshot |
| Physical RAM and process memory allowance | Explain device memory and current app headroom | Current in-memory snapshot |
| iOS version and local time | Identify the system version and last refresh | Current in-memory snapshot |

The dashboard refreshes while active. When the scene becomes inactive, polling stops and battery monitoring is disabled. The last snapshot can remain in memory until replaced or the process exits. Vitals writes no reading history, sends no telemetry and syncs nothing to a server or a watch.

The [Apple privacy manifest](PrivacyInfo.xcprivacy) declares disk-space access under reason 85F4.1 for local display. The app does not send volume values or derived storage figures off the device.

## Screenshots and reports

The simulator capture mode uses fixed sample metrics. It writes temporary screen names to the simulator’s app container to confirm that each view opened. It is excluded from physical iPhone builds. The public CI workflow uploads simulator images as build artifacts. This is separate from the installed app. A screenshot you take on your own phone can contain real device readings. Review it before sharing, especially in public GitHub issues.

The [roadmap](ROADMAP.md) describes potential changes to storage and sharing. Those features are currently inactive. Report privacy concerns through the repository without including identifiers or real readings.
