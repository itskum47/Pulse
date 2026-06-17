import Foundation

final class CPUProviderImpl: CPUProvider {
    func getCPUUsage() throws -> Double {
        var cpuInfo: processor_info_array_t!
        var numCPUInfo: mach_msg_type_number_t = 0
        var numCPUs: natural_t = 0
        var mibKeys: [Int32] = [ CTL_HW, HW_NCPU ]
        
        var sizeOfNumCPUs = MemoryLayout<natural_t>.size
        var result = mibKeys.withUnsafeMutableBufferPointer { ptr in
            sysctl(ptr.baseAddress, 2, &numCPUs, &sizeOfNumCPUs, nil, 0)
        }
        
        guard result == 0 else {
            throw SystemAccessError.cpuReadFailed
        }
        
        result = host_processor_info(mach_host_self(), PROCESSOR_CPU_LOAD_INFO, &numCPUs, &cpuInfo, &numCPUInfo)
        
        guard result == KERN_SUCCESS else {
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
            let user = Double(cpuInfo[Int(index + CPU_STATE_USER)])
            let system = Double(cpuInfo[Int(index + CPU_STATE_SYSTEM)])
            let nice = Double(cpuInfo[Int(index + CPU_STATE_NICE)])
            let idle = Double(cpuInfo[Int(index + CPU_STATE_IDLE)])
            
            inUse += user + system + nice
            total += user + system + nice + idle
        }
        
        return (inUse / total) * 100.0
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
