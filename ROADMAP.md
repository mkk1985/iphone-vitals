# Vitals roadmap

These are proposals, grouped by what can be validated together. None ships in the current app. The order reflects dependencies, without a release date commitment.

## 1 · Make changes visible

### Network connectivity monitoring
Use Network.framework to show the current path, interface and constrained or expensive flags while Vitals is open. A usable path does not guarantee that a particular website is reachable. Avoid active probes and collection of SSIDs or IP addresses.

**Acceptance check** — Switch from Wi-Fi to cellular, then enable Airplane Mode. Confirm the label changes, a stale connection is never shown as current and monitoring stops on backgrounding.

### Battery consumption history
Offer opt-in, local sampling during active sessions. Start with seven days of retention, a clear-history control and separate charging intervals. Mark sampling gaps and avoid estimating energy consumed by individual apps.

**Acceptance check** — Test discharge, charging, interrupted sessions and clock changes. Clearing history removes all stored samples. With recording off, no new samples are written.

## 2 · Bring selected readings outside the app

### Home Screen widgets
Offer small and medium WidgetKit layouts with a timestamp and a tap back to the dashboard. Share only approved, minimal data through an App Group. Keep storage and app memory readings inside Vitals.

**Acceptance check** — Verify placeholder, stale and refreshed states. When sharing is disabled, remove cached values and request a timeline reload.

### Dynamic Island
Prototype a time-limited, user-started charging session with ActivityKit where allowed and supported. Check Live Activity availability at runtime, respect disabled settings and show an in-app alternative. Validate whether updates are useful under background execution limits before shipping.

**Acceptance check** — Test compact, expanded and Lock Screen presentations, plus manual stop and expiration. Never imply continuous background monitoring.

### Apple Watch companion
Use WatchConnectivity for an explicitly enabled snapshot of iPhone battery status. Label the source as iPhone, show the sample time and make stale data obvious. Exclude disk space and personal health information.

**Acceptance check** — Test a disconnected watch, reconnection and disabling sharing. Confirm that turning sharing off clears the last synced view when connected.

## 3 · Explain observed patterns

### On-device AI usage insights
Depend on optional battery history. Start with a local statistical baseline for comparable unplugged sessions. Evaluate an on-device model only if it improves on that baseline. Show the time window and sample count for each finding. Offer a simple summary on unsupported devices.

**Acceptance check** — With incomplete history, say that there is insufficient data. Verify offline operation, reproducibility on synthetic histories and deletion of derived insights with the source samples. Avoid attributing drain to specific apps.

Every proposal requires a privacy review, tests for unsupported devices and an update to the installation and data handling guides before release.
