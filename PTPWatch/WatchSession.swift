import Accessibility
import Foundation
import Observation
import PTPCore
import WatchKit

@MainActor
@Observable
final class WatchSession {
    private static let armModeKey = "armMode"
    private static let latchedKey = "latchedState"
    private static let eventEndKey = "eventEndsAt"
    private static let eventStartKey = "eventStartedAt"
    private static let alertDistanceKey = "alertDistance"
    private static let eventAlertDistanceKey = "eventAlertDistance"

    /// Read again at every arm, so new alert distances from the phone apply from the next session.
    private var config = DetectionConfig.standard
    private var machine = PTPStateMachine(config: .standard)
    private let clock = ContinuousClock()
    private var armedAt: ContinuousClock.Instant?
    private var tickTask: Task<Void, Never>?
    private var alarmTask: Task<Void, Never>?
    private var lastActive: Duration = .zero

    private(set) var state: PTPState = .disarmed
    /// Called on every state change, also in the background where SwiftUI may not update.
    var onStateChange: ((PTPState) -> Void)?
    /// Called when "I have it" ends a Warning or an Alarm, for the phone's alarm log (ADR-0015).
    var onIHaveIt: ((Date) -> Void)?
    private(set) var distanceMeters: Float?
    /// The heartbeat's signal strength in dBm, shown when there is no distance.
    private(set) var rssi: Int?
    private(set) var armMode: ArmMode?
    private var restored = false
    /// When the running event ends. Wall-clock time, so it survives a restart of the app.
    private(set) var eventEndsAt: Date?
    private var eventStartedAt: Date?
    /// Since when the phone has been inside a safe place, nil once it left (ADR-0019). The context brings it again
    /// after a restart.
    private var safePlaceArrival: Date?
    /// An "Until home" event: it ends at a safe place, or at the cap.
    var isUntilHome: Bool {
        guard let eventStartedAt, let eventEndsAt else { return false }
        // Whole seconds: both times come back from stored doubles.
        return Int64(eventEndsAt.timeIntervalSince(eventStartedAt).rounded()) == config.eventUntilHomeLimit.components.seconds
    }
    private(set) var secondsToAlarm: Int?
    var threshold: Float {
        armMode == .event ? config.eventAlertDistance : config.alertDistance
    }
    let keepAlive = KeepAlive()
    var isUnprotected: Bool { armedAt != nil && keepAlive.mode == .off }

    init() {
        keepAlive.onEnd = { [weak self] wasRunning in self?.keepAliveEnded(wasRunning: wasRunning) }
    }

    func appBecameActive() {
        if isUnprotected { keepAlive.startRuntime() }
    }

    /// Arms in Event mode until `duration` from now, or "Until home" with `eventUntilHomeLimit`. Only the lengths the
    /// watch itself offers are accepted, so a request from the phone can't ask for anything else.
    func armEvent(for duration: Duration) {
        guard state == .disarmed, (config.eventDurations + [config.eventUntilHomeLimit]).contains(duration) else { return }
        let start = Date.now
        let end = start.addingTimeInterval(TimeInterval(duration.components.seconds))
        UserDefaults.standard.set(start.timeIntervalSince1970, forKey: Self.eventStartKey)
        UserDefaults.standard.set(end.timeIntervalSince1970, forKey: Self.eventEndKey)
        eventStartedAt = start
        eventEndsAt = end
        arm(.event)
    }

    /// The phone is inside a safe place since `time`, or nil once it left. A fact, not a command: the event ends only
    /// if the watch agrees (ADR-0019).
    func safePlaceReached(at time: Date?) {
        safePlaceArrival = time
    }

    /// The owner's alert distances from the phone, kept so the watch arms with them without the phone (ADR-0016).
    func storeAlertDistances(alert: Double?, event: Double?) {
        if let alert { UserDefaults.standard.set(alert, forKey: Self.alertDistanceKey) }
        if let event { UserDefaults.standard.set(event, forKey: Self.eventAlertDistanceKey) }
    }

    func arm(_ mode: ArmMode, restoring: Bool = false) {
        guard state == .disarmed else { return }
        let defaults = UserDefaults.standard
        // A new session copies the owner's latest distances; a restart keeps the copy the session armed with.
        let distanceKeys = [Self.alertDistanceKey, Self.eventAlertDistanceKey]
        if !restoring {
            for key in distanceKeys { defaults.set(defaults.object(forKey: key), forKey: "session." + key) }
        }
        let session = distanceKeys.map { (defaults.object(forKey: "session." + $0) as? Double).map(Float.init) }
        config = DetectionConfig.standard.withOwnerDistances(alert: session[0], event: session[1])
        machine = PTPStateMachine(config: config)
        armedAt = clock.now
        lastActive = .zero
        machine.handle(.arm(mode), at: .zero)
        armMode = mode
        updateState(at: .zero)
        UserDefaults.standard.set(mode.rawValue, forKey: Self.armModeKey)
        // Extended runtime is provisional until Gate 0 picks the keep-alive mode (ADR-0004).
        keepAlive.startRuntime()

        tickTask = Task { [weak self, interval = config.tickInterval] in
            #if DEBUG
            // Simulator evidence only, because Nearby Interaction cannot run there.
            // Launch argument only (`-demoDistance 9`), so a stored value can't mask signal loss later.
            let arguments = UserDefaults.standard.volatileDomain(forName: UserDefaults.argumentDomain)
            let demoDistance = (arguments["demoDistance"] as? String).flatMap(Float.init)
            // Pass the magnitude (`-demoRSSI 90` is -90 dBm): a value starting with "-" reads as the next argument.
            let demoRSSI = (arguments["demoRSSI"] as? String).flatMap(Int.init).map { -abs($0) }
            #endif
            // The link-loss watchdog runs on the watch without reading from the phone.
            while !Task.isCancelled {
                try? await Task.sleep(for: interval)
                guard !Task.isCancelled, let self, let armedAt else { return }
                #if DEBUG
                if let demoDistance {
                    observe(distance: demoDistance, source: .uwb)
                } else if let demoRSSI {
                    observe(distance: nil, source: .ble, rssi: demoRSSI)
                }
                #endif
                let elapsed = self.elapsed(since: armedAt)
                machine.tick(at: elapsed)
                updateState(at: elapsed)
                if eventShouldEnd(at: .now) {
                    disarm()
                    // Protection ending is worth a tap: the owner may not be looking.
                    WKInterfaceDevice.current().play(.stop)
                    AccessibilityNotification.Announcement("Event ended. PTP is disarmed.").post()
                    return
                }
            }
        }
    }

    func disarm() {
        handle(.disarm)
    }

    func iHaveIt() {
        let before = state
        handle(.iHaveIt)
        if state != before { onIHaveIt?(.now) }
    }

    func markAsLost() {
        handle(.markAsLost)
    }

    func observe(distance: Float?, source: ReadingSource, rssi: Int? = nil) {
        guard let armedAt else { return }
        if source == .uwb { distanceMeters = distance } else { self.rssi = rssi }
        // Ranging also reports "no reading" (peer out of range, suspended). That is not a signal.
        guard source == .ble || distance != nil else { return }
        let elapsed = self.elapsed(since: armedAt)
        machine.observe(DistanceSample(meters: distance, source: source, time: elapsed, rssi: rssi))
        updateState(at: elapsed)
    }

    /// Lost is final for a session; this starts a new one.
    func reset() {
        guard state == .lost else { return }
        machine = PTPStateMachine(config: config)
        updateState(at: .zero)
        UserDefaults.standard.removeObject(forKey: Self.armModeKey)
    }

    /// Runs once per launch: the view and a notification action (`NewAreaPrompt`) both call it, in either order.
    func restore() {
        guard !restored else { return }
        restored = true
        // Read first: arm() runs updateState, which clears the stored value.
        let latched = UserDefaults.standard.string(forKey: Self.latchedKey)
        if latched == "lost" {
            machine.restoreLatched(.lost)
            updateState(at: .zero)
            return
        }
        if let mode = UserDefaults.standard.string(forKey: Self.armModeKey).flatMap(ArmMode.init(rawValue:)) {
            // Zero means no event: `double(forKey:)` also reads the value from a launch argument.
            let end = UserDefaults.standard.double(forKey: Self.eventEndKey)
            eventEndsAt = end > 0 ? Date(timeIntervalSince1970: end) : nil
            let start = UserDefaults.standard.double(forKey: Self.eventStartKey)
            eventStartedAt = start > 0 ? Date(timeIntervalSince1970: start) : nil
            // An event that ran out long ago while the app was closed is over, unless an Alarm is still waiting
            // for the owner. One that ran out just now is armed again, so the link is checked before it ends.
            if let eventEndsAt, Date.now.timeIntervalSince(eventEndsAt) > eventEndGrace, latched != "alarm" {
                endSession()
            } else {
                arm(mode, restoring: true)
            }
        }
        guard latched == "alarm" else { return }
        // Without a stored arm mode nothing was armed, and an Alarm with no session could never be dismissed.
        guard armedAt != nil else {
            UserDefaults.standard.removeObject(forKey: Self.latchedKey)
            return
        }
        machine.restoreLatched(.alarm)
        updateState(at: .zero)
    }

    private func keepAliveEnded(wasRunning: Bool) {
        guard armedAt != nil else { return }
        if wasRunning {
            keepAlive.startRuntime()
        } else {
            WKInterfaceDevice.current().play(.failure)
            AccessibilityNotification.Announcement("PTP is not protected. Open the app.").post()
        }
    }

    /// Time since arming. A long gap since the last call means the app was suspended.
    private func elapsed(since armedAt: ContinuousClock.Instant) -> Duration {
        let elapsed = clock.now - armedAt
        if elapsed - lastActive > config.suspensionGap {
            machine.resumeAfterSuspension(at: elapsed)
        }
        lastActive = elapsed
        return elapsed
    }

    private func handle(_ action: OwnerAction) {
        guard let armedAt else { return }
        let elapsed = self.elapsed(since: armedAt)
        machine.handle(action, at: elapsed)
        updateState(at: elapsed)
        guard state == .disarmed || state == .lost else { return }
        endSession()
    }

    private var eventEndGrace: TimeInterval {
        TimeInterval(config.eventEndGrace.components.seconds)
    }

    /// Soon after the end, the watch first confirms the phone is still there (ADR-0007 decision 9).
    /// Long after, it disarms from Armed without asking.
    private func eventShouldEnd(at now: Date) -> Bool {
        // At a safe place the event ends only while the watch hears the phone with no out-of-range verdict.
        if machine.endsEventAtSafePlace(arrival: safePlaceArrival, eventStart: eventStartedAt) { return true }
        guard let eventEndsAt, eventEndsAt <= now else { return false }
        return now.timeIntervalSince(eventEndsAt) > eventEndGrace ? state.allowsAutoDisarm : machine.canEndEvent
    }

    private func endSession() {
        tickTask?.cancel()
        tickTask = nil
        keepAlive.stop()
        UserDefaults.standard.removeObject(forKey: Self.armModeKey)
        UserDefaults.standard.removeObject(forKey: Self.eventEndKey)
        UserDefaults.standard.removeObject(forKey: Self.eventStartKey)
        armedAt = nil
        armMode = nil
        eventEndsAt = nil
        eventStartedAt = nil
        distanceMeters = nil
        rssi = nil
    }

    private func updateState(at elapsed: Duration) {
        if let deadline = machine.alarmDeadline {
            let remaining = max(.zero, deadline - elapsed).components
            secondsToAlarm = Int(remaining.seconds) + (remaining.attoseconds > 0 ? 1 : 0)
        } else {
            secondsToAlarm = nil
        }

        guard state != machine.state else { return }
        state = machine.state
        onStateChange?(state)
        if state == .alarm || state == .lost {
            UserDefaults.standard.set(state.rawValue, forKey: Self.latchedKey)
        } else {
            UserDefaults.standard.removeObject(forKey: Self.latchedKey)
        }
        if state != .alarm {
            alarmTask?.cancel()
            alarmTask = nil
        }
        switch state {
        case .warning:
            WKInterfaceDevice.current().play(.directionUp)
            AccessibilityNotification.Announcement("Warning").post()
        case .alarm:
            AccessibilityNotification.Announcement("Alarm").post()
            alarmTask = Task { [interval = config.alarmRepeatInterval] in
                while !Task.isCancelled {
                    WKInterfaceDevice.current().play(.notification)
                    try? await Task.sleep(for: interval)
                }
            }
        default:
            break
        }
    }
}
