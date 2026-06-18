import Foundation

final class CPUProviderImpl: CPUProvider, @unchecked Sendable {
    
    // Protected mutable state — requires lock because this class crosses actor boundaries
    private let lock = NSLock()
    private var prevInUse: Double = 0
    private var prevTotal: Double = 0
    private var hasFirstSample: Bool = false
    
    func getCPUUsage() throws -> Double {
        var cpuInfo: processor_info_array_t!
        var numCPUInfo: mach_msg_type_number_t = 0
        var numCPUs: natural_t = 0
        
        let result = host_processor_info(
            mach_host_self(),
            PROCESSOR_CPU_LOAD_INFO,
            &numCPUs,
            &cpuInfo,
            &numCPUInfo
        )
        
        guard result == KERN_SUCCESS, cpuInfo != nil else {
            throw SystemAccessError.cpuReadFailed
        }
        
        defer {
            let vmSize = vm_size_t(numCPUInfo) * vm_size_t(MemoryLayout<integer_t>.size)
            vm_deallocate(mach_task_self_, vm_address_t(bitPattern: cpuInfo), vmSize)
        }
        
        var inUse: Double = 0
        var total: Double = 0
        
        for i in 0..<Int(numCPUs) {
            let index = Int32(i) * CPU_STATE_MAX
            let user   = Double(cpuInfo[Int(index + CPU_STATE_USER)])
            let system = Double(cpuInfo[Int(index + CPU_STATE_SYSTEM)])
            let nice   = Double(cpuInfo[Int(index + CPU_STATE_NICE)])
            let idle   = Double(cpuInfo[Int(index + CPU_STATE_IDLE)])
            
            inUse += user + system + nice
            total += user + system + nice + idle
        }
        
        // Capture current cumulative totals
        lock.lock()
        let localPrevInUse  = prevInUse
        let localPrevTotal  = prevTotal
        let localHasFirst   = hasFirstSample
        
        // Store new baseline immediately (before unlock to avoid double-lock)
        prevInUse      = inUse
        prevTotal      = total
        hasFirstSample = true
        lock.unlock()
        
        // First call — store baseline, return 0 (no delta yet)
        guard localHasFirst else {
            return 0.0
        }
        
        let deltaInUse = inUse - localPrevInUse
        let deltaTotal = total - localPrevTotal
        
        guard deltaTotal > 0 else {
            return 0.0
        }
        
        let usage = (deltaInUse / deltaTotal) * 100.0
        return max(0.0, min(usage, 100.0))
    }
}

enum SystemAccessError: Error {
    case cpuReadFailed
    case memoryReadFailed
    case diskReadFailed
    case batteryReadFailed
    case thermalReadFailed
    case networkReadFailed
}
