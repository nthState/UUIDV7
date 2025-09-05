//
//  Copyright © nthState Ltd. 2024. All rights reserved.
//

import Foundation
import Testing
import UUIDV7

@Suite
struct UUIDv7GeneratorTests {
  @Test
  func generatedUUIDv7IsValidFormat() {
    let uuid = UUID.uuidV7String()

    print("UUID: \(uuid)")

    let uuidPattern = "^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$"
    let regex = try? NSRegularExpression(pattern: uuidPattern, options: [])

    let range = NSRange(location: 0, length: uuid.count)
    let matches = regex?.numberOfMatches(in: uuid, options: [], range: range)

    #expect(matches == 1, "Generated UUIDv7 should match the expected format")
  }

  @Test
  func generatedUUIDv7IsDifferentEachTime() {
    let uuid1 = UUID.uuidV7String()
    let uuid2 = UUID.uuidV7String()

    print("UUID:1 \(uuid1)")
    print("UUID:2 \(uuid2)")

    #expect(uuid1 != uuid2, "Generated UUIDv7 should be different each time")
  }

  @Test
  func generatedUUIDv7IsLexicallyTimeSortable() async throws {
    let uuid1 = UUID.uuidV7String()
    try await Task.sleep(nanoseconds: 5)  // Wait for a few milliseconds
    let uuid2 = UUID.uuidV7String()

    print("UUID:1 \(uuid1)")
    print("UUID:2 \(uuid2)")

    // Directly compare the string representations
    #expect(uuid1 < uuid2, "UUIDv7s should be lexically time-sortable")
  }
}
