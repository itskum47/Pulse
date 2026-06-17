import SwiftUI

@MainActor
@Observable
final class PowerViewModel {
    var isPreventingSystemSleep = false
    var isPreventingDisplaySleep = false
    
    private let powerManager: PowerManager
    
    init(powerManager: PowerManager = PowerManagerImpl()) {
        self.powerManager = powerManager
    }
    
    func toggleSystemSleep() {
        Task {
            if isPreventingSystemSleep {
                await powerManager.releaseAll()
                if isPreventingDisplaySleep {
                    try? await powerManager.preventDisplaySleep(reason: "Pulse User Request")
                }
            } else {
                try? await powerManager.preventSleep(reason: "Pulse User Request")
            }
            await updateState()
        }
    }
    
    func toggleDisplaySleep() {
        Task {
            if isPreventingDisplaySleep {
                await powerManager.releaseAll()
                if isPreventingSystemSleep {
                    try? await powerManager.preventSleep(reason: "Pulse User Request")
                }
            } else {
                try? await powerManager.preventDisplaySleep(reason: "Pulse User Request")
            }
            await updateState()
        }
    }
    
    func updateState() async {
        isPreventingSystemSleep = await powerManager.isPreventingSleep
        isPreventingDisplaySleep = await powerManager.isPreventingDisplaySleep
    }
}
