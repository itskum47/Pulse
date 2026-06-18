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
        
        // Sometimes macOS uses "BatteryHealth" or "BatteryHealthCondition"
        let healthCondition = (description["BatteryHealth"] as? String) ?? (description[kIOPSBatteryHealthConditionKey] as? String) ?? "Good"
        
        // Power Source State ("AC Power" or "Battery Power")
        let powerSourceState = description[kIOPSPowerSourceStateKey] as? String ?? "Battery Power"
        
        var percentage = 0
        if maxCapacity > 0 {
            percentage = Int((Double(currentCapacity) / Double(maxCapacity)) * 100.0)
        }
        
        var timeRemaining: Int? = nil
        
        if powerSourceState == kIOPSACPowerValue {
            // It's plugged in!
            if isCharging, let ttf = timeToFull, ttf > 0 {
                timeRemaining = ttf
            } else {
                // If it's plugged in but NOT charging (e.g. optimized battery charging holds it at 80%)
                // We leave timeRemaining = nil so the view model can map it.
                // We'll overload timeRemaining = -2 to indicate "Plugged In"
                timeRemaining = -2
            }
        } else {
            // Battery Power
            if let tte = timeToEmpty {
                if tte > 0 {
                    timeRemaining = tte
                } else if tte == -1 {
                    // -1 means still calculating
                    timeRemaining = -1
                }
            }
        }
        // Log disabled
        
        return BatteryMetrics(
            percentage: percentage,
            isCharging: isCharging,
            timeRemaining: timeRemaining,
            health: healthCondition
        )
    }
}
