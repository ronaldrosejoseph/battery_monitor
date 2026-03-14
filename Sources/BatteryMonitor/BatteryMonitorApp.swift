import SwiftUI
import UserNotifications
import AppKit

struct BatteryMonitorApp: App {
    @StateObject private var batteryModel = BatteryModel()
    @AppStorage("lowChargeLimit") private var lowChargeLimit: Double = 20
    
    var body: some Scene {
        MenuBarExtra {
            ContentView()
                .environmentObject(batteryModel)
        } label: {
            HStack(spacing: 4) {
                Image(systemName: iconName)
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(isLow ? Color.red : Color.primary)
                Text("\(batteryModel.state.level)%")
                    .foregroundStyle(isLow ? Color.red : Color.primary)
            }
        }
        .menuBarExtraStyle(.window)
    }
    
    var isLow: Bool {
        Double(batteryModel.state.level) <= lowChargeLimit && !batteryModel.state.isPluggedIn
    }
    
    var iconName: String {
        let level = batteryModel.state.level
        let charging = batteryModel.state.isCharging
        let pluggedIn = batteryModel.state.isPluggedIn
        
        if charging {
            return "battery.100.bolt"
        } else if pluggedIn {
            return "powerplug"
        } else if isLow {
            return "battery.0"
        } else {
            switch level {
            case 0...10: return "battery.0"
            case 11...30: return "battery.25"
            case 31...60: return "battery.50"
            case 61...85: return "battery.75"
            default: return "battery.100"
            }
        }
    }
}

class BatteryModel: ObservableObject {
    @Published var state: BatteryState
    private var hasAlertedForLow = false
    
    init() {
        self.state = Battery.shared.getBatteryState()
        
        // Request notification permission
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, error in
            if let error = error {
                print("Notification authorization error: \(error.localizedDescription)")
            } else if !granted {
                print("Notification permission denied by user.")
            }
        }
        
        Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            let newState = Battery.shared.getBatteryState()
            
            DispatchQueue.main.async {
                if self.state != newState {
                    self.state = newState
                }
                self.checkLowBattery()
            }
        }
    }
    
    private func checkLowBattery() {
        // Read limit from UserDefaults (synced with @AppStorage)
        let limit = UserDefaults.standard.object(forKey: "lowChargeLimit") as? Double ?? 20.0
        let level = Double(state.level)
        
        if level <= limit {
            if !hasAlertedForLow && !state.isPluggedIn {
                sendLowBatteryNotification()
                showLowBatteryAlert()
                hasAlertedForLow = true
            }
        } else {
            // Reset if level is above limit
            // This ensures alerting happens again if battery drops below limit after any charge
            hasAlertedForLow = false
        }
    }
    
    private func showLowBatteryAlert() {
        DispatchQueue.main.async {
            let alert = NSAlert()
            alert.messageText = "Battery Low"
            alert.informativeText = "Battery level is \(self.state.level)%. Please connect your charger."
            alert.alertStyle = .warning
            alert.addButton(withTitle: "OK")
            
            // Bring app to front to show alert
            NSApp.activate(ignoringOtherApps: true)
            alert.runModal()
        }
    }
    
    private func sendLowBatteryNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Battery Low — \(state.level)%"
        content.body = "Please connect your charger."
        content.sound = UNNotificationSound.default
        
        let request = UNNotificationRequest(identifier: "LowBatteryAlert", content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }
}
