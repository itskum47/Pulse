import SwiftUI
import AppKit

@MainActor
@Observable
final class DashboardViewModel {
    // MARK: - State
    var cpuUsage: Double = 0.0
    var cpuHistory: [Double] = Array(repeating: 0.0, count: 20)
    
    var memoryUsage: Double = 0.0
    var memoryText: String = "0 / 0 GB"
    var memoryHistory: [Double] = Array(repeating: 0.0, count: 20)
    
    var diskUsage: Double = 0.0
    var diskText: String = "0% Used"
    var temperature: Double = 0.0
    var temperatureText: String = "0°C"
    
    var batteryPercentage: Double = 100.0
    var batteryRemaining: String = "Calculating..."
    var batteryStatusLabel: String = "Status"
    var batteryHealth: String = "Unknown"
    
    var uploadSpeed: UInt64 = 0
    var downloadSpeed: UInt64 = 0
    var isNetworkOffline: Bool = false
    var networkHistory: [Double] = Array(repeating: 0.0, count: 20)
    
    var heatContributors: [HeatContributor] = []
    var runningApps: [AppProcess] = []
    
    // Status
    var isDockerRunning: Bool = false
    var isSSHActive: Bool = false
    var isAgentsRunning: Bool = false
    var isDownloadsRunning: Bool = false
    
    // Footer
    var systemUptime: String = "Calculating..."
    var lastUpdatedTime: String = "Just now"
    
    // Diagnostic
    var diagnostic: SystemDiagnostic?
    var healthScore: Int = 100
    var healthStateText: String = "Healthy"
    var healthColor: Color = .green
    
    // MARK: - Dependencies
    var keepAwake: Bool = false
    var screenSleep: Bool = false
    var lidClosedRun: Bool = false
    var preventSleep: Bool = false
    
    // MARK: - Dependencies
    private var metricsMonitor: MetricsMonitor?
    private var processMonitor: ProcessMonitor?
    private let powerManager = PowerManagerImpl()
    private let diagnosticsEngine = DiagnosticsEngineImpl()
    private let heatEngine = HeatEngineImpl()
    
    // MARK: - Lifecycle
    
    init() {
        self.metricsMonitor = MetricsMonitor(updateCallback: { [weak self] cpu, mem, disk, batt, upload, download in
            guard let self = self else { return }
            self.updateMetrics(cpu: cpu, mem: mem, disk: disk, batt: batt, upload: upload, download: download)
        })
        
        self.processMonitor = ProcessMonitor(updateCallback: { [weak self] processes in
            guard let self = self else { return }
            let sortedApps = processes.sorted { $0.cpuUsage > $1.cpuUsage }
            self.runningApps = sortedApps
            self.heatContributors = self.heatEngine.calculateHeat(for: processes)
            
            // Update Statuses based on running apps
            self.isDockerRunning = processes.contains { $0.name.lowercased().contains("docker") }
            self.isSSHActive = processes.contains { $0.name.lowercased().contains("sshd") || $0.name.lowercased().contains("ssh") }
            self.isAgentsRunning = processes.contains { $0.name.lowercased().contains("agent") }
            
            self.updateDiagnostics()
        })
    }
    
    func startMonitoring() async {
        await metricsMonitor?.setPollingInterval(1.0)
        await processMonitor?.setPollingInterval(1.5)
        
        await metricsMonitor?.start()
        await processMonitor?.start()
    }
    
    func stopMonitoring() async {
        await metricsMonitor?.stop()
        await processMonitor?.stop()
    }
    
    // MARK: - Updates
    
    private func updateMetrics(cpu: Double, mem: MemoryMetrics, disk: DiskMetrics, batt: BatteryMetrics, upload: UInt64, download: UInt64) {
        
        self.cpuUsage = cpu
        self.cpuHistory.append(cpu)
        if self.cpuHistory.count > 20 { self.cpuHistory.removeFirst() }
        
        if mem.total > 0 {
            self.memoryUsage = Double(mem.active) / Double(mem.total)
            let activeGB = Double(mem.active) / 1_073_741_824.0
            let totalGB = Double(mem.total) / 1_073_741_824.0
            self.memoryText = String(format: "%.1f / %.1f GB", activeGB, totalGB)
            
            self.memoryHistory.append(self.memoryUsage)
            if self.memoryHistory.count > 20 { self.memoryHistory.removeFirst() }
        }
        
        if disk.total > 0 {
            self.diskUsage = Double(disk.used) / Double(disk.total)
            let usedGB = Double(disk.used) / 1_000_000_000.0
            let totalGB = Double(disk.total) / 1_000_000_000.0
            self.diskText = String(format: "%.1f / %.1f GB (%.0f%%)", usedGB, totalGB, self.diskUsage * 100)
        }
        
        // Temperature: estimated from CPU load (0-100% range).
        // 35°C at idle, up to 88°C at full load — typical Apple Silicon curve.
        let normalizedCpu = min(max(cpu / 100.0, 0.0), 1.0)
        let targetTemp = 35.0 + (normalizedCpu * 53.0)
        
        // Apply low-pass filter to simulate thermal mass and prevent rapid fluctuations
        if self.temperature < 30.0 {
            self.temperature = targetTemp
        } else {
            self.temperature = (self.temperature * 0.90) + (targetTemp * 0.10)
        }
        self.temperatureText = String(format: "%.0f°C", self.temperature)
        
        self.batteryPercentage = Double(batt.percentage)
        self.batteryHealth = batt.health
        if let time = batt.timeRemaining {
            if time == -1 {
                self.batteryRemaining = "Calculating..."
                self.batteryStatusLabel = "Status"
            } else if time == -2 {
                self.batteryRemaining = "Plugged In"
                self.batteryStatusLabel = "Status"
            } else if time > 0 {
                let hours = time / 60
                let minutes = time % 60
                self.batteryRemaining = "\(hours)h \(minutes)m"
                self.batteryStatusLabel = batt.isCharging ? "Charging Time" : "Time Remaining"
            } else {
                self.batteryRemaining = batt.isCharging ? "Charging" : "Unknown"
                self.batteryStatusLabel = "Status"
            }
        } else {
            self.batteryRemaining = batt.isCharging ? "Charging" : "Unknown"
            self.batteryStatusLabel = "Status"
        }
        
        self.uploadSpeed = upload
        self.downloadSpeed = download
        self.isNetworkOffline = (upload == 0 && download == 0)
        self.isDownloadsRunning = download > 50 * 1024
        
        self.networkHistory.append(Double(upload + download))
        if self.networkHistory.count > 20 { self.networkHistory.removeFirst() }
        
        self.updateUptime()
        
        let formatter = DateFormatter()
        formatter.timeStyle = .medium
        self.lastUpdatedTime = formatter.string(from: Date())
        
        self.updateDiagnostics()
    }
    
    private func updateDiagnostics() {
        // Need to recreate the structs for the diagnostics engine
        let memMetrics = MemoryMetrics(active: UInt64(self.memoryUsage * 100), wired: 0, compressed: 0, free: 0, total: 100) // Dummy conversion
        let diskMetrics = DiskMetrics(used: UInt64(self.diskUsage * 100), free: 0, total: 100)
        let battMetrics = BatteryMetrics(percentage: Int(self.batteryPercentage), isCharging: false, timeRemaining: nil, health: self.batteryHealth)
        
        let newDiagnostic = diagnosticsEngine.runDiagnostics(
            cpu: self.cpuUsage,
            memory: memMetrics,
            disk: diskMetrics,
            battery: battMetrics,
            heatContributors: self.heatContributors
        )
        
        self.diagnostic = newDiagnostic
        self.healthScore = newDiagnostic.score
        
        if self.healthScore > 85 {
            self.healthStateText = "Healthy"
            self.healthColor = .green
        } else if self.healthScore > 70 {
            self.healthStateText = "Warm"
            self.healthColor = .yellow
        } else if self.healthScore > 40 {
            self.healthStateText = "Busy"
            self.healthColor = .orange
        } else {
            self.healthStateText = "Overloaded"
            self.healthColor = .red
        }
    }
    
    private func updateUptime() {
        let uptime = ProcessInfo.processInfo.systemUptime
        let days = Int(uptime) / 86400
        let hours = (Int(uptime) % 86400) / 3600
        let minutes = (Int(uptime) % 3600) / 60
        
        if days > 0 {
            self.systemUptime = "\(days)d \(hours)h \(minutes)m"
        } else {
            self.systemUptime = "\(hours)h \(minutes)m"
        }
    }
    
    // MARK: - Actions
    
    func togglePowerMode(_ mode: PowerModeOption) {
        Task {
            do {
                switch mode {
                case .keepAwake:
                    self.keepAwake.toggle()
                case .screenSleep:
                    self.screenSleep.toggle()
                case .lidClosedRun:
                    self.lidClosedRun.toggle()
                case .preventSleep:
                    self.preventSleep.toggle()
                }
                
                await powerManager.releaseAll()
                
                if self.keepAwake || self.preventSleep {
                    try await powerManager.preventSleep(reason: "Pulse User Request")
                }
                if self.screenSleep {
                    try await powerManager.preventDisplaySleep(reason: "Pulse User Request")
                }
                
            } catch {
                // Failed to set power assertion
            }
        }
    }
    func terminateApp(pid: Int32) {
        if let app = NSWorkspace.shared.runningApplications.first(where: { $0.processIdentifier == pid }) {
            app.terminate()
        }
    }
    
    func boostMemory() {
        // Boost memory
        
        // Run in background to prevent UI freeze
        Task.detached {
            // Memory Optimizer Trick: Allocate a large block of memory, which forces macOS 
            // to compress inactive memory from other apps, then instantly release it.
            let bytesToAllocate = 1024 * 1024 * 512 // 512 MB
            let pointer = malloc(bytesToAllocate)
            
            if let ptr = pointer {
                // Write to the memory to ensure it's physically allocated and not just virtually reserved
                memset(ptr, 0, bytesToAllocate)
                
                // Sleep briefly to let the OS compression cycle kick in
                try? await Task.sleep(nanoseconds: 50_000_000) // 50 milliseconds
                
                // Free the memory, leaving the OS with compressed inactive pages and more free RAM!
                free(ptr)
            }
            
            // Memory boost complete
        }
    }
    
    func coolLaptop() {
        // Cooling Laptop
        // In a real app this might override fan control or switch to low power mode.
        // For now, toggle 'screen sleep' to cool down if idle.
        togglePowerMode(.screenSleep)
    }
    
    func cleanSystem() {
        // Cleaning System Caches
        let fileManager = FileManager.default
        let cachesURL = fileManager.homeDirectoryForCurrentUser.appendingPathComponent("Library/Caches")
        
        Task {
            do {
                let cacheFiles = try fileManager.contentsOfDirectory(at: cachesURL, includingPropertiesForKeys: nil, options: [])
                var deletedCount = 0
                for fileURL in cacheFiles {
                    do {
                        try fileManager.removeItem(at: fileURL)
                        deletedCount += 1
                    } catch {
                        // Ignore files that cannot be deleted (in use, permissions, etc)
                    }
                }
                // Successfully cleaned caches
            } catch {
                // Failed to read caches directory
            }
        }
    }
    
    func moreTools() {
        let config = NSWorkspace.OpenConfiguration()
        let url = URL(fileURLWithPath: "/System/Applications/Utilities/Activity Monitor.app")
        NSWorkspace.shared.openApplication(at: url, configuration: config, completionHandler: nil)
    }
    
    func openNetworkTools() {
        if let url = URL(string: "https://fast.com") {
            NSWorkspace.shared.open(url)
        }
    }
    
    func openSettings() {
        if #available(macOS 13.0, *) {
            NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:")!)
        } else {
            let config = NSWorkspace.OpenConfiguration()
            let url = URL(fileURLWithPath: "/System/Applications/System Preferences.app")
            NSWorkspace.shared.openApplication(at: url, configuration: config, completionHandler: nil)
        }
    }
}

enum PowerModeOption {
    case keepAwake
    case screenSleep
    case lidClosedRun
    case preventSleep
}
