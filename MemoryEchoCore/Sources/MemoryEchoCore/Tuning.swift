//
//  Tuning.swift
//  MemoryEchoCore
//
//  Every magic number lives here — NOT in a settings screen. These are knobs
//  *we* turn in code as the app gets felt out in real use; they are never
//  exposed to the user. The sanctioned exceptions are the time-of-day effort
//  profile, the echo intervals, and the two grace/review windows, which are
//  personal inputs to the engine rather than customization.
//

import CoreGraphics
import Foundation

public enum Tuning {
    // MARK: Self-shrinking horizon buffers (days)

    public static let bufferToday = 0
    public static let bufferTomorrow = 1
    public static let bufferLaterThisWeek = 3

    /// How overdue (in negative days remaining) a memory must get before it
    /// earns the accountability nudge. Fires on the first overdue day — the
    /// moment the band turns to its warning color — so the do/reset/trash
    /// option appears exactly when the color starts escalating.
    public static let nudgeThresholdDays = -1

    // MARK: Time-of-day effort boost

    /// How strongly a memory whose effort matches the current hour's preference
    /// rises in the Today order. Subtracted from `daysRemaining` as a fractional
    /// advantage, so at < 1 it's a pure *same-day tie-break*: a matching memory
    /// rises among equally-stale ones but never leapfrogs a genuinely-staler
    /// memory. Staleness stays the spine; a truly-overdue mismatch still wins.
    public static let timeOfDayBoost = 0.5

    /// The effort preferred at each hour when the user hasn't edited the
    /// profile. See `EffortProfile`.
    public static let defaultPreferredEffort: Effort = .quick

    // MARK: Echoes

    /// The interval choices (hours) an echo can resurface on.
    public static let echoIntervalChoices = [3, 6, 12, 24, 48]
    /// Default interval for a freshly-added echo.
    public static let defaultEchoIntervalHours = 24

    // MARK: Action echoes

    /// How long (minutes) an action echo keeps trying to catch you after its
    /// daily anchor — user-set within these choices.
    public static let actionEchoGraceChoices = [30, 60, 90, 120, 180]
    /// Default grace window for a freshly-added action echo.
    public static let defaultActionEchoGraceMinutes = 120
    /// Default once-a-day fire time for a freshly-added action echo, in
    /// minutes since local midnight (20*60 = 8:00pm).
    public static let defaultActionEchoAnchorMinutes = 20 * 60

    // MARK: Long-term memory (review echo)

    /// How often the Long Term screen nudges to be re-read, in days — user-set
    /// within these choices. The echo (a lime waveform by the gear / widget "+")
    /// lights up once it's been this long since the screen was last opened.
    public static let longTermReviewIntervalChoices = [2, 3, 4, 7, 14]
    public static let defaultLongTermReviewIntervalDays = 4

    // MARK: Memory text

    /// The most characters a typed memory can hold. Set by the widget: about
    /// this many fit on one line of a memory band at its smaller text size.
    public static let memoryTextLimit = 50

    /// The capture field starts counting down at this many characters left.
    public static let memoryTextCountdownStart = 10

    // MARK: Today list layout

    /// Minimum height of a full-bleed memory band.
    public static let bandMinHeight: CGFloat = 84

    /// How long a completed memory stays recoverable via the Undo toast before it
    /// quietly settles as done.
    public static let undoWindowSeconds: Double = 5

    // MARK: App Group / iCloud

    /// Shared container id so the app and the widget read one SwiftData store.
    public static let appGroupID = "group.org.mattnitzken.MemoryEcho"

    /// The CloudKit container backing the private database. One container for
    /// both the app and the widget, since they share one store.
    public static let cloudKitContainerID = "iCloud.org.mattnitzken.MemoryEcho"

    /// How long the store must stay quiet after backgrounding before the app
    /// lets itself be suspended (see SuspensionGuard). Has to outlast the gap
    /// between a save and the CloudKit export it queues.
    public static let backgroundSettleSeconds: Double = 3

    // MARK: Widget (user-tunable via WidgetSettings)

    /// How many memories any memory-showing widget lists — user-set within this
    /// range.
    public static let widgetTaskCountRange = 3 ... 10
    public static let defaultWidgetMaxTasks = 8

    /// How many echoes any echo-showing widget lists.
    public static let widgetEchoCountRange = 1 ... 5
    public static let defaultWidgetMaxEchoes = 4

    /// Black widget background opacity, so the wallpaper can show through. 1 =
    /// solid black (the default look).
    public static let defaultWidgetBackgroundOpacity: Double = 1.0

    // MARK: Developer convenience

    /// Seed sample memories + echoes so the list isn't empty while building.
    /// OPT-IN via the `-MemoryEchoSeedSampleData` launch argument (set it in the
    /// scheme), so it can only fire on a run you asked for.
    ///
    /// Never make this always-on: seeding triggers on an EMPTY store, and under
    /// CloudKit "empty" means "the first sync hasn't landed yet", not "new
    /// user". On a fresh install the seed wins that race, merges sample rows
    /// into the real data arriving behind it, and pushes the mess to every other
    /// device — defeating restore-on-reinstall. No cleanup afterwards fixes it.
    public static var seedSampleDataWhenEmpty: Bool {
        ProcessInfo.processInfo.arguments.contains("-MemoryEchoSeedSampleData")
    }
}
