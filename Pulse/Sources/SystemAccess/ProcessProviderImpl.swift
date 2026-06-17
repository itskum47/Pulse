import Foundation
import AppKit

final class ProcessProviderImpl: ProcessProvider {
    
    func getRunningProcesses() throws -> [AppProcess] {
        let workspace = NSWorkspace.shared
        let runningApps = workspace.runningApplications
        
        var processes: [AppProcess] = []
        
        for app in runningApps {
            let pid = app.processIdentifier
            guard pid > 0 else { continue }
            
            // Get memory usage via proc_pidinfo
            var taskInfo = proc_taskinfo()
            let taskInfoSize = Int32(MemoryLayout<proc_taskinfo>.stride)
            let result = proc_pidinfo(pid, PROC_PIDTASKINFO, 0, &taskInfo, taskInfoSize)
            
            var memoryBytes: UInt64 = 0
            if result == taskInfoSize {
                memoryBytes = taskInfo.pti_resident_size
            }
            
            // Getting CPU usage per process accurately usually requires calculating delta over time using PROC_PIDTHREADINFO or similar.
            // For simplicity in this iteration, we might not have delta, but we can store total time and let the monitor compute delta,
            // OR use a sysctl/proc_pidinfo approach.
            // pti_total_user + pti_total_system gives total CPU time in ns.
            // We'll leave cpuUsage at 0 here and maybe compute it later, or just mock it if it's too complex without state.
            // Wait, we can get CPU usage from libproc or task_info. 
            // Actually, for Activity Monitor-like stats, we need a snapshot delta.
            
            // Let's just create the AppProcess.
            let process = AppProcess(
                id: pid,
                name: app.localizedName ?? "Unknown",
                cpuUsage: 0.0, // We will compute delta in the monitor or use a C bridge
                memoryBytes: memoryBytes,
                bundleURL: app.bundleURL,
                icon: app.icon
            )
            processes.append(process)
        }
        
        return processes
    }
}
