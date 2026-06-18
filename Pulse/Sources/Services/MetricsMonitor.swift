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
    private let networkProvider: NetworkProvider
    private var storageManager: StorageManager?
    
    // Previous network state for calculating speed
    private var lastNetworkMetrics: NetworkMetrics?
    private var lastNetworkTime: Date?
    
    // Batch Writing State
    typealias BufferedMetric = (cpu: Double, memoryActive: UInt64, memoryTotal: UInt64, diskUsed: UInt64, diskTotal: UInt64, battery: Double, timestamp: Date)
    private var metricsBuffer: [BufferedMetric] = []
    private var pollCount = 0
    private let bufferSize = 60
    
    // Callback to update the ViewModel on the MainActor: (cpu, mem, disk, batt, uploadSpeedBytes, downloadSpeedBytes)
    private let updateCallback: @Sendable @MainActor (Double, MemoryMetrics, DiskMetrics, BatteryMetrics, UInt64, UInt64) -> Void
    
    init(
        cpuProvider: CPUProvider = CPUProviderImpl(),
        memoryProvider: MemoryProvider = MemoryProviderImpl(),
        diskProvider: DiskProvider = DiskProviderImpl(),
        batteryProvider: BatteryProvider = BatteryProviderImpl(),
        networkProvider: NetworkProvider = NetworkProviderImpl(),
        updateCallback: @escaping @Sendable @MainActor (Double, MemoryMetrics, DiskMetrics, BatteryMetrics, UInt64, UInt64) -> Void
    ) {
        self.cpuProvider = cpuProvider
        self.memoryProvider = memoryProvider
        self.diskProvider = diskProvider
        self.batteryProvider = batteryProvider
        self.networkProvider = networkProvider
        self.updateCallback = updateCallback
        
        do {
            self.storageManager = try StorageManagerImpl()
        } catch {
            // Failed to init storage
        }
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
    
    private func flushMetricsBuffer() async {
        guard !metricsBuffer.isEmpty else { return }
        
        do {
            try await storageManager?.saveMetrics(metricsBuffer)
            metricsBuffer.removeAll()
        } catch {
            // Batch insert failed
        }
    }
    
    private func pollLoop() async {
        while isRunning && !Task.isCancelled {
            // Fetch metrics
            let cpu = (try? cpuProvider.getCPUUsage()) ?? 0.0
            let mem = (try? memoryProvider.getMemoryUsage()) ?? MemoryMetrics(active: 0, wired: 0, compressed: 0, free: 0, total: 1)
            let disk = (try? diskProvider.getDiskUsage()) ?? DiskMetrics(used: 0, free: 0, total: 1)
            let battery = (try? batteryProvider.getBatteryStatus()) ?? BatteryMetrics(percentage: 0, isCharging: false, timeRemaining: nil, health: "Unknown")
            
            // Network Speed Calculation
            let currentNetwork = (try? networkProvider.getNetworkUsage()) ?? NetworkMetrics(bytesReceived: 0, bytesSent: 0)
            let now = Date()
            
            var uploadSpeed: UInt64 = 0
            var downloadSpeed: UInt64 = 0
            
            if let lastNet = lastNetworkMetrics, let lastTime = lastNetworkTime {
                let timeDelta = now.timeIntervalSince(lastTime)
                if timeDelta > 0 {
                    if currentNetwork.bytesSent >= lastNet.bytesSent {
                        uploadSpeed = UInt64(Double(currentNetwork.bytesSent - lastNet.bytesSent) / timeDelta)
                    }
                    if currentNetwork.bytesReceived >= lastNet.bytesReceived {
                        downloadSpeed = UInt64(Double(currentNetwork.bytesReceived - lastNet.bytesReceived) / timeDelta)
                    }
                }
            }
            
            lastNetworkMetrics = currentNetwork
            lastNetworkTime = now
            
            // Dispatch to MainActor
            await MainActor.run {
                updateCallback(cpu, mem, disk, battery, uploadSpeed, downloadSpeed)
            }
            
            // Buffer metric for batch insert
            let snapshot: BufferedMetric = (
                cpu: cpu,
                memoryActive: mem.active,
                memoryTotal: mem.total,
                diskUsed: disk.used,
                diskTotal: disk.total,
                battery: Double(battery.percentage),
                timestamp: now
            )
            
            metricsBuffer.append(snapshot)
            pollCount += 1
            
            if pollCount >= bufferSize {
                await flushMetricsBuffer()
                pollCount = 0
            }
            
            // Sleep for the current interval
            do {
                try await Task.sleep(nanoseconds: UInt64(pollingInterval * 1_000_000_000))
            } catch {
                break
            }
        }
        
        // Final flush if task is cancelled
        await flushMetricsBuffer()
    }
    
    deinit {
        // Can't await flushMetricsBuffer from deinit, so rely on the cancellation flush above.
        // We could detach a task but storageManager may be deallocated.
    }
}
