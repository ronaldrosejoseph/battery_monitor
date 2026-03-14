import Foundation
import IOKit.ps

struct BatteryState: Equatable {
    var level: Int
    var isCharging: Bool
    var isPluggedIn: Bool
    var health: Int
    var cycleCount: Int
    var maxCapacity: Int
    var designCapacity: Int
}

class Battery {
    static let shared = Battery()
    
    func getBatteryState() -> BatteryState {
        let snapshot = IOPSCopyPowerSourcesInfo().takeRetainedValue()
        
        let sources = IOPSCopyPowerSourcesList(snapshot).takeRetainedValue() as [CFTypeRef]
        
        var level = 0
        var isCharging = false
        var isPluggedIn = false
        var maxCap = 0
        var designCap = 0
        var cycles = 0
        
        for source in sources {
            if let info = IOPSGetPowerSourceDescription(snapshot, source).takeUnretainedValue() as? [String: Any] {
                if let type = info[kIOPSTypeKey] as? String, type == kIOPSInternalBatteryType {
                    level = info[kIOPSCurrentCapacityKey] as? Int ?? 0
                    isCharging = (info[kIOPSIsChargingKey] as? Bool) ?? false
                }
            }
        }
        
        // Determine plugged-in state from providing power source type
        if let type = IOPSGetProvidingPowerSourceType(snapshot)?.takeRetainedValue() as String? {
             isPluggedIn = (type == kIOPSACPowerValue)
        }
        
        // Get detailed info from IORegistry for capacity and cycle count
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleSmartBattery"))
        defer { IOObjectRelease(service) }
        
        if service != 0 {
            if let prop = IORegistryEntryCreateCFProperty(service, "CycleCount" as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue() as? Int {
                cycles = prop
            }
            if let prop = IORegistryEntryCreateCFProperty(service, "DesignCapacity" as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue() as? Int {
                designCap = prop
            }
            if let prop = IORegistryEntryCreateCFProperty(service, "AppleRawMaxCapacity" as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue() as? Int {
                maxCap = prop
            } else if let prop = IORegistryEntryCreateCFProperty(service, "MaxCapacity" as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue() as? Int {
                maxCap = prop
            }
        }
        
        var health = 100
        if designCap > 0 && maxCap > 0 {
            health = Int((Double(maxCap) / Double(designCap)) * 100)
        }
        
        return BatteryState(
            level: level,
            isCharging: isCharging,
            isPluggedIn: isPluggedIn,
            health: health,
            cycleCount: cycles,
            maxCapacity: maxCap,
            designCapacity: designCap
        )
    }
}
