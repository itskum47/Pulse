import SwiftUI

@MainActor
@Observable
final class DiagnosticsViewModel {
    var diagnostic: SystemDiagnostic?
    
    private let engine: DiagnosticsEngine
    private var metricsMonitor: MetricsMonitor?
    private var processMonitor: ProcessMonitor?
    
    // We cache the latest values to run the engine
    private var lastCPU: Double = 0
    private var lastMemory = MemoryMetrics(active: 0, wired: 0, compressed: 0, free: 0, total: 1)
    private var lastDisk = DiskMetrics(used: 0, free: 0, total: 1)
    private var lastBattery = BatteryMetrics(percentage: 100, isCharging: true, timeRemaining: nil, health: "Good")
    private var lastHeatContributors: [HeatContributor] = []
    
    init(engine: DiagnosticsEngine = DiagnosticsEngineImpl()) {
        self.engine = engine
        
        self.metricsMonitor = MetricsMonitor(updateCallback: { [weak self] cpu, mem, disk, batt, _, _ in
            guard let self = self else { return }
            self.lastCPU = cpu
            self.lastMemory = mem
            self.lastDisk = disk
            self.lastBattery = batt
            self.evaluate()
        })
        
        self.processMonitor = ProcessMonitor(updateCallback: { [weak self] processes in
            guard let self = self else { return }
            let heatEngine = HeatEngineImpl()
            self.lastHeatContributors = heatEngine.calculateHeat(for: processes)
            self.evaluate()
        })
    }
    
    func startMonitoring() async {
        await metricsMonitor?.setPollingInterval(3.0)
        await processMonitor?.setPollingInterval(3.0)
        await metricsMonitor?.start()
        await processMonitor?.start()
    }
    
    func stopMonitoring() async {
        await metricsMonitor?.stop()
        await processMonitor?.stop()
    }
    
    private func evaluate() {
        self.diagnostic = engine.runDiagnostics(
            cpu: lastCPU,
            memory: lastMemory,
            disk: lastDisk,
            battery: lastBattery,
            heatContributors: lastHeatContributors
        )
    }
}
