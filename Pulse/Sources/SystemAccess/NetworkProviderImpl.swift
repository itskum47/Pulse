import Foundation

final class NetworkProviderImpl: NetworkProvider {
    func getNetworkUsage() throws -> NetworkMetrics {
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0 else {
            throw SystemAccessError.networkReadFailed
        }
        
        defer {
            freeifaddrs(ifaddr)
        }
        
        var bytesReceived: UInt64 = 0
        var bytesSent: UInt64 = 0
        
        var ptr = ifaddr
        while let interface = ptr {
            let flags = Int32(interface.pointee.ifa_flags)
            let isUp = (flags & IFF_UP) == IFF_UP
            let isLoopback = (flags & IFF_LOOPBACK) == IFF_LOOPBACK
            
            if isUp && !isLoopback {
                let name = String(cString: interface.pointee.ifa_name)
                // Look for interfaces like en0 (Wi-Fi) or en1 (Ethernet)
                if name.hasPrefix("en") {
                    if let data = interface.pointee.ifa_data {
                        let networkData = data.assumingMemoryBound(to: if_data.self).pointee
                        bytesReceived += UInt64(networkData.ifi_ibytes)
                        bytesSent += UInt64(networkData.ifi_obytes)
                    }
                }
            }
            ptr = interface.pointee.ifa_next
        }
        // Log disabled
        return NetworkMetrics(bytesReceived: bytesReceived, bytesSent: bytesSent)
    }
}


