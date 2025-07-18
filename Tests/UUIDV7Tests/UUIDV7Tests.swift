//
//  Copyright © nthState Ltd. 2024. All rights reserved.
//

@testable import UUIDV7
import XCTest

final class UUIDv7GeneratorTests: XCTestCase {
    func testGeneratedUUIDv7IsValidFormat() {
        let generatedUUID = UUID.uuidV7String()

        print("UUID: \(generatedUUID)")

        let uuidPattern = "^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$"
        let regex = try? NSRegularExpression(pattern: uuidPattern, options: [])

        let matchRange = NSRange(location: 0, length: generatedUUID.count)
        let matchCount = regex?.numberOfMatches(in: generatedUUID, options: [], range: matchRange)

        XCTAssertEqual(matchCount, 1, "Generated UUIDv7 should match the expected format")
    }

    func testGeneratedUUIDv7IsDifferentEachTime() {
        let firstUUID = UUID.uuidV7String()
        let secondUUID = UUID.uuidV7String()

        print("UUID:1 \(firstUUID)")
        print("UUID:2 \(secondUUID)")

        XCTAssertNotEqual(firstUUID, secondUUID, "Generated UUIDv7 should be different each time")
    }

    func testGeneratedUUIDv7IsLexicallyTimeSortable() {
        let earlierUUID = UUID.uuidV7String()
        Thread.sleep(forTimeInterval: 0.05) // Wait for a few milliseconds
        let laterUUID = UUID.uuidV7String()

        print("UUID:1 \(earlierUUID)")
        print("UUID:2 \(laterUUID)")

        // Directly compare the string representations
        XCTAssertLessThan(earlierUUID, laterUUID, "UUIDv7s should be lexically time-sortable")
    }

    func testWithoutHyphensProduces32HexChars() {
        let compactUUID = UUID.uuidV7String(withHyphens: false)
        XCTAssertEqual(compactUUID.count, 32, "No-hyphens form should be 32 characters")
        XCTAssertTrue(compactUUID.range(of: "^[0-9a-f]{32}$", options: .regularExpression) != nil,
                      "No-hyphens UUID should be lowercase hex only")
    }

    func testVersionNibbleIsSeven() {
        let uuidString = UUID.uuidV7String()

        // Version nibble is char 14 (0-based)
        let nibbleIndex = uuidString.index(uuidString.startIndex, offsetBy: 14)
        XCTAssertEqual(uuidString[nibbleIndex], "7", "Version nibble must be ‘7’")
    }

    func testVariantNibbleIsRFC4122() {
        let uuidString = UUID.uuidV7String()

        // Variant nibble is char 19
        let variantIndex = uuidString.index(uuidString.startIndex, offsetBy: 19)

        let variantChar = uuidString[variantIndex]
        XCTAssertTrue(["8", "9", "a", "b"].contains(variantChar),
                      "Variant nibble must be one of 8,9,a,b")
    }

    func testTimestampIsCurrentWithinTolerance() {
        let currentMilliseconds = UInt64(Date().timeIntervalSince1970 * 1_000)
        let uuidString = UUID.uuidV7String()

        // 1) Remove hyphens, then grab the first 12 hex chars (6 bytes)
        let hexOnlyString = uuidString.replacingOccurrences(of: "-", with: "")
        let timestampHex = String(hexOnlyString.prefix(12))

        // 2) Decode into Data
        var timestampBytes = Data()
        var currentIndex = timestampHex.startIndex
        while currentIndex < timestampHex.endIndex {
            let nextIndex = timestampHex.index(currentIndex, offsetBy: 2)
            let hexChunk = timestampHex[currentIndex..<nextIndex]
            guard let byteValue = UInt8(hexChunk, radix: 16) else {
                XCTFail("Invalid hex chunk: \(hexChunk)")
                return
            }
            timestampBytes.append(byteValue)
            currentIndex = nextIndex
        }

        // 3) Reconstruct full 8-byte big-endian timestamp
        let fullTimestampData = Data([0, 0]) + timestampBytes
        let extractedTimestamp = fullTimestampData.withUnsafeBytes { $0.load(as: UInt64.self) }.bigEndian

        // 4) Check it's within tolerance
        let timeDelta = currentMilliseconds > extractedTimestamp
            ? currentMilliseconds - extractedTimestamp
            : extractedTimestamp - currentMilliseconds
        XCTAssertLessThan(timeDelta, 100, "Timestamp should be within 100 ms of now")
    }

    func testBatchUniquenessSmallSample() {
        let sampleCount = 200
        let uuidSet = (0..<sampleCount).map { _ in UUID.uuidV7String() }
        let uniqueSet = Set(uuidSet)
        XCTAssertEqual(uniqueSet.count, sampleCount, "No collisions in \(sampleCount) samples")
    }

    func testDeterministicUUIDv7ForFixedDate() {
        // Given a known timestamp
        let fixedDate = Date(timeIntervalSince1970: 1_600_000_000) // Sep 13, 2020 @ 12:26:40 UTC
        let uuidString = UUID.uuidV7String(at: fixedDate)

        // Drop hyphens and decode first 12 hex chars back to milliseconds
        let hexString = uuidString.replacingOccurrences(of: "-", with: "").prefix(12)
        var decodedBytes = Data()
        var byteIndex = hexString.startIndex
        while byteIndex < hexString.endIndex {
            let nextByteIndex = hexString.index(byteIndex, offsetBy: 2)
            let slice = hexString[byteIndex..<nextByteIndex]
            decodedBytes.append(UInt8(slice, radix: 16)!)
            byteIndex = nextByteIndex
        }

        // Pad to 8 bytes and read big-endian
        let paddedData = Data([0, 0]) + decodedBytes
        let reconstructedTimestamp = paddedData.withUnsafeBytes { $0.load(as: UInt64.self) }.bigEndian

        XCTAssertEqual(
            reconstructedTimestamp,
            UInt64(fixedDate.timeIntervalSince1970 * 1_000),
            "UUIDv7 timestamp should match the injected date exactly"
        )
    }
}
