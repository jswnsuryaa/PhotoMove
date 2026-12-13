import Darwin
import Foundation

public enum DeviceNetwork {
    /// Returns the Mac's most useful local IPv4 address, preferring Wi-Fi.
    public static func localIPv4Address() -> String? {
        var interfacePointer: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&interfacePointer) == 0, let first = interfacePointer else {
            return nil
        }
        defer { freeifaddrs(interfacePointer) }

        var candidates: [(name: String, address: String)] = []
        var cursor: UnsafeMutablePointer<ifaddrs>? = first

        while let pointer = cursor {
            defer { cursor = pointer.pointee.ifa_next }

            guard let addressPointer = pointer.pointee.ifa_addr else { continue }
            let address = addressPointer.pointee
            guard Int32(address.sa_family) == AF_INET else { continue }

            let flags = pointer.pointee.ifa_flags
            guard flags & UInt32(IFF_UP) != 0, flags & UInt32(IFF_LOOPBACK) == 0 else {
                continue
            }

            var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
            let result = getnameinfo(
                addressPointer,
                socklen_t(addressPointer.pointee.sa_len),
                &host,
                socklen_t(host.count),
                nil,
                0,
                NI_NUMERICHOST
            )
            guard result == 0 else { continue }

            let ip = String(cString: host)
            guard !ip.isEmpty, !ip.hasPrefix("169.254.") else { continue }
            let interfaceName = String(cString: pointer.pointee.ifa_name)
            candidates.append((interfaceName, ip))
        }

        let preferredNames = ["en0", "en1", "en2", "bridge0"]
        for name in preferredNames {
            if let match = candidates.first(where: { $0.name == name }) {
                return match.address
            }
        }

        return candidates.first?.address
    }
}
