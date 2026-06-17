import Foundation
import AppKit

/// Base protocol for all monitoring services.
/// Defines the lifecycle and polling configuration.
protocol SystemMonitor: Actor {
    /// Starts the monitoring loop
    func start() async
    
    /// Stops the monitoring loop
    func stop() async
    
    /// Sets the polling interval based on visibility state
    func setPollingInterval(_ interval: TimeInterval) async
}

/// Protocols for specific system metrics
protocol CPUProvider: Sendable {
    func getCPUUsage() throws -> Double
}

protocol MemoryProvider: Sendable {
    func getMemoryUsage() throws -> MemoryMetrics
}

protocol DiskProvider: Sendable {
    func getDiskUsage() throws -> DiskMetrics
}

protocol BatteryProvider: Sendable {
    func getBatteryStatus() throws -> BatteryMetrics
}

protocol ThermalProvider: Sendable {
    func getTemperature() throws -> Double
}

protocol NetworkProvider: Sendable {
    func getNetworkUsage() throws -> NetworkMetrics
}

// MARK: - Metric Models

struct MemoryMetrics: Sendable, Equatable {
    let active: UInt64
    let wired: UInt64
    let compressed: UInt64
    let free: UInt64
    let total: UInt64
    
    var used: UInt64 { active + wired + compressed }
    var percentage: Double { Double(used) / Double(total) }
}

struct DiskMetrics: Sendable, Equatable {
    let used: UInt64
    let free: UInt64
    let total: UInt64
    
    var percentage: Double { Double(used) / Double(total) }
}

struct BatteryMetrics: Sendable, Equatable {
    let percentage: Int
    let isCharging: Bool
    let timeRemaining: Int? // in minutes, nil if calculating or not available
    let health: String
}

struct NetworkMetrics: Sendable, Equatable {
    let bytesReceived: UInt64
    let bytesSent: UInt64
}

// MARK: - Processes

struct AppProcess: Identifiable, Equatable, Sendable {
    let id: pid_t
    let name: String
    let cpuUsage: Double
    let memoryBytes: UInt64
    let bundleURL: URL?
    let icon: NSImage?
    
    static func == (lhs: AppProcess, rhs: AppProcess) -> Bool {
        lhs.id == rhs.id && lhs.cpuUsage == rhs.cpuUsage && lhs.memoryBytes == rhs.memoryBytes
    }
}

protocol ProcessProvider: Sendable {
    func getRunningProcesses() throws -> [AppProcess]
}

// MARK: - Heat Engine

struct HeatContributor: Identifiable, Equatable, Sendable {
    let process: AppProcess
    let score: Int // 0 to 100
    let explanation: String
    
    var id: pid_t { process.id }
}

protocol HeatEngine: Sendable {
    func calculateHeat(for processes: [AppProcess]) -> [HeatContributor]
}

// MARK: - Diagnostics

enum IssueSeverity: Comparable, Sendable {
    case info
    case warning
    case critical
}

struct DiagnosticIssue: Identifiable, Equatable, Sendable {
    let id = UUID()
    let severity: IssueSeverity
    let title: String
    let description: String
    let recommendation: String
}

struct SystemDiagnostic: Equatable, Sendable {
    let score: Int // 0 to 100
    let issues: [DiagnosticIssue]
}

protocol DiagnosticsEngine: Sendable {
    func runDiagnostics(
        cpu: Double,
        memory: MemoryMetrics,
        disk: DiskMetrics,
        battery: BatteryMetrics,
        heatContributors: [HeatContributor]
    ) -> SystemDiagnostic
}



