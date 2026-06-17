import Foundation
import IOKit.ps

final class BatteryProviderImpl: BatteryProvider {
    func getBatteryStatus() throws -> BatteryMetrics {
        let snapshot = IOPSCopyPowerSourcesInfo().takeRetainedValue()
        let sources = IOPSCopyPowerSourcesList(snapshot).takeRetainedValue() as Array
        
        guard let source = sources.first else {
            throw SystemAccessError.batteryReadFailed
        }
        
        let description = IOPSGetPowerSourceDescription(snapshot, source).takeUnretainedValue() as! [String: Any]
        
        let currentCapacity = description[kIOPSCurrentCapacityKey] as? Int ?? 0
        let maxCapacity = description[kIOPSMaxCapacityKey] as? Int ?? 100
        let isCharging = description[kIOPSIsChargingKey] as? Bool ?? false
        let timeToEmpty = description[kIOPSTimeToEmptyKey] as? Int
        let timeToFull = description[kIOPSTimeToFullChargeKey] as? Int
        let healthCondition = description[kIOPSBatteryHealthConditionKey] as? String ?? "Unknown"
        
        var percentage = 0
        if maxCapacity > 0 {
            percentage = Int((Double(currentCapacity) / Double(maxCapacity)) * 100.0)
        }
        
        var timeRemaining: Int? = nil
        if isCharging {
            if let ttf = timeToFull, ttf > 0 {
                timeRemaining = ttf
            }
        } else {
            if let tte = timeToEmpty, tte > 0 {
                timeRemaining = tte
            }
        }
        
        return BatteryMetrics(
            percentage: percentage,
            isCharging: isCharging,
            timeRemaining: timeRemaining,
            health: healthCondition
        )
    }
}
