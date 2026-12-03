import Foundation
import PTPCore
import Testing

// Trace replay (docs/TESTING.md §2). Each fixture in Tests/Fixtures is one drill cut from a watch log with
// scripts/cut_trace.py: t_ms counts from the moment the watch was armed. The replay drives the state machine the way
// the watch does: arm at t = 0, each row as a sample at its t_ms, and a tick every `tickInterval` in between.
// ponytail: ticks never stop, so a suspended app (no ticks) is not modelled; logs don't record suspensions.

/// What one fixture must show. Times count from the start of the trace.
enum Expected: Sendable, CustomStringConvertible {
    /// The first Warning or Alarm comes no later than `within` after `separation`.
    case alert(separation: Duration, within: Duration)
    /// The Alarm comes no later than `within` after `separation`.
    case alarm(separation: Duration, within: Duration)
    /// The trace ends when the signal stopped; the Alarm comes no later than `within` after the last row.
    case alarmAfterSilence(within: Duration)
    /// No Alarm, and at most this many Warnings.
    case noAlarm(maxWarnings: Int)

    var description: String {
        switch self {
        case .alert(let separation, let within): "alert ≤ \(within) after \(separation)"
        case .alarm(let separation, let within): "Alarm ≤ \(within) after \(separation)"
        case .alarmAfterSilence(let within): "Alarm ≤ \(within) after the last signal"
        case .noAlarm(let maxWarnings): "no Alarm, ≤ \(maxWarnings) Warning"
        }
    }

    /// Silence replayed after the last row.
    var silence: Duration {
        if case .alarmAfterSilence(let within) = self { return within }
        return .zero
    }

    func isMet(by result: ReplayResult) -> Bool {
        switch self {
        case .alert(let separation, let within):
            result.firstAlert.map { $0 >= separation && $0 <= separation + within } ?? false
        case .alarm(let separation, let within):
            result.firstAlarm.map { $0 >= separation && $0 <= separation + within } ?? false
        case .alarmAfterSilence(let within):
            result.firstAlarm.map { $0 > result.lastRow && $0 <= result.lastRow + within } ?? false
        case .noAlarm(let maxWarnings):
            result.firstAlarm == nil && result.warnings <= maxWarnings
        }
    }
}

struct Trace: Sendable {
    let file: String
    var mode: ArmMode = .normal
    let expected: Expected
}

/// One entry per file in Tests/Fixtures, with the outcome from docs/TESTING.md §2. Never edit an expectation to make
/// a trace pass.
let traces: [Trace] = []

struct ReplayResult: Equatable {
    var firstWarning: Duration?
    var firstAlarm: Duration?
    var warnings = 0
    var lastRow: Duration = .zero

    var firstAlert: Duration? { [firstWarning, firstAlarm].compactMap { $0 }.min() }
}

/// Every data row of a trace, or nil if the header or any line doesn't read.
func readTrace(_ text: String) -> [ReadingRow]? {
    var lines = text.split(whereSeparator: \.isNewline)
    guard lines.first.map(String.init) == ReadingRow.csvHeader else { return nil }
    lines.removeFirst()
    let rows = lines.compactMap(ReadingRow.init(csvLine:))
    return rows.count == lines.count ? rows : nil
}

func replay(
    _ rows: [ReadingRow], mode: ArmMode = .normal, silence: Duration = .zero, config: DetectionConfig = .standard
) -> ReplayResult {
    var machine = PTPStateMachine(config: config)
    var result = ReplayResult()
    var previous = machine.handle(.arm(mode), at: .zero)
    func record(_ state: PTPState, at time: Duration) {
        if state == .warning, previous != .warning {
            result.warnings += 1
            result.firstWarning = result.firstWarning ?? time
        }
        if state == .alarm { result.firstAlarm = result.firstAlarm ?? time }
        previous = state
    }
    var nextTick = config.tickInterval
    func tick(before time: Duration) {
        while nextTick < time {
            record(machine.tick(at: nextTick), at: nextTick)
            nextTick += config.tickInterval
        }
    }
    for row in rows {
        let time = Duration.milliseconds(row.tMs)
        // A sample that lands on a deadline is observed before that moment's tick, as the machine allows.
        tick(before: time)
        result.lastRow = time
        // The watch logs a UWB reading without a distance but doesn't feed it to the machine (WatchSession).
        guard row.source == .ble || row.distanceMeters != nil else { continue }
        let sample = DistanceSample(meters: row.distanceMeters, source: row.source, time: time, rssi: row.rssi)
        record(machine.observe(sample), at: time)
    }
    tick(before: result.lastRow + silence + .nanoseconds(1))
    return result
}

private let fixtures = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    .appending(path: "Fixtures")

private func seconds(_ duration: Duration?) -> String {
    duration.map { String(format: "%.1f s", Double($0.components.seconds) + Double($0.components.attoseconds) / 1e18) }
        ?? "–"
}

@Test func everyFixtureHasAnExpectationAndEveryExpectationAFile() throws {
    let files = (try? FileManager.default.contentsOfDirectory(atPath: fixtures.path())) ?? []
    let csvs = Set(files.filter { $0.hasSuffix(".csv") })
    let expected = Set(traces.map(\.file))
    #expect(csvs.subtracting(expected).isEmpty, "fixtures without an expectation: \(csvs.subtracting(expected))")
    #expect(expected.subtracting(csvs).isEmpty, "expectations without a fixture: \(expected.subtracting(csvs))")
}

@Test func recordedTracesMeetTheirExpectedOutcome() throws {
    print("| Trace | Expected | Result | First Warning | First Alarm |\n|---|---|---|---|---|")
    for trace in traces {
        let text = try String(contentsOf: fixtures.appending(path: trace.file), encoding: .utf8)
        let rows = try #require(readTrace(text), "\(trace.file) doesn't read as a trace")
        let result = replay(rows, mode: trace.mode, silence: trace.expected.silence)
        let met = trace.expected.isMet(by: result)
        print(
            "| \(trace.file) | \(trace.expected) | \(met ? "✅" : "❌") \(result.warnings) Warning | "
                + "\(seconds(result.firstWarning)) | \(seconds(result.firstAlarm)) |")
        #expect(met, "\(trace.file): expected \(trace.expected), got \(result)")
    }
}

// The replay itself, on synthetic traces written as the watch would log them.

private func csv(_ lines: [String]) -> String {
    ([ReadingRow.csvHeader] + lines).joined(separator: "\n") + "\n"
}

@Test func aWalkAwayTraceAlertsSoonAfterCrossingTheThreshold() throws {
    // 0.5 m/s straight away from the phone, a UWB reading every 200 ms: 8 m is crossed at 15 s.
    let lines = stride(from: 0, through: 30_000, by: 200).map { ms in
        ReadingRow(
            tMs: Int64(ms), distanceMeters: 0.5 + Float(ms) / 2_000, source: .uwb, appState: "active",
            batteryPercent: 90
        ).csvLine
    }
    let rows = try #require(readTrace(csv(lines)))
    let result = replay(rows)
    #expect(Expected.alert(separation: .seconds(15), within: .seconds(5)).isMet(by: result))
    #expect(Expected.alarm(separation: .seconds(15), within: .seconds(8)).isMet(by: result))
    #expect(!Expected.noAlarm(maxWarnings: 1).isMet(by: result))
}

@Test func aTraceThatGoesSilentAlarmsAfterTheSignalLossDelay() throws {
    let lines = stride(from: 0, through: 5_000, by: 1_000).map { "\($0),,ble,background,80,-60" }
    let rows = try #require(readTrace(csv(lines)))
    let config = DetectionConfig.standard
    let within = config.signalLossDelay + config.tickInterval
    let result = replay(rows, silence: within)
    #expect(Expected.alarmAfterSilence(within: within).isMet(by: result))
    #expect(result.firstAlarm == .seconds(8))
}

@Test func aQuietPocketTraceRaisesNothing() throws {
    // Heartbeats only, between the far and near signal levels: no verdict either way (ADR-0009).
    let lines = stride(from: 0, through: 60_000, by: 1_000).map { "\($0),,ble,background,80,-78" }
    let rows = try #require(readTrace(csv(lines)))
    #expect(replay(rows) == ReplayResult(lastRow: .seconds(60)))
}

@Test func aSampleOnTheDeadlineKeepsTheWatchArmed() throws {
    let rows = try #require(readTrace(csv(["0,,ble,background,80,-60", "3000,,ble,background,80,-60"])))
    #expect(replay(rows).firstAlarm == nil)
}

@Test func uwbRowsWithoutADistanceAreNotASignal() throws {
    // The watch logs these when ranging has no distance, but ignores them: the signal is lost at 3 s.
    let lines = ["0,2.00,uwb,active,90,"] + stride(from: 1_000, through: 4_000, by: 1_000).map { "\($0),,uwb,active,90," }
    let rows = try #require(readTrace(csv(lines)))
    #expect(replay(rows).firstAlarm == .seconds(3))
}

@Test func aTraceWithABadLineDoesNotRead() {
    #expect(readTrace(csv(["0,1.00,uwb,active,90,", "oops"])) == nil)
    #expect(readTrace("t_ms,distance\n0,1\n") == nil)
}
