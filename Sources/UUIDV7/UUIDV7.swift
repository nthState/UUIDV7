//
//  Copyright © nthState Ltd. 2024. All rights reserved.
//

import Foundation

public extension UUID {
    /// Generate a raw UUIDv7 value at a given date
    @inlinable
    static func uuidV7(at date: Date = .init()) -> UUID {
        // Big-endian millisecond timestamp
        let unixMS = UInt64(date.timeIntervalSince1970 * 1_000).bigEndian
        
        // Allocate 16 bytes up front
        var raw = Data(count: 16)
        raw.withUnsafeMutableBytes { ptr in
            let bytes = ptr.bindMemory(to: UInt8.self)
            
            // Timestamp bytes (take last 6 of the 8)
            withUnsafeBytes(of: unixMS) { tsPtr in
                let ts = tsPtr.bindMemory(to: UInt8.self)
                for i in 0..<6 {
                    bytes[i] = ts[i + 2]
                }
            }
            
            // Fill the rest with randomness
            for i in 6..<16 {
                bytes[i] = UInt8.random(in: 0...255)
            }
            
            // Set version (7) & RFC-4122 variant
            bytes[6] = (bytes[6] & 0x0F) | 0x70
            bytes[8] = (bytes[8] & 0x3F) | 0x80
        }
        
        precondition(raw.count == 16, "UUID must be exactly 16 bytes")
        
        return raw.withUnsafeBytes {
            UUID(uuid: $0.load(as: uuid_t.self))
        }
    }
    
    /// Generate a UUIDv7 string (lowercased, togglable hyphens) at a given date
    @inlinable
    static func uuidV7String(at date: Date = .init(), withHyphens: Bool = true) -> String {
        let uuid = uuidV7(at: date)
        let string = uuid.uuidString.lowercased()
        return withHyphens ? string : string.replacingOccurrences(of: "-", with: "")
    }
}
