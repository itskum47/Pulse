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
    
    // Formatted strings for display
    var memoryText: String {
        "\(Int(memoryUsage * 100))%"
    }
    
    var diskText: String {
        "\(Int(diskUsage * 100))%"
    }
    
    private var monitor: MetricsMonitor?
    
    init() {
        // Initialize monitor and pass the callback
        monitor = MetricsMonitor(updateCallback: { [weak self] cpu, mem, disk, batt in
            self?.updateMetrics(cpu: cpu, mem: mem, disk: disk, batt: batt)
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
    
    private func updateMetrics(cpu: Double, mem: MemoryMetrics, disk: DiskMetrics, batt: BatteryMetrics) {
        self.cpuUsage = cpu
        self.memoryUsage = mem.percentage
        self.diskUsage = disk.percentage
        
        self.batteryPercentage = batt.percentage
        self.batteryIsCharging = batt.isCharging
        self.batteryTimeRemaining = batt.timeRemaining
    }
}
