//
//  ShortTermMemoryBandRow.swift
//  MemoryEcho
//
//  One full-bleed colored band: white glyph + white title over the
//  effort×staleness gradient. No chrome, no checkbox, no separators.
//
//  Color is evaluated `asOf` a passed-in instant, so the band warms and deepens
//  on its own as the memory ages; a chronically-ignored memory also shows a
//  pulsing nudge badge.
//

import MemoryEchoCore
import SwiftUI

struct ShortTermMemoryBandRow: View {
    let memory: ShortTermMemory
    /// The instant to evaluate staleness against. The Today list feeds it a
    /// value that refreshes on scene-activation; previews/defaults use now.
    var now: Date = .now
    /// When provided, the title renders as an inline editable field instead of
    /// static text, so the band itself is the capture surface. The capture
    /// sheet passes its title binding + focus here.
    var titleEditing: BandTextEditing?

    private var daysRemaining: Int {
        memory.daysRemaining(asOf: now)
    }

    private var nudging: Bool {
        memory.needsNudge(asOf: now)
    }

    var body: some View {
        HStack(spacing: 18) {
            Image(systemName: memory.glyph)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 28)
                .shadow(color: .black.opacity(0.18), radius: 1, y: 1)

            BandTitle(text: memory.title, size: 22, compactSize: 18, weight: .bold, editing: titleEditing)

            if nudging {
                Image(systemName: "exclamationmark.circle.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white)
                    .symbolEffect(.pulse)
                    .shadow(color: .black.opacity(0.2), radius: 1, y: 1)
            }
        }
        .padding(.horizontal, 26)
        .frame(maxWidth: .infinity, minHeight: Tuning.bandMinHeight, alignment: .leading)
        .background {
            ShortTermPalette.gradient(effort: memory.effort, daysRemaining: daysRemaining)
                .overlay(BandDepthOverlay())
        }
    }
}
