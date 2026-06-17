import SwiftUI

@MainActor
@Observable
final class HeatViewModel {
    var contributors: [HeatContributor] = []
    
    private var processMonitor: ProcessMonitor?
    private let heatEngine: HeatEngine
    
    init(heatEngine: HeatEngine = HeatEngineImpl()) {
        self.heatEngine = heatEngine
        
        self.processMonitor = ProcessMonitor(updateCallback: { [weak self] processes in
            guard let self = self else { return }
            let newContributors = self.heatEngine.calculateHeat(for: processes)
            self.contributors = newContributors
        })
    }
    
    func startMonitoring() async {
        await processMonitor?.start()
    }
    
    func stopMonitoring() async {
        await processMonitor?.stop()
    }
    
    func quitApp(_ process: AppProcess) {
        if let app = NSWorkspace.shared.runningApplications.first(where: { $0.processIdentifier == process.id }) {
            app.terminate()
        }
    }
}
