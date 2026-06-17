import Foundation
import IOKit.pwr_mgt

// MARK: - Power Mode Protocol

enum PowerAssertionType: String, Sendable {
    case preventSystemSleep = "PreventSystemSleep"
    case preventDisplaySleep = "PreventUserIdleDisplaySleep"
}

protocol PowerManager: Sendable {
    var isPreventingSleep: Bool { get async }
    var isPreventingDisplaySleep: Bool { get async }
    
    func preventSleep(reason: String) async throws
    func preventDisplaySleep(reason: String) async throws
    func releaseAll() async
}

// MARK: - Implementation

actor PowerManagerImpl: PowerManager {
    
    private var systemSleepAssertionID: IOPMAssertionID = 0
    private var displaySleepAssertionID: IOPMAssertionID = 0
    
    var isPreventingSleep: Bool {
        return systemSleepAssertionID != 0
    }
    
    var isPreventingDisplaySleep: Bool {
        return displaySleepAssertionID != 0
    }
    
    func preventSleep(reason: String) throws {
        guard systemSleepAssertionID == 0 else { return }
        
        var assertionID: IOPMAssertionID = 0
        let success = IOPMAssertionCreateWithName(
            kIOPMAssertionTypeNoIdleSleep as CFString,
            IOPMAssertionLevel(kIOPMAssertionLevelOn),
            reason as CFString,
            &assertionID
        )
        
        if success == kIOReturnSuccess {
            systemSleepAssertionID = assertionID
        }
    }
    
    func preventDisplaySleep(reason: String) throws {
        guard displaySleepAssertionID == 0 else { return }
        
        var assertionID: IOPMAssertionID = 0
        let success = IOPMAssertionCreateWithName(
            kIOPMAssertionTypePreventUserIdleDisplaySleep as CFString,
            IOPMAssertionLevel(kIOPMAssertionLevelOn),
            reason as CFString,
            &assertionID
        )
        
        if success == kIOReturnSuccess {
            displaySleepAssertionID = assertionID
        }
    }
    
    func releaseAll() {
        if systemSleepAssertionID != 0 {
            IOPMAssertionRelease(systemSleepAssertionID)
            systemSleepAssertionID = 0
        }
        if displaySleepAssertionID != 0 {
            IOPMAssertionRelease(displaySleepAssertionID)
            displaySleepAssertionID = 0
        }
    }
    
    deinit {
        // Actor deinits are async/isolated so we should just do best effort
        if systemSleepAssertionID != 0 {
            IOPMAssertionRelease(systemSleepAssertionID)
        }
        if displaySleepAssertionID != 0 {
            IOPMAssertionRelease(displaySleepAssertionID)
        }
    }
}
