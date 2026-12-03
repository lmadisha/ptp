import PTPCore
import SwiftUI

struct DisarmedView: View {
    let session: WatchSession
    let diagnostics: DiagnosticsView

    var body: some View {
        ScrollView {
            VStack {
                Label("Disarmed", systemImage: "shield")
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)
                Button("Arm") { session.arm(.normal) }
                    .buttonStyle(.borderedProminent)
                    .tint(Color.accentColor)
                ForEach(DetectionConfig.standard.eventDurations, id: \.self) { duration in
                    Button {
                        session.armEvent(for: duration)
                    } label: {
                        Label("Event \(duration.formatted(.units(allowed: [.hours], width: .wide)))", systemImage: "timer")
                    }
                }
                Button {
                    session.armEvent(for: DetectionConfig.standard.eventUntilHomeLimit)
                } label: {
                    Label("Event until home", systemImage: "house")
                }
                .accessibilityHint("Ends at a safe place you marked on your iPhone")
                NavigationLink {
                    diagnostics
                } label: {
                    Label("Diagnostics", systemImage: "wrench.and.screwdriver")
                }
            }
        }
    }
}

struct ArmedView: View {
    let session: WatchSession
    /// No UWB on either device: there is no distance to show, only signal strength (ADR-0018).
    var bluetoothOnly = false

    var body: some View {
        let distance = session.distanceMeters
        let distanceText = distance.map { String(format: "%.1f m", $0) }
        let progress = min((distance ?? 0) / session.threshold, 1)

        ScrollView {
            VStack {
                Label("Armed", systemImage: "checkmark.shield.fill")
                    .font(.headline)
                    .foregroundStyle(.green)
                    .accessibilityAddTraits(.isHeader)
                if session.isUntilHome {
                    Text("Event · until home").font(.footnote)
                } else if let end = session.eventEndsAt {
                    let time = end.formatted(date: .omitted, time: .shortened)
                    Text("Event · ends \(time)").font(.footnote).accessibilityLabel("Event ends at \(time)")
                }
                if bluetoothOnly {
                    Text("Bluetooth only · less precise").font(.footnote).foregroundStyle(.orange)
                    Text(session.rssi.map { "Signal \($0) dBm" } ?? "No signal reading yet").font(.footnote)
                } else {
                    Text(distanceText ?? "—")
                        .font(.system(size: 40, weight: .semibold, design: .rounded).monospacedDigit())
                        .accessibilityLabel("Distance")
                        .accessibilityValue(Text(distanceText ?? "Unavailable"))
                    if distance == nil {
                        // Without a distance the watch judges by the heartbeat's signal strength (ADR-0009).
                        Text(session.rssi.map { "No distance. Signal \($0) dBm" } ?? "No distance reading")
                            .font(.footnote)
                    }
                    ProgressView(value: progress)
                        .tint(.green)
                        .accessibilityLabel("Distance relative to alert threshold")
                        .accessibilityValue(Text(progress.formatted(.percent.precision(.fractionLength(0)))))
                }
                if session.isUnprotected {
                    Text("Not protected. Keep PTP open.").font(.footnote).foregroundStyle(.orange)
                }
                Button("Disarm") { session.disarm() }
            }
        }
        .containerBackground(Color.green.opacity(0.3).gradient, for: .navigation)
    }
}

struct WarningView: View {
    let session: WatchSession

    var body: some View {
        let distanceText = session.distanceMeters.map { String(format: "%.1f m", $0) }

        ScrollView {
            VStack {
                Label("Warning", systemImage: "exclamationmark.shield.fill")
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)
                Text(distanceText ?? "—")
                    .font(.system(size: 40, weight: .semibold, design: .rounded).monospacedDigit())
                    .accessibilityLabel("Distance")
                    .accessibilityValue(Text(distanceText ?? "Unavailable"))
                if let seconds = session.secondsToAlarm {
                    Text("Alarm in \(seconds) s")
                        .font(.title3.bold())
                        .accessibilityLabel("Time until alarm")
                        .accessibilityValue(Text(Duration.seconds(seconds).formatted(.units(allowed: [.seconds]))))
                }
                Button("I have it") { session.iHaveIt() }
                    .buttonStyle(.borderedProminent)
                    .tint(.white)
                    .foregroundStyle(.orange)
            }
        }
        .containerBackground(Color.orange.gradient, for: .navigation)
    }
}

struct AlarmView: View {
    let session: WatchSession

    var body: some View {
        ScrollView {
            VStack {
                Label("Alarm", systemImage: "exclamationmark.shield.fill")
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)
                // First, where Warning has it: a tap that lands as the screen changes must not mark the phone lost.
                Button("I have it") { session.iHaveIt() }
                    .buttonStyle(.borderedProminent)
                    .tint(.white)
                    .foregroundStyle(Color.accentColor)
                Button("Mark as Lost") { session.markAsLost() }
                Button("Disarm") { session.disarm() }
            }
        }
        .containerBackground(Color.accentColor.gradient, for: .navigation)
    }
}

/// The hand-off to Find My. watchOS lets no third-party app open Find Devices, so PTP shows the fastest path
/// to it instead (ADR-0014).
struct LostView: View {
    let session: WatchSession

    private static let steps = [
        "Press the Digital Crown.",
        "Open Find Devices.",
        "Tap your iPhone.",
        "Turn on Mark As Lost.",
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 6) {
                Text("Mark your iPhone as lost").font(.headline).accessibilityAddTraits(.isHeader)
                ForEach(Array(Self.steps.enumerated()), id: \.offset) { index, step in
                    Text("\(index + 1). \(step)")
                }
                Text("Or use icloud.com/find on another device.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Button("Done") { session.reset() }
            }
        }
    }
}
