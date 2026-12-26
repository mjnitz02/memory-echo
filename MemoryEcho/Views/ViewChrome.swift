//
//  ViewChrome.swift
//  MemoryEcho
//
//  The look every screen shares, in one place: the dark list styling the
//  settings screens use, the band list the two memory screens use, the round
//  "+" capture button, and the empty states. Kept here so a styling change is
//  one edit rather than six, and so no screen quietly drifts from the others.
//

import MemoryEchoCore
import SwiftUI

// MARK: - Shared constants

enum Chrome {
    /// Fill behind a row on the dark grouped lists.
    static let rowBackground = Color.white.opacity(0.06)
}

// MARK: - List styling

extension View {
    /// The dark inset-grouped list every settings screen uses.
    func settingsList(title: String) -> some View {
        listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Color.black.ignoresSafeArea())
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
    }

    /// The chrome-free, full-bleed band list the two memory screens use: no
    /// separators, no insets, black behind every row.
    func bandList() -> some View {
        listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(Color.black)
            .environment(\.defaultMinListRowHeight, Tuning.bandMinHeight)
    }

    /// The per-row half of `bandList()` — applied to each band.
    func bandRow() -> some View {
        listRowInsets(EdgeInsets())
            .listRowSeparator(.hidden)
            .listRowBackground(Color.black)
    }
}

// MARK: - Section text

/// A settings section header.
struct SectionHeader: View {
    let text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        Text(text)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(.white.opacity(0.5))
    }
}

/// A settings section footer — the explanatory small print.
struct SectionFooter: View {
    let text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        Text(text)
            .font(.system(size: 12))
            .foregroundStyle(.white.opacity(0.4))
    }
}

// MARK: - Capture button

/// The round white "+" both memory screens float bottom-right. Capture is the
/// #1 surface, so it looks and sits identically on each.
struct CaptureAddButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(.black)
                .frame(width: 60, height: 60)
                .background(Circle().fill(.white))
                .shadow(color: .black.opacity(0.4), radius: 8, y: 4)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Empty state

/// The quiet "nothing here" state for a memory screen.
struct ScreenEmptyState: View {
    let symbol: String
    let headline: String
    let hint: String

    var body: some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: symbol)
                .font(.system(size: 40, weight: .light))
                .foregroundStyle(.white.opacity(0.3))
            Text(headline)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(.white.opacity(0.5))
            Text(hint)
                .font(.system(size: 14))
                .foregroundStyle(.white.opacity(0.3))
                .multilineTextAlignment(.center)
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 24)
    }
}

// MARK: - Inline band editing

/// Everything a band needs to host a capture field inline, so the add sheets
/// preview through the exact row the list renders. Shared by both band types.
struct BandTextEditing {
    var text: Binding<String>
    var focus: FocusState<Bool>.Binding
    var placeholder: String
    var onSubmit: () -> Void
}

/// A band's title, in one of two sizes: full size when it fits on one line,
/// otherwise a smaller size that wraps. Two fixed sizes rather than a sliding
/// scale, so a list of bands stays even. Editable when `editing` is set, and
/// styled identically either way so the capture preview matches the real row.
struct BandTitle: View {
    let text: String
    let size: CGFloat
    let compactSize: CGFloat
    let weight: Font.Weight
    var editing: BandTextEditing?

    @State private var fieldWidth: CGFloat = 0
    @State private var fullSizeTextWidth: CGFloat = 0

    var body: some View {
        Group {
            if let editing {
                field(editing)
            } else {
                ViewThatFits(in: .horizontal) {
                    Text(text).font(font(size)).lineLimit(1)
                    Text(text).font(font(compactSize))
                }
            }
        }
        .foregroundStyle(.white)
        .shadow(color: .black.opacity(0.16), radius: 2, y: 1)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 12)
    }

    /// `ViewThatFits` would swap in a different field at the size change and
    /// drop the keyboard, so the field stays put and only its font changes,
    /// based on a hidden full-size copy of the text.
    private func field(_ editing: BandTextEditing) -> some View {
        let overflows = fieldWidth > 0 && fullSizeTextWidth > fieldWidth
        return TextField(editing.placeholder, text: editing.text, axis: .vertical)
            .focused(editing.focus)
            .submitLabel(.done)
            .onSubmit { editing.onSubmit() }
            .font(font(overflows ? compactSize : size))
            .tint(.white)
            .onChange(of: editing.text.wrappedValue) { old, new in
                let limited = MemoryText.limited(new)
                if limited != new { editing.text.wrappedValue = limited }
                // A wrapping field turns the Done key into a line break.
                if new == old + "\n" { editing.onSubmit() }
            }
            .onGeometryChange(for: CGFloat.self, of: \.size.width) { fieldWidth = $0 }
            .background(alignment: .leading) {
                Text(editing.text.wrappedValue)
                    .font(font(size))
                    .lineLimit(1)
                    .fixedSize()
                    .onGeometryChange(for: CGFloat.self, of: \.size.width) { fullSizeTextWidth = $0 }
                    .hidden()
            }
    }

    private func font(_ size: CGFloat) -> Font {
        .system(size: size, weight: weight)
    }
}

/// Characters left, tucked in a capture band's corner as the limit gets close.
struct BandCountdown: View {
    let text: String

    var body: some View {
        if let remaining = MemoryText.countdown(for: text) {
            Text("\(remaining)")
                .font(.system(size: 13, weight: .bold).monospacedDigit())
                .foregroundStyle(.white.opacity(0.85))
                .padding(.trailing, 14)
                .padding(.bottom, 6)
                .accessibilityLabel("\(remaining) characters left")
        }
    }
}

/// The subtle leading-edge darkening that gives every band its depth.
struct BandDepthOverlay: View {
    var body: some View {
        LinearGradient(
            colors: [.black.opacity(0.14), .clear],
            startPoint: .leading,
            endPoint: .init(x: 0.6, y: 0.5)
        )
    }
}
