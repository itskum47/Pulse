import Foundation

final class MemoryProviderImpl: MemoryProvider {
    func getMemoryUsage() throws -> MemoryMetrics {
        var vmStats = vm_statistics64()
        var size = mach_msg_type_number_t(MemoryLayout<vm_statistics64_data_t>.size / MemoryLayout<integer_t>.size)
        
        let result = withUnsafeMutablePointer(to: &vmStats) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(size)) {
                host_statistics64(mach_host_self(), HOST_VM_INFO64, $0, &size)
            }
        }
        
        guard result == KERN_SUCCESS else {
            throw SystemAccessError.memoryReadFailed
        }
        
        var pageSize: vm_size_t = 0
        host_page_size(mach_host_self(), &pageSize)
        
        let active = UInt64(vmStats.active_count) * UInt64(pageSize)
        let wired = UInt64(vmStats.wire_count) * UInt64(pageSize)
        let compressed = UInt64(vmStats.compressor_page_count) * UInt64(pageSize)
        let free = UInt64(vmStats.free_count) * UInt64(pageSize)
        
        let total = ProcessInfo.processInfo.physicalMemory
        
        return MemoryMetrics(active: active, wired: wired, compressed: compressed, free: free, total: total)
    }
}
