//
//  Copyright © nthState Ltd. 2024. All rights reserved.
//

@testable import UUIDV7
import XCTest

final class UUIDv7GeneratorTests: XCTestCase {
    
    func testGeneratedUUIDv7IsValidFormat() {
        let uuid = UUID.uuidV7String()
        
        print("UUID: \(uuid)")
        
        let uuidPattern = "^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$"
        let regex = try? NSRegularExpression(pattern: uuidPattern, options: [])
        
        let range = NSRange(location: 0, length: uuid.count)
        let matches = regex?.numberOfMatches(in: uuid, options: [], range: range)
        
        XCTAssertEqual(matches, 1, "Generated UUIDv7 should match the expected format")
    }
    
    func testGeneratedUUIDv7IsDifferentEachTime() {
        let uuid1 = UUID.uuidV7String()
        let uuid2 = UUID.uuidV7String()
        
        print("UUID:1 \(uuid1)")
        print("UUID:2 \(uuid2)")
        
        XCTAssertNotEqual(uuid1, uuid2, "Generated UUIDv7 should be different each time")
    }
    
    func testGeneratedUUIDv7IsLexicallyTimeSortable() {
        let uuid1 = UUID.uuidV7String()
        Thread.sleep(forTimeInterval: 0.05) // Wait for a few milliseconds
        let uuid2 = UUID.uuidV7String()
        
        print("UUID:1 \(uuid1)")
        print("UUID:2 \(uuid2)")
        
        // Directly compare the string representations
        XCTAssertLessThan(uuid1, uuid2, "UUIDv7s should be lexically time-sortable")
    }
    
    func testWithoutHyphensProduces32HexChars() {
        let uuid = UUID.uuidV7String(withHyphens: false)
        XCTAssertEqual(uuid.count, 32, "No-hyphens form should be 32 characters")
        XCTAssertTrue(uuid.range(of: "^[0-9a-f]{32}$", options: .regularExpression) != nil,
                      "No-hyphens UUID should be lowercase hex only")
    }
    
    func testVersionNibbleIsSeven() {
        let uuid = UUID.uuidV7String()
        
        // Version nibble is char 14 (0-based)
        let idx = uuid.index(uuid.startIndex, offsetBy: 14)
        XCTAssertEqual(uuid[idx], "7", "Version nibble must be ‘7’")
    }
    
    func testVariantNibbleIsRFC4122() {
        let uuid = UUID.uuidV7String()
        
        // Variant nibble is char 19
        let idx = uuid.index(uuid.startIndex, offsetBy: 19)
        
        let c = uuid[idx]
        XCTAssertTrue(["8","9","a","b"].contains(c),
                      "Variant nibble must be one of 8,9,a,b")
    }
    
    func testTimestampIsCurrentWithinTolerance() {
        let nowMS = UInt64(Date().timeIntervalSince1970 * 1_000)
        let uuid = UUID.uuidV7String()
        
        // 1) Remove hyphens, then grab the first 12 hex chars (6 bytes)
        let hexOnly = uuid.replacingOccurrences(of: "-", with: "")
        let prefix12 = String(hexOnly.prefix(12))
        
        // 2) Decode into Data
        var bytes = Data()
        var i = prefix12.startIndex
        while i < prefix12.endIndex {
            let j = prefix12.index(i, offsetBy: 2)
            let chunk = prefix12[i..<j]
            guard let b = UInt8(chunk, radix: 16) else {
                XCTFail("Invalid hex chunk: \(chunk)")
                return
            }
            bytes.append(b)
            i = j
        }
        
        // 3) Reconstruct full 8-byte big-endian timestamp
        let full = Data([0,0]) + bytes
        let tsFromUUID = full.withUnsafeBytes { $0.load(as: UInt64.self) }.bigEndian
        
        // 4) Check it’s within tolerance
        let delta = nowMS > tsFromUUID ? nowMS - tsFromUUID : tsFromUUID - nowMS
        XCTAssertLessThan(delta, 100, "Timestamp should be within 100 ms of now")
    }
    
    func testBatchUniquenessSmallSample() {
        let n = 200
        let uuids = (0..<n).map { _ in UUID.uuidV7String() }
        let unique = Set(uuids)
        XCTAssertEqual(unique.count, n, "No collisions in \(n) samples")
    }
    
    func testDeterministicUUIDv7ForFixedDate() {
        // Given a known timestamp
        let fixed = Date(timeIntervalSince1970: 1_600_000_000) // Sep 13, 2020 @ 12:26:40 UTC
        let uuid = UUID.uuidV7String(at: fixed)
        
        // Drop hyphens and decode first 12 hex chars back to milliseconds
        let hex = uuid.replacingOccurrences(of: "-", with: "").prefix(12)
        var bytes = Data()
        var idx = hex.startIndex
        while idx < hex.endIndex {
            let next = hex.index(idx, offsetBy: 2)
            let slice = hex[idx..<next]
            bytes.append(UInt8(slice, radix: 16)!)
            idx = next
        }
        
        // Pad to 8 bytes and read big-endian
        let full = Data([0,0]) + bytes
        let ts = full.withUnsafeBytes { $0.load(as: UInt64.self) }.bigEndian
        
        XCTAssertEqual(ts, UInt64(fixed.timeIntervalSince1970 * 1_000),
                       "UUIDv7 timestamp should match the injected date exactly")
    }
}
