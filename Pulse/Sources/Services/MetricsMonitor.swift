import Foundation

/// Orchestrates the continuous polling of system metrics.
actor MetricsMonitor: SystemMonitor {
    private var isRunning = false
    private var pollingInterval: TimeInterval = 1.0
    private var monitorTask: Task<Void, Never>?
    
    // Providers
    private let cpuProvider: CPUProvider
    private let memoryProvider: MemoryProvider
    private let diskProvider: DiskProvider
    private let batteryProvider: BatteryProvider
    
    // Callback to update the ViewModel on the MainActor
    private let updateCallback: @Sendable @MainActor (Double, MemoryMetrics, DiskMetrics, BatteryMetrics) -> Void
    
    init(
        cpuProvider: CPUProvider = CPUProviderImpl(),
        memoryProvider: MemoryProvider = MemoryProviderImpl(),
        diskProvider: DiskProvider = DiskProviderImpl(),
        batteryProvider: BatteryProvider = BatteryProviderImpl(),
        updateCallback: @escaping @Sendable @MainActor (Double, MemoryMetrics, DiskMetrics, BatteryMetrics) -> Void
    ) {
        self.cpuProvider = cpuProvider
        self.memoryProvider = memoryProvider
        self.diskProvider = diskProvider
        self.batteryProvider = batteryProvider
        self.updateCallback = updateCallback
    }
    
    func start() {
        guard !isRunning else { return }
        isRunning = true
        monitorTask = Task {
            await pollLoop()
        }
    }
    
    func stop() {
        isRunning = false
        monitorTask?.cancel()
        monitorTask = nil
    }
    
    func setPollingInterval(_ interval: TimeInterval) {
        self.pollingInterval = interval
    }
    
    private func pollLoop() async {
        while isRunning && !Task.isCancelled {
            // Fetch metrics
            let cpu = (try? cpuProvider.getCPUUsage()) ?? 0.0
            let mem = (try? memoryProvider.getMemoryUsage()) ?? MemoryMetrics(active: 0, wired: 0, compressed: 0, free: 0, total: 1)
            let disk = (try? diskProvider.getDiskUsage()) ?? DiskMetrics(used: 0, free: 0, total: 1)
            let battery = (try? batteryProvider.getBatteryStatus()) ?? BatteryMetrics(percentage: 0, isCharging: false, timeRemaining: nil, health: "Unknown")
            
            // Dispatch to MainActor
            await MainActor.run {
                updateCallback(cpu, mem, disk, battery)
            }
            
            // Sleep for the current interval
            do {
                try await Task.sleep(nanoseconds: UInt64(pollingInterval * 1_000_000_000))
            } catch {
                break
            }
        }
    }
}
