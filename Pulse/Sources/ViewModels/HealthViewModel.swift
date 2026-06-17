import SwiftUI
import Observation

@Observable
@MainActor
final class HealthViewModel {
    var cpuUsage: Double = 0.0
    var memoryUsage: Double = 0.0
    var diskUsage: Double = 0.0
    
    var batteryPercentage: Int = 100
    var batteryIsCharging: Bool = false
    var batteryTimeRemaining: Int? = nil
    
    var uploadSpeedBytes: UInt64 = 0
    var downloadSpeedBytes: UInt64 = 0
    
    // Formatted strings for display
    var memoryText: String {
        "\(Int(memoryUsage * 100))%"
    }
    
    var diskText: String {
        "\(Int(diskUsage * 100))%"
    }
    
    private func formatSpeed(_ bytes: UInt64) -> String {
        let kb = Double(bytes) / 1024.0
        if kb > 1024 {
            let mb = kb / 1024.0
            return String(format: "%.1f MB/s", mb)
        }
        return String(format: "%.0f KB/s", kb)
    }
    
    var uploadSpeedText: String { formatSpeed(uploadSpeedBytes) }
    var downloadSpeedText: String { formatSpeed(downloadSpeedBytes) }
    
    var isNetworkOffline: Bool {
        // Simple heuristic: if bytes received are exactly 0 continuously, might be offline. 
        // We can just return false for now or use NWPathMonitor for real detection.
        false
    }
    
    private var monitor: MetricsMonitor?
    
    init() {
        // Initialize monitor and pass the callback
        monitor = MetricsMonitor(updateCallback: { [weak self] cpu, mem, disk, batt, up, down in
            self?.updateMetrics(cpu: cpu, mem: mem, disk: disk, batt: batt, up: up, down: down)
        })
    }
    
    func startMonitoring() async {
        await monitor?.setPollingInterval(1.0)
        await monitor?.start()
    }
    
    func stopMonitoring() async {
        // Instead of fully stopping, slow down polling when hidden
        await monitor?.setPollingInterval(5.0)
    }
    
    private func updateMetrics(cpu: Double, mem: MemoryMetrics, disk: DiskMetrics, batt: BatteryMetrics, up: UInt64, down: UInt64) {
        self.cpuUsage = cpu
        self.memoryUsage = mem.percentage
        self.diskUsage = disk.percentage
        
        self.batteryPercentage = batt.percentage
        self.batteryIsCharging = batt.isCharging
        self.batteryTimeRemaining = batt.timeRemaining
        
        self.uploadSpeedBytes = up
        self.downloadSpeedBytes = down
    }
}
