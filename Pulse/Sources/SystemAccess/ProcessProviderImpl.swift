import Foundation
import AppKit

final class ProcessProviderImpl: ProcessProvider, @unchecked Sendable {
    
    // CPU Time Cache
    private var cpuTimeCache: [pid_t: (userTime: UInt64, systemTime: UInt64, timestamp: TimeInterval)] = [:]
    private let cacheLock = NSLock()
    
    // Mach timebase cache for converting absolute time to nanoseconds
    private let timebaseRatio: Double = {
        var info = mach_timebase_info(numer: 0, denom: 0)
        mach_timebase_info(&info)
        return Double(info.numer) / Double(info.denom)
    }()
    
    private func calculateCPUUsage(for pid: pid_t, userTime: UInt64, systemTime: UInt64) -> Double {
        let now = Date().timeIntervalSince1970
        
        cacheLock.lock()
        defer { cacheLock.unlock() }
        
        guard let cached = cpuTimeCache[pid] else {
            // First observation of this process
            cpuTimeCache[pid] = (userTime, systemTime, now)
            return 0.0
        }
        
        let userDelta = userTime > cached.userTime ? userTime - cached.userTime : 0
        let systemDelta = systemTime > cached.systemTime ? systemTime - cached.systemTime : 0
        let timeDelta = now - cached.timestamp
        
        guard timeDelta > 0 else { return 0.0 }
        
        // Convert Mach absolute ticks to nanoseconds, then to seconds
        let totalCPUNanoseconds = Double(userDelta + systemDelta) * timebaseRatio
        let totalCPUSeconds = totalCPUNanoseconds / 1_000_000_000.0
        
        // Do not divide by cpuCount. Activity Monitor scales up to (100 * cores)%
        let cpuUsage = (totalCPUSeconds / timeDelta) * 100.0
        let clamped = max(0.0, cpuUsage) // Do not clamp at 100.0 for multi-core processors
        
        cpuTimeCache[pid] = (userTime, systemTime, now)
        return clamped
    }
    
    func getRunningProcesses() throws -> [AppProcess] {
        let workspace = NSWorkspace.shared
        let runningApps = workspace.runningApplications
        
        var processes: [AppProcess] = []
        var currentPids: Set<pid_t> = []
        
        for app in runningApps {
            let pid = app.processIdentifier
            guard pid > 0 else { continue }
            currentPids.insert(pid)
            
            // Get memory and CPU usage via proc_pidinfo
            var taskInfo = proc_taskinfo()
            let taskInfoSize = Int32(MemoryLayout<proc_taskinfo>.stride)
            let result = proc_pidinfo(pid, PROC_PIDTASKINFO, 0, &taskInfo, taskInfoSize)
            
            var memoryBytes: UInt64 = 0
            var computedCpuUsage: Double = 0.0
            
            if result == taskInfoSize {
                memoryBytes = taskInfo.pti_resident_size
                computedCpuUsage = calculateCPUUsage(
                    for: pid,
                    userTime: taskInfo.pti_total_user,
                    systemTime: taskInfo.pti_total_system
                )
            }
            
            let process = AppProcess(
                id: pid,
                name: app.localizedName ?? "Unknown",
                cpuUsage: computedCpuUsage,
                memoryBytes: memoryBytes,
                bundleURL: app.bundleURL,
                icon: app.icon
            )
            processes.append(process)
        }
        
        // Prune terminated processes
        cacheLock.lock()
        cpuTimeCache.keys.filter { !currentPids.contains($0) }.forEach { cpuTimeCache.removeValue(forKey: $0) }
        cacheLock.unlock()
        
        return processes
    }
}
