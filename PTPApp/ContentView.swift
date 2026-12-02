import PTPCore
import SwiftUI

struct ContentView: View {
    private static let heartbeatID = UUID()

    @Environment(\.scenePhase) private var scenePhase
    @State private var exchange = TokenExchange()
    @State private var ranging = Ranging()
    @State private var liveActivity = LiveActivityController()
    @State private var alarmHistory = AlarmHistory()
    @State private var siren = Siren()
    @State private var heartbeat = HeartbeatSender(sessionID: ContentView.heartbeatID)
    @AppStorage(OnboardingView.finishedKey) private var onboarded = false
    let visitLearner: VisitLearner
    let placeWatcher: PlaceWatcher
    private let readingLog = ReadingLog.shared

    private func updateLiveActivity() {
        liveActivity.update(
            state: ranging.state, distance: ranging.distanceMeters, watchState: Self.watchState(exchange))
    }

    private static func watchState(_ exchange: TokenExchange) -> String? {
        #if DEBUG
        // Simulator evidence only: the Simulators are not paired, so no watch state arrives there.
        let arguments = UserDefaults.standard.volatileDomain(forName: UserDefaults.argumentDomain)
        if let demo = (arguments["demoWatchState"] as? String).flatMap(PTPState.init(rawValue:)) {
            return demo.rawValue
        }
        #endif
        return exchange.watchState?.rawValue
    }

    var body: some View {
        NavigationStack { main }
    }

    private var main: some View {
        VStack {
            Text("PTP").font(.largeTitle).bold()
            Text("Phone Theft Prevention — setup build · core \(PTPCore.version)")
                .font(.footnote)
                .multilineTextAlignment(.center)
            Text(exchange.linkStatus).font(.footnote)
            Text(ranging.state).font(.footnote)
            if ranging.isUnavailable || exchange.peerIsBluetoothOnly {
                Text("Bluetooth only · less precise. PTP judges by signal strength, so it may warn later, or while the phone is close.")
                    .font(.footnote).foregroundStyle(.orange).multilineTextAlignment(.center)
            }
            Text(ranging.distanceMeters.map { String(format: "%.1f m", $0) } ?? "—")
            Text(heartbeat.state).font(.footnote)
            Text("Watch: \(Self.watchState(exchange)?.capitalized ?? "no state received")").font(.footnote)
            Text("Log: \(readingLog.rows) rows").font(.footnote)
            Text("Alarm log: \(alarmHistory.count) events").font(.footnote)
            ShareLink("Export alarm log", item: AlarmLogExport(), preview: SharePreview("PTP alarm log"))
                .font(.footnote)
                .disabled(alarmHistory.count == 0)
            NavigationLink("Settings") {
                SettingsView(exchange: exchange, visitLearner: visitLearner, placeWatcher: placeWatcher)
            }

            // The phone can ask the watch to arm, never to disarm (ADR-0008).
            let watchState = Self.watchState(exchange).flatMap(PTPState.init(rawValue:))
            let canAsk = exchange.isReachable && watchState == .disarmed
            let reason =
                exchange.eventRequestFailed
                ? "The watch didn't get the request. Open PTP on your watch and try again."
                : watchState == .disarmed || watchState == nil
                    ? "Open PTP on your watch to start an event from here."
                    : "An event can be started when the watch is disarmed."
            ForEach(DetectionConfig.standard.eventDurations, id: \.self) { duration in
                Button("Event \(duration.formatted(.units(allowed: [.hours], width: .wide)))") {
                    exchange.requestEvent(for: duration)
                }
                .buttonStyle(.bordered)
                .disabled(!canAsk)
                .accessibilityHint(canAsk ? "Asks your watch to arm for this long" : reason)
            }
            Button("Event until home") { exchange.requestEvent(for: DetectionConfig.standard.eventUntilHomeLimit) }
                .buttonStyle(.bordered)
                .disabled(!canAsk)
                .accessibilityHint(canAsk ? "Asks your watch to arm until you reach a safe place" : reason)
            if !canAsk || exchange.eventRequestFailed {
                Text(reason).font(.footnote).multilineTextAlignment(.center)
            }
        }
        .padding()
        .fullScreenCover(isPresented: Binding(get: { siren.isSounding }, set: { _ in })) {
            SirenView(siren: siren)
        }
        .task {
            ranging.onChange = { [liveActivity, exchange] in
                liveActivity.update(state: $0, distance: $1, watchState: Self.watchState(exchange))
            }
            ranging.onSample = { [readingLog] in readingLog.log(distance: $0, source: .uwb) }
            heartbeat.onBeat = { [readingLog] in readingLog.log(distance: nil, source: .ble) }
            exchange.onWatchReport = { [siren] in siren.receive($0, live: $1) }
            exchange.onWatchState = { [alarmHistory] in
                alarmHistory.watchStateChanged(to: $0)
                updateLiveActivity()
            }
            exchange.onIHaveIt = { [alarmHistory] in alarmHistory.iHaveIt(at: $0) }
            placeWatcher.onSafePlaceArrival = { [exchange] in exchange.publishSafePlaceArrival(at: $0) }
            #if DEBUG
            // Simulator evidence only: feeds the debug argument's state into the log.
            alarmHistory.watchStateChanged(to: Self.watchState(exchange).flatMap(PTPState.init(rawValue:)))
            // Simulator evidence only: the siren as a live, fresh Alarm would start it.
            let arguments = UserDefaults.standard.volatileDomain(forName: UserDefaults.argumentDomain)
            if arguments["demoSiren"] != nil {
                siren.receive(WatchReport(state: .alarm, sentAt: .now), live: true)
            }
            #endif
            exchange.publishHeartbeatID(Self.heartbeatID)
            SettingsView.publishAlertDistances(to: exchange)
            // Before onboarding, its pages start these so iOS asks for each permission after its reason.
            if onboarded { ranging.start(exchange: exchange) }
            exchange.start()
            if onboarded { heartbeat.start() }
        }
        .fullScreenCover(isPresented: .constant(!onboarded)) {
            OnboardingView(
                exchange: exchange, visitLearner: visitLearner, placeWatcher: placeWatcher,
                startBluetooth: { heartbeat.start() }, startRanging: { ranging.start(exchange: exchange) })
        }
        .onChange(of: ranging.isUnavailable, initial: true) { exchange.publishBluetoothOnly(ranging.isUnavailable) }
        .onChange(of: scenePhase, initial: true) {
            guard scenePhase == .active else { return }
            liveActivity.start()
            updateLiveActivity()
        }
    }
}

/// Full screen while the siren sounds. Only the owner's Face ID or passcode, or the watch, stops it.
private struct SirenView: View {
    let siren: Siren

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "exclamationmark.shield.fill").font(.system(size: 96))
            Text("PTP alarm").font(.largeTitle).bold()
            Text("This iPhone is away from its owner's Apple Watch.")
                .multilineTextAlignment(.center)
            Button("Stop siren") { Task { await siren.stopAsOwner() } }
                .buttonStyle(.borderedProminent)
                .tint(.white)
                .foregroundStyle(.red)
                .accessibilityHint("Asks for Face ID or the passcode")
        }
        .padding()
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.red)
        .interactiveDismissDisabled()
    }
}
