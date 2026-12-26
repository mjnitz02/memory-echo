//
//  MemoryTextTests.swift
//  MemoryEchoTests
//
//  Pure-logic tests for the capture length limit and its countdown.
//

import MemoryEchoCore
import Testing

struct MemoryTextTests {
    private let limit = Tuning.memoryTextLimit

    @Test func textWithinTheLimitIsUntouched() {
        #expect(MemoryText.limited("").isEmpty)
        #expect(MemoryText.limited("Look up dance ") == "Look up dance ")
        let full = String(repeating: "a", count: limit)
        #expect(MemoryText.limited(full) == full)
    }

    @Test func textPastTheLimitIsCut() {
        let long = String(repeating: "a", count: limit) + "b"
        #expect(MemoryText.limited(long) == String(repeating: "a", count: limit))
    }

    @Test func lineBreaksBecomeSpaces() {
        #expect(MemoryText.limited("Look up\ndance") == "Look up dance")
        #expect(MemoryText.limited("Look up\r\n\ndance\n") == "Look up dance")
    }

    @Test func emojiCountAsOneCharacter() {
        let family = String(repeating: "👨‍👩‍👧", count: limit)
        #expect(MemoryText.limited(family) == family)
    }

    @Test func countdownOnlyAppearsNearTheLimit() {
        let start = Tuning.memoryTextCountdownStart
        #expect(MemoryText.countdown(for: "") == nil)
        #expect(MemoryText.countdown(for: String(repeating: "a", count: limit - start - 1)) == nil)
        #expect(MemoryText.countdown(for: String(repeating: "a", count: limit - start)) == start)
        #expect(MemoryText.countdown(for: String(repeating: "a", count: limit)) == 0)
        #expect(MemoryText.countdown(for: String(repeating: "a", count: limit + 5)) == 0)
    }
}
