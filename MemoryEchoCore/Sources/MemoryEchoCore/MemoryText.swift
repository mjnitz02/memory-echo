//
//  MemoryText.swift
//  MemoryEchoCore
//
//  The length rule for typed memories. Only typing and pasting are limited:
//  a spoken capture is saved whole, because cutting off words you can't see
//  being cut would lose the thought.
//

import Foundation

public enum MemoryText {
    /// Text as a capture field should hold it: one paragraph, never longer than
    /// the limit. Line breaks (from a paste) become spaces.
    public static func limited(_ text: String) -> String {
        let flattened = text.split(whereSeparator: \.isNewline).joined(separator: " ")
        return String(flattened.prefix(Tuning.memoryTextLimit))
    }

    /// Characters left to type, or nil while there's still plenty of room and a
    /// countdown would only be noise.
    public static func countdown(for text: String) -> Int? {
        let remaining = max(0, Tuning.memoryTextLimit - text.count)
        return remaining <= Tuning.memoryTextCountdownStart ? remaining : nil
    }
}
