import Foundation
import NearbyInteraction
import Observation
import PTPCore
import WatchConnectivity

@MainActor
@Observable
final class TokenExchange: NSObject {
    private nonisolated static let tokenKey = "niDiscoveryToken"
    private nonisolated static let heartbeatIDKey = "heartbeatID"
    private nonisolated static let bluetoothOnlyKey = "bluetoothOnly"
    private nonisolated static let watchStateKey = "watchState"
    private nonisolated static let watchStateSentAtKey = "watchStateSentAt"
    private nonisolated static let armEventKey = "armEventSeconds"
    private nonisolated static let iHaveItKey = "iHaveItAt"
    private nonisolated static let alertDistanceKey = "alertDistance"
    private nonisolated static let eventAlertDistanceKey = "eventAlertDistance"
    private nonisolated static let safePlaceArrivedAtKey = "safePlaceArrivedAt"

    private(set) var linkStatus = "Connecting to companion device…"
    private(set) var tokenStatus = "Waiting to exchange tokens…"
    /// True while the other device's app can receive a message right now.
    private(set) var isReachable = false
    private(set) var isPaired = false
    private(set) var isWatchAppInstalled = false
    /// Phone only: the last event request could not be delivered.
    private(set) var eventRequestFailed = false
    /// Watch only: the phone asks for an event of this length. The watch decides (ADR-0008).
    var onArmEventRequest: (@MainActor (Duration) -> Void)?
    /// A token that arrived before this was set (the phone starts ranging after onboarding) is replayed to it.
    var onPeerToken: (@MainActor (NIDiscoveryToken) -> Void)? {
        didSet { if let lastPeerToken { receiveToken(lastPeerToken) } }
    }
    var onHeartbeatID: (@MainActor (UUID) -> Void)?
    /// Watch only: the owner's alert distances from the phone's Settings, normal then Event mode (ADR-0016).
    var onAlertDistances: (@MainActor (Double?, Double?) -> Void)?
    /// Watch only: since when the phone has been inside a safe place, nil once it left. A fact for the watch to weigh,
    /// never a disarm (ADR-0019).
    var onSafePlaceArrival: (@MainActor (Date?) -> Void)?
    /// The watch owns the session (ADR-0008). This is the last state it reported, which may be stale.
    private(set) var watchState: PTPState? {
        didSet { if watchState != oldValue { onWatchState?(watchState) } }
    }
    /// A callback, not SwiftUI observation, so it also runs while the phone is locked.
    var onWatchState: (@MainActor (PTPState?) -> Void)?
    /// Phone only: every report newer than the last one. `live` is true for a message the watch just sent,
    /// false for the stored application context, which may be old (ADR-0013).
    var onWatchReport: (@MainActor (WatchReport, _ live: Bool) -> Void)?
    /// The latest accepted watch report, available when `onWatchState` runs (ADR-0013).
    private(set) var lastReport: WatchReport?
    /// The last report a live message carried, so the same Alarm sounds the siren once whichever transport is first.
    private var lastLiveReport: WatchReport?
    /// Phone only: the owner tapped "I have it" on the watch at this time (ADR-0015).
    var onIHaveIt: (@MainActor (Date) -> Void)?

    private var pendingToken: Data?
    private var pendingHeartbeatID: Data?
    private var pendingBluetoothOnly = false
    /// The other device can't range, so there will be no distance (ADR-0018). A label, never needed to alarm.
    private(set) var peerIsBluetoothOnly = false
    private var pendingState: String?
    private var pendingStateSentAt: Double?
    private var pendingDistances: [Double]?
    private var pendingSafePlaceArrival: Double?
    private var lastPeerToken: Data?
    private var contextPublished = false

    func start() {
        if WCSession.isSupported() {
            let session = WCSession.default
            session.delegate = self
            session.activate()
        } else {
            linkStatus = "WatchConnectivity not available on this device"
        }
    }

    #if os(watchOS)
    /// Sends every reading log, including those from launches that were killed mid-session.
    func sendLogs() {
        let session = WCSession.default
        guard session.activationState == .activated, session.isCompanionAppInstalled else { return }
        let files = (try? FileManager.default.contentsOfDirectory(
            at: .documentsDirectory, includingPropertiesForKeys: nil)) ?? []
        for file in files where file.lastPathComponent.hasSuffix(".diagnostics.csv") {
            // Send a snapshot, because the current log is still being appended to.
            let copy = URL.temporaryDirectory.appending(path: file.lastPathComponent)
            try? FileManager.default.removeItem(at: copy)
            guard (try? FileManager.default.copyItem(at: file, to: copy)) != nil else { continue }
            session.transferFile(copy, metadata: nil)
        }
    }
    #endif

    #if os(watchOS)
    /// Fire-and-forget: nothing on the watch waits for the phone to hear this.
    func publishState(_ state: PTPState) {
        guard pendingState != state.rawValue else { return }
        let sentAt = Date.now.timeIntervalSince1970
        pendingState = state.rawValue
        pendingStateSentAt = sentAt
        contextPublished = false
        sendContext()
        // Also live, so the phone can sound its siren (ADR-0013). Never queued: a late alarm is no use.
        let session = WCSession.default
        guard session.activationState == .activated, session.isReachable else { return }
        session.sendMessage(
            [Self.watchStateKey: state.rawValue, Self.watchStateSentAtKey: sentAt], replyHandler: nil)
    }

    /// Queued, not a context: every tap reaches the phone's alarm log in order, also hours later (ADR-0015).
    func logIHaveIt(at time: Date) {
        let session = WCSession.default
        guard session.activationState == .activated else { return }
        session.transferUserInfo([Self.iHaveItKey: time.timeIntervalSince1970])
    }
    #endif

    #if os(iOS)
    /// Asks the watch to start an event. Sent only while the watch app is reachable and never queued:
    /// a request delivered hours later would arm the watch when nobody expects it.
    /// The phone has no message that disarms.
    func requestEvent(for duration: Duration) {
        let session = WCSession.default
        eventRequestFailed = false
        guard session.activationState == .activated, session.isReachable else {
            eventRequestFailed = true
            return
        }
        session.sendMessage([Self.armEventKey: Int(duration.components.seconds)], replyHandler: nil) { _ in
            Task { @MainActor [weak self] in self?.eventRequestFailed = true }
        }
    }
    #endif

    #if os(iOS)
    /// The owner's alert distances. The watch uses them from its next arm (ADR-0016).
    func publishAlertDistances(alert: Double, event: Double) {
        guard pendingDistances != [alert, event] else { return }
        pendingDistances = [alert, event]
        contextPublished = false
        sendContext()
    }

    /// Since when the phone has been inside one of the owner's safe places, or nil once it left. Which place stays
    /// on the phone (ADR-0019).
    func publishSafePlaceArrival(at time: Date?) {
        guard pendingSafePlaceArrival != time?.timeIntervalSince1970 else { return }
        pendingSafePlaceArrival = time?.timeIntervalSince1970
        contextPublished = false
        sendContext()
    }
    #endif

    func publish(_ token: NIDiscoveryToken) {
        contextPublished = false
        pendingToken = try? NSKeyedArchiver.archivedData(
            withRootObject: token, requiringSecureCoding: true)
        guard pendingToken != nil else {
            tokenStatus = "Token not sent yet"
            return
        }
        sendContext()
    }

    /// Tells the other device that this one can't measure distance (ADR-0018).
    func publishBluetoothOnly(_ value: Bool) {
        if pendingBluetoothOnly != value {
            pendingBluetoothOnly = value
            contextPublished = false
        }
        sendContext()
    }

    func publishHeartbeatID(_ id: UUID) {
        let data = Heartbeat.encodeID(id)
        if pendingHeartbeatID != data {
            pendingHeartbeatID = data
            contextPublished = false
        }
        sendContext()
    }

    private func updateLinkStatus(reachable: Bool) {
        isReachable = reachable
        let reachability = reachable ? "reachable" : "not reachable"
        #if os(iOS)
        let session = WCSession.default
        isPaired = session.isPaired
        isWatchAppInstalled = session.isWatchAppInstalled
        let pairing = session.isPaired ? "paired" : "not paired"
        let installation = session.isWatchAppInstalled ? "app installed" : "app not installed"
        linkStatus = "Watch link: \(pairing) · \(installation) · \(reachability)"
        #else
        linkStatus = "iPhone link: \(reachability)"
        #endif
    }

    private func sendContext() {
        guard !contextPublished else { return }
        let session = WCSession.default
        guard session.activationState == .activated else { return }

        var context: [String: Any] = [:]
        context[Self.tokenKey] = pendingToken
        context[Self.heartbeatIDKey] = pendingHeartbeatID
        if pendingBluetoothOnly { context[Self.bluetoothOnlyKey] = true }
        context[Self.watchStateKey] = pendingState
        context[Self.watchStateSentAtKey] = pendingStateSentAt
        context[Self.alertDistanceKey] = pendingDistances?[0]
        context[Self.eventAlertDistanceKey] = pendingDistances?[1]
        context[Self.safePlaceArrivedAtKey] = pendingSafePlaceArrival
        guard !context.isEmpty else { return }

        do {
            try session.updateApplicationContext(context)
            contextPublished = true
            if pendingToken != nil { tokenStatus = "Token sent" }
        } catch {
            guard pendingToken != nil else { return }
            switch (error as? WCError)?.code {
            case .watchAppNotInstalled:
                tokenStatus = "Token not sent yet: watch app not installed"
            case .companionAppNotInstalled:
                tokenStatus = "Token not sent yet: companion app not installed"
            default:
                tokenStatus = "Token not sent yet"
            }
        }
    }

    private func receiveState(_ state: String?, sentAt: Double?, live: Bool) {
        guard let state = state.flatMap(PTPState.init(rawValue:)) else { return }
        // A watch build from before ADR-0013 sends no stamp; its state counts as new.
        let report = WatchReport(state: state, sentAt: sentAt.map(Date.init(timeIntervalSince1970:)) ?? .now)
        // The context and the live message carry the same stamp. If the context came first, the live copy is
        // still let through once, or the siren would never start for that Alarm.
        let liveCopy = live && report == lastReport && report != lastLiveReport
        guard report.isNewer(than: lastReport) || liveCopy else { return }
        if live { lastLiveReport = report }
        lastReport = report
        watchState = state
        onWatchReport?(report, live)
    }

    private func receiveContext(token: Data?, heartbeatID: Data?, state: String?, sentAt: Double?, distances: [Double?] = [], safePlaceArrival: Double? = nil
    ) {
        receiveState(state, sentAt: sentAt, live: false)
        if distances.count == 2, distances.contains(where: { $0 != nil }) { onAlertDistances?(distances[0], distances[1]) }
        onSafePlaceArrival?(safePlaceArrival.map(Date.init(timeIntervalSince1970:)))
        guard token != nil || heartbeatID != nil else { return }
        sendContext()  // the peer exists now, so retry an unpublished context first
        if let heartbeatID, let id = Heartbeat.decodeID(heartbeatID) {
            onHeartbeatID?(id)
        }
        // The context is resent whole on every state change; only a new token restarts ranging.
        if let token, token != lastPeerToken {
            lastPeerToken = token
            receiveToken(token)
        }
    }

    private func receiveToken(_ data: Data) {
        guard let token = try? NSKeyedUnarchiver.unarchivedObject(
            ofClass: NIDiscoveryToken.self, from: data)
        else {
            tokenStatus = "Could not read peer discovery token"
            return
        }
        tokenStatus = "Peer token received"
        onPeerToken?(token)
    }
}

extension TokenExchange: WCSessionDelegate {
    nonisolated func session(
        _ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState,
        error: (any Error)?
    ) {
        let reachable = session.isReachable
        let activated = activationState == .activated && error == nil
        // The system keeps the last context even after the other app is removed.
        #if os(iOS)
        let counterpartInstalled = session.isWatchAppInstalled
        #else
        let counterpartInstalled = session.isCompanionAppInstalled
        #endif
        let context = counterpartInstalled ? session.receivedApplicationContext : [:]
        let token = context[Self.tokenKey] as? Data
        let heartbeatID = context[Self.heartbeatIDKey] as? Data
        let state = context[Self.watchStateKey] as? String
        let sentAt = context[Self.watchStateSentAtKey] as? Double
        let bluetoothOnly = context[Self.bluetoothOnlyKey] as? Bool ?? false
        let distances = [context[Self.alertDistanceKey] as? Double, context[Self.eventAlertDistanceKey] as? Double]
        let safePlaceArrival = context[Self.safePlaceArrivedAtKey] as? Double
        Task { @MainActor in
            peerIsBluetoothOnly = bluetoothOnly
            updateLinkStatus(reachable: reachable)
            guard activated else {
                linkStatus += " · activation failed"
                return
            }
            sendContext()
            receiveContext(
                token: token, heartbeatID: heartbeatID, state: state, sentAt: sentAt, distances: distances,
                safePlaceArrival: safePlaceArrival)
        }
    }

    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        let reachable = session.isReachable
        Task { @MainActor in
            updateLinkStatus(reachable: reachable)
            sendContext()
        }
    }

    nonisolated func session(
        _ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]
    ) {
        let token = applicationContext[Self.tokenKey] as? Data
        let heartbeatID = applicationContext[Self.heartbeatIDKey] as? Data
        let state = applicationContext[Self.watchStateKey] as? String
        let sentAt = applicationContext[Self.watchStateSentAtKey] as? Double
        let bluetoothOnly = applicationContext[Self.bluetoothOnlyKey] as? Bool ?? false
        let distances = [
            applicationContext[Self.alertDistanceKey] as? Double, applicationContext[Self.eventAlertDistanceKey] as? Double,
        ]
        let safePlaceArrival = applicationContext[Self.safePlaceArrivedAtKey] as? Double
        Task { @MainActor in
            peerIsBluetoothOnly = bluetoothOnly
            receiveContext(
                token: token, heartbeatID: heartbeatID, state: state, sentAt: sentAt, distances: distances,
                safePlaceArrival: safePlaceArrival)
        }
    }

    #if os(iOS)
    nonisolated func session(_ session: WCSession, didReceive file: WCSessionFile) {
        // WatchConnectivity removes the Inbox file when this callback returns.
        let name = file.fileURL.lastPathComponent
        guard name.hasPrefix("ptp-watch-"), name.hasSuffix(".diagnostics.csv") else { return }
        var destination = URL.documentsDirectory.appending(path: name)
        try? FileManager.default.removeItem(at: destination)  // a newer snapshot of the same log
        guard (try? FileManager.default.moveItem(at: file.fileURL, to: destination)) != nil else { return }
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try? destination.setResourceValues(values)
    }

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        let state = message[Self.watchStateKey] as? String
        let sentAt = message[Self.watchStateSentAtKey] as? Double
        Task { @MainActor in receiveState(state, sentAt: sentAt, live: true) }
    }

    nonisolated func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        guard let seconds = userInfo[Self.iHaveItKey] as? Double else { return }
        Task { @MainActor in onIHaveIt?(Date(timeIntervalSince1970: seconds)) }
    }

    nonisolated func sessionWatchStateDidChange(_ session: WCSession) {
        let reachable = session.isReachable
        let installed = session.isWatchAppInstalled
        Task { @MainActor in
            updateLinkStatus(reachable: reachable)
            if installed { sendContext() }
        }
    }

    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}

    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        Task { @MainActor in
            contextPublished = false
            watchState = nil  // a different watch may be paired next
            lastReport = nil
            isReachable = false
            lastPeerToken = nil
            WCSession.default.activate()
        }
    }
    #endif

    #if os(watchOS)
    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        guard let seconds = message[Self.armEventKey] as? Int else { return }
        Task { @MainActor in onArmEventRequest?(.seconds(seconds)) }
    }

    nonisolated func sessionCompanionAppInstalledDidChange(_ session: WCSession) {
        Task { @MainActor in sendContext() }
    }
    #endif
}
