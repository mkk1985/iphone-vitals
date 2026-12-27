import SwiftUI
import UIKit

// Coromandel Ink, shared with the enterprise portfolio.
private enum Ink {
    private static func pair(_ light: Int, _ dark: Int) -> Color {
        Color(uiColor: UIColor { traits in
            let value = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((value >> 16) & 255) / 255,
                           green: CGFloat((value >> 8) & 255) / 255,
                           blue: CGFloat(value & 255) / 255, alpha: 1)
        })
    }
    static let canvas = pair(0xF7F2EB, 0x1C1723)
    static let surface = pair(0xFFFDF9, 0x2B2333)
    static let text = pair(0x261D2D, 0xF7F2EB)
    static let muted = pair(0x695C65, 0xC9BBC6)
    static let accent = pair(0x75394E, 0xE9B78E)
    static let detail = pair(0x99603A, 0xD69279)
    static let warning = pair(0x913B1B, 0xFFBA80)
    static let critical = pair(0xA21F30, 0xFF949A)
}

@main
struct VitalsApp: App {
    var body: some Scene {
        WindowGroup { Dashboard() }
    }
}

struct Reading {
    var time = Date()
    var charge: Double?
    var power = "Unavailable"
    var saving = false
    var disk: (free: Int, total: Int)?
    var heat: ProcessInfo.ThermalState?
    var ram: UInt64 = 0
    var available: Int = 0
    var version = ""

    #if targetEnvironment(simulator)
    static var preview: String? {
        let args = ProcessInfo.processInfo.arguments
        guard let index = args.firstIndex(of: "--vitals-preview"),
              args.indices.contains(index + 1) else { return nil }
        return args[index + 1]
    }
    static func markVisible(_ screen: String) {
        guard preview == screen else { return }
        let marker = URL(fileURLWithPath: NSHomeDirectory())
            .appendingPathComponent("tmp/vitals-\(screen).ready")
        try? Data(screen.utf8).write(to: marker, options: .atomic)
    }
    #endif

    @MainActor static func capture() -> Reading {
        #if targetEnvironment(simulator)
        if preview != nil {
            return Reading(charge: 0.82, power: "On battery", saving: false,
                           disk: (96_400_000_000, 256_000_000_000), heat: .nominal,
                           ram: 8_589_934_592, available: 2_400_000_000, version: UIDevice.current.systemVersion)
        }
        #endif
        let phone = UIDevice.current
        let system = ProcessInfo.processInfo
        var result = Reading()
        result.version = phone.systemVersion
        let level = Double(phone.batteryLevel)
        result.charge = Metrics.charge(level)
        switch phone.batteryState {
        case .charging: result.power = "Charging"
        case .unplugged: result.power = "On battery"
        case .full: result.power = "Fully charged"
        default: break
        }
        result.saving = system.isLowPowerModeEnabled
        result.heat = system.thermalState
        result.ram = system.physicalMemory
        result.available = Int(VitalsAvailableMemory())
        if let values = try? URL(fileURLWithPath: NSHomeDirectory()).resourceValues(forKeys: [
            .volumeTotalCapacityKey, .volumeAvailableCapacityKey
        ]) {
            result.disk = Metrics.storage(free: values.volumeAvailableCapacity,
                                          total: values.volumeTotalCapacity)
        }
        return result
    }

    var thermal: (title: String, detail: String, rank: Int, color: Color) {
        switch heat {
        case .some(.nominal): return ("Normal", "No thermal pressure", 1, Ink.accent)
        case .some(.fair): return ("Warm", "Slightly elevated", 2, Ink.detail)
        case .some(.serious): return ("Serious", "Performance may drop", 3, Ink.warning)
        case .some(.critical): return ("Critical", "Let iPhone cool down", 4, Ink.critical)
        default: return ("Unavailable", "No reading", 0, Ink.muted)
        }
    }
}

struct Dashboard: View {
    @Environment(\.scenePhase) private var phase
    @Environment(\.dynamicTypeSize) private var size
    @State private var data = Reading()
    @State private var details = false

    private func gb(_ bytes: Int) -> String {
        (Double(bytes) / 1e9).formatted(.number.precision(.fractionLength(1))) + " GB"
    }

    var body: some View {
        #if targetEnvironment(simulator)
        if Reading.preview == "guide" {
            guide
                .preferredColorScheme(.dark)
                .onAppear { Reading.markVisible("guide") }
        } else {
            dashboard
        }
        #else
        dashboard
        #endif
    }

    private var dashboard: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Vitals").font(.system(.largeTitle, design: .serif, weight: .bold))
                        Text("iPhone  ·  iOS " + data.version).foregroundStyle(Ink.muted)
                    }
                    Spacer()
                    Button { details = true } label: {
                        Image(systemName: "info.circle").foregroundStyle(Ink.accent).font(.title2).frame(width: 44, height: 44)
                    }.accessibilityLabel("About these readings")
                }
                #if targetEnvironment(simulator)
                if Reading.preview != nil {
                    Label("Sample readings", systemImage: "photo").font(.caption).foregroundStyle(Ink.accent)
                        .onAppear { Reading.markVisible("dashboard") }
                }
                #endif
                battery
                storage
                let layout = size.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 12)) :
                    AnyLayout(HStackLayout(alignment: .top, spacing: 12))
                layout {
                    heat
                    memory
                }
                HStack {
                    Text("Updated " + data.time.formatted(date: .omitted, time: .standard))
                        .foregroundStyle(Ink.muted).monospacedDigit()
                    Spacer()
                    Button { data = .capture() } label: {
                        Label("Refresh", systemImage: "arrow.clockwise").foregroundStyle(Ink.accent).frame(minHeight: 44)
                    }
                }.font(.footnote)
            }.padding(18).frame(maxWidth: 650)
        }
        .frame(maxWidth: .infinity)
        .background(Ink.canvas.ignoresSafeArea())
        .foregroundStyle(Ink.text)
        .tint(Ink.accent)
        #if targetEnvironment(simulator)
        .preferredColorScheme(Reading.preview == nil ? nil : .dark)
        #endif
        .sheet(isPresented: $details) { guide }
        .task(id: phase) { @MainActor in
            guard phase == .active else { return }
            #if targetEnvironment(simulator)
            if Reading.preview != nil {
                data = .capture()
                return
            }
            #endif
            UIDevice.current.isBatteryMonitoringEnabled = true
            while !Task.isCancelled {
                data = .capture()
                do { try await Task.sleep(for: .seconds(10)) } catch { return }
            }
        }
        .onChange(of: phase) { _, state in
            if state != .active { UIDevice.current.isBatteryMonitoringEnabled = false }
        }
    }

    private var battery: some View {
        let color = (data.charge ?? 1) <= 0.2 ? Ink.warning : Ink.accent
        let layout = size.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 18)) :
            AnyLayout(HStackLayout(spacing: 18))
        return layout {
            ZStack {
                Circle().stroke(Ink.muted.opacity(0.2), lineWidth: 10)
                Circle().trim(from: 0, to: CGFloat(data.charge ?? 0))
                    .stroke(color, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text(data.charge.map { $0.formatted(.percent.precision(.fractionLength(0))) } ?? "—")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .minimumScaleFactor(0.6).lineLimit(1).padding(9)
            }.frame(width: 114, height: 114).padding(5)
            VStack(alignment: .leading, spacing: 8) {
                Label("Battery", systemImage: "bolt.fill").foregroundStyle(color).font(.subheadline.bold())
                Text(data.power).font(.title3.bold())
                Text(data.saving ? "Low Power Mode on" : "Low Power Mode off").font(.footnote).foregroundStyle(Ink.muted)
            }
        }.panel()
    }

    private var storage: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Storage", systemImage: "internaldrive").foregroundStyle(Ink.accent).font(.subheadline.bold())
            if let disk = data.disk {
                let used = disk.total - disk.free
                Text(gb(disk.free) + " free").font(.title2.bold())
                ProgressView(value: Double(used) / Double(disk.total)).tint(Ink.detail)
                    .accessibilityLabel("Storage used")
                Text(gb(used) + " used of " + gb(disk.total)).font(.footnote).foregroundStyle(Ink.muted)
            } else { Text("Unavailable") }
        }.panel()
    }

    private var heat: some View {
        let state = data.thermal
        return VStack(alignment: .leading, spacing: 10) {
            Label("Heat", systemImage: "thermometer.medium").foregroundStyle(state.color).font(.subheadline.bold())
            Text(state.title).font(.title3.bold())
            HStack(spacing: 4) {
                ForEach(1...4, id: \.self) { index in
                    Capsule().fill(index <= state.rank ? state.color : Ink.muted.opacity(0.2)).frame(height: 5)
                }
            }.accessibilityHidden(true)
            Text(state.detail).font(.footnote).foregroundStyle(Ink.muted)
        }.panel()
    }

    private var memory: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Memory", systemImage: "memorychip").foregroundStyle(Ink.accent).font(.subheadline.bold())
            Text(data.ram > 0 ? Metrics.gibibytes(data.ram).formatted(.number.precision(.fractionLength(1))) + " GiB" : "—").font(.title3.bold())
            Text("Physical RAM").font(.footnote).foregroundStyle(Ink.muted)
            Text(data.available > 0 ? gb(data.available) + " available to Vitals" : "App limit unavailable").font(.footnote)
        }.panel()
    }

    private func explanation(_ title: String, _ description: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.headline).foregroundStyle(Ink.accent)
            Text(description).font(.subheadline)
        }.panel()
    }

    private var guide: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Readings").font(.system(.largeTitle, design: .serif, weight: .bold))

                    explanation("Battery", "The ring shows current charge. For maximum capacity, open Settings → Battery → Battery Health.")
                    explanation("Storage", "The bar shows used space on the data volume. Settings may count reclaimable files differently.")
                    explanation("Heat", "iOS reports four levels of thermal pressure. Normal and Warm correspond to nominal and fair. Serious and Critical indicate increasing performance limits. These are qualitative readings.")
                    explanation("Memory", "Physical RAM uses binary GiB. The second value estimates how much more memory Vitals can allocate in decimal GB. It changes with system conditions and does not measure system-wide free RAM.")
                    explanation("Privacy", "Readings refresh every 10 seconds while active. Vitals keeps no history and sends no data off your iPhone.")
                }.padding(18).frame(maxWidth: 650)
            }
            .frame(maxWidth: .infinity)
            .foregroundStyle(Ink.text)
            .background(Ink.canvas.ignoresSafeArea())
            .toolbarBackground(Ink.canvas, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { details = false }.tint(Ink.accent) }
            }
        }
    }
}

extension View {
    func panel() -> some View {
        self.frame(maxWidth: .infinity, alignment: .leading).padding(18)
            .background(Ink.surface, in: RoundedRectangle(cornerRadius: 24))
            .overlay(RoundedRectangle(cornerRadius: 24).stroke(Ink.detail.opacity(0.23)))
            .accessibilityElement(children: .combine)
    }
}
