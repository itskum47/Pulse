import Foundation

final class DiskProviderImpl: DiskProvider {
    func getDiskUsage() throws -> DiskMetrics {
        var stat = statvfs()
        let result = statvfs("/", &stat)
        
        guard result == 0 else {
            throw SystemAccessError.diskReadFailed
        }
        
        let total = UInt64(stat.f_blocks) * UInt64(stat.f_frsize)
        let free = UInt64(stat.f_bavail) * UInt64(stat.f_frsize)
        let used = total - free
        
        return DiskMetrics(used: used, free: free, total: total)
    }
}
