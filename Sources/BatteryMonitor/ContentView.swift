import SwiftUI
import AppKit
import ServiceManagement

struct ContentView: View {
    @EnvironmentObject var batteryModel: BatteryModel
    @AppStorage("launchAtLogin") private var launchAtLogin = false
    @AppStorage("lowChargeLimit") private var lowChargeLimit: Double = 20
    
    var body: some View {
        VStack(spacing: 16) {
            // Header
            HStack {
                Text("Battery Monitor")
                    .font(.headline)
                Spacer()
                Button("Quit") {
                    NSApplication.shared.terminate(nil)
                }
                .buttonStyle(.plain)
                .font(.caption)
            }
            
            Divider()
            
            // Battery Status
            HStack(spacing: 20) {
                ZStack {
                    Circle()
                        .stroke(lineWidth: 6)
                        .opacity(0.3)
                        .foregroundColor(batteryColor)
                    
                    Circle()
                        .trim(from: 0.0, to: CGFloat(batteryModel.state.level) / 100.0)
                        .stroke(style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round))
                        .foregroundColor(batteryColor)
                        .rotationEffect(Angle(degrees: 270.0))
                        .animation(.linear, value: batteryModel.state.level)
                    
                    if batteryModel.state.isCharging {
                        Image(systemName: "bolt.fill")
                            .font(.title2)
                            .foregroundColor(batteryColor)
                    } else if batteryModel.state.isPluggedIn {
                        Image(systemName: "pause.fill")
                            .font(.title2)
                            .foregroundColor(batteryColor)
                    } else {
                        Text("\(batteryModel.state.level)%")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(batteryColor)
                    }
                }
                .frame(width: 70, height: 70)
                
                VStack(alignment: .leading, spacing: 5) {
                    Text(statusText)
                        .font(.headline)
                    
                    if batteryModel.state.health > 0 {
                        HStack {
                            Text("Capacity:")
                            Spacer()
                            Text("\(batteryModel.state.health)%")
                        }
                        .font(.caption)
                        .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Cycles:")
                        Spacer()
                        Text("\(batteryModel.state.cycleCount)")
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.vertical, 5)
            
            Divider()
            
            // Controls
            VStack(alignment: .leading, spacing: 12) {
                // Low Charge Alert
                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        Text("Low Charge Alert: \(Int(lowChargeLimit))%")
                        Spacer()
                    }
                    Slider(value: $lowChargeLimit, in: 10...70, step: 5)
                }
                .padding(.top, 4)
                
                Toggle("Launch at Login", isOn: $launchAtLogin)
                    .toggleStyle(.switch)
                    .onChange(of: launchAtLogin) { _, newValue in
                        setLaunchAtLogin(enabled: newValue)
                    }
            }
        }
        .padding()
        .frame(width: 280)
    }
    
    // MARK: - Computed Properties
    
    var statusText: String {
        if batteryModel.state.isCharging { return "Charging" }
        if batteryModel.state.isPluggedIn { return "Charging Paused" }
        return "Discharging"
    }
    
    var batteryColor: Color {
        if Double(batteryModel.state.level) <= lowChargeLimit { return .red }
        if batteryModel.state.level <= 40 { return .yellow }
        return .green
    }
    
    // MARK: - Utilities
    
    func setLaunchAtLogin(enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            print("Launch at login error: \(error.localizedDescription)")
            // Revert toggle to reflect actual state
            launchAtLogin = !enabled
        }
    }
}
