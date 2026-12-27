import SwiftUI
import UIKit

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
        case .some(.nominal): return ("Normal", "No thermal pressure", 1, .mint)
        case .some(.fair): return ("Warm", "Slightly elevated", 2, .yellow)
        case .some(.serious): return ("Serious", "Performance may drop", 3, .orange)
        case .some(.critical): return ("Critical", "Let iPhone cool down", 4, .red)
        default: return ("Unavailable", "No reading", 0, .gray)
        }
    }
}

struct Dashboard: View {
    @Environment(\.scenePhase) private var phase
    @Environment(\.dynamicTypeSize) private var size
    @State private var data = Reading()
    @State private var details = false
    private let aqua = Color(red: 0.34, green: 0.93, blue: 0.8)
    private let blue = Color(red: 0.49, green: 0.75, blue: 1)

    private func gb(_ bytes: Int) -> String {
        (Double(bytes) / 1e9).formatted(.number.precision(.fractionLength(1))) + " GB"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Vitals").font(.largeTitle.bold())
                        Text("iPhone  ·  iOS " + data.version).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button { details = true } label: {
                        Image(systemName: "info.circle").font(.title2).frame(width: 44, height: 44)
                    }.accessibilityLabel("About these readings")
                }
                #if targetEnvironment(simulator)
                if Reading.preview != nil {
                    Label("Sample readings", systemImage: "photo").font(.caption).foregroundStyle(aqua)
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
                        .foregroundStyle(.secondary).monospacedDigit()
                    Spacer()
                    Button { data = .capture() } label: {
                        Label("Refresh", systemImage: "arrow.clockwise").frame(minHeight: 44)
                    }
                }.font(.footnote)
            }.padding(18).frame(maxWidth: 650)
        }
        .frame(maxWidth: .infinity)
        .background(LinearGradient(colors: [Color(red: 0.05, green: 0.14, blue: 0.18), Color(white: 0.035)], startPoint: .topLeading, endPoint: .bottom).ignoresSafeArea())
        .preferredColorScheme(.dark).tint(aqua)
        .sheet(isPresented: $details) {
            guide
                #if targetEnvironment(simulator)
                .onAppear { Reading.markVisible("guide") }
                #endif
        }
        .task(id: phase) { @MainActor in
            guard phase == .active else { return }
            #if targetEnvironment(simulator)
            if Reading.preview != nil {
                data = .capture()
                details = Reading.preview == "guide"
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
        let color = (data.charge ?? 1) <= 0.2 ? Color.orange : aqua
        let layout = size.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 18)) :
            AnyLayout(HStackLayout(spacing: 18))
        return layout {
            ZStack {
                Circle().stroke(.white.opacity(0.1), lineWidth: 10)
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
                Text(data.saving ? "Low Power Mode on" : "Low Power Mode off").font(.footnote).foregroundStyle(.secondary)
            }
        }.panel()
    }

    private var storage: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Storage", systemImage: "internaldrive").foregroundStyle(blue).font(.subheadline.bold())
            if let disk = data.disk {
                let used = disk.total - disk.free
                Text(gb(disk.free) + " free").font(.title2.bold())
                ProgressView(value: Double(used) / Double(disk.total)).tint(blue)
                    .accessibilityLabel("Storage used")
                Text(gb(used) + " used of " + gb(disk.total)).font(.footnote).foregroundStyle(.secondary)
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
                    Capsule().fill(index <= state.rank ? state.color : Color.white.opacity(0.12)).frame(height: 5)
                }
            }.accessibilityHidden(true)
            Text(state.detail).font(.footnote).foregroundStyle(.secondary)
        }.panel()
    }

    private var memory: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Memory", systemImage: "memorychip").foregroundStyle(Color(red: 0.78, green: 0.68, blue: 1)).font(.subheadline.bold())
            Text(data.ram > 0 ? Metrics.gibibytes(data.ram).formatted(.number.precision(.fractionLength(1))) + " GiB" : "—").font(.title3.bold())
            Text("Physical RAM").font(.footnote).foregroundStyle(.secondary)
            Text(data.available > 0 ? gb(data.available) + " available to Vitals" : "App limit unavailable").font(.footnote)
        }.panel()
    }

    private var guide: some View {
        NavigationStack {
            List {
                Section("Battery") { Text("The ring shows current charge. For maximum capacity, open Settings → Battery → Battery Health.") }
                Section("Storage") { Text("The bar shows used space on the data volume. Settings may count reclaimable files differently.") }
                Section("Heat") { Text("iOS reports four levels of thermal pressure. Normal and Warm correspond to nominal and fair. Serious and Critical indicate increasing performance limits. These are qualitative readings.") }
                Section("Memory") { Text("Physical RAM uses binary GiB. The second value estimates how much more memory Vitals can allocate in decimal GB. It changes with system conditions and does not measure system-wide free RAM.") }
                Section("Privacy") { Text("Readings refresh every 10 seconds while active. Vitals keeps no history and sends no data off your iPhone.") }
            }.navigationTitle("Readings").toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { details = false } }
            }
        }
    }
}

extension View {
    func panel() -> some View {
        self.frame(maxWidth: .infinity, alignment: .leading).padding(18)
            .background(.white.opacity(0.065), in: RoundedRectangle(cornerRadius: 24))
            .overlay(RoundedRectangle(cornerRadius: 24).stroke(.white.opacity(0.09)))
            .accessibilityElement(children: .combine)
    }
}
