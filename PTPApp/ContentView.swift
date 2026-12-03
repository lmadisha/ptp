import PTPCore
import SwiftUI

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var ranging = Ranging()
    @State private var liveActivity = LiveActivityController()
    @State private var heartbeat = HeartbeatSender(sessionID: PTPApp.heartbeatID)
    @AppStorage(OnboardingView.finishedKey) private var onboarded = false
    let exchange: TokenExchange
    let alarmHistory: AlarmHistory
    let siren: Siren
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
        let state = Self.watchState(exchange)
        let watchState = state.flatMap(PTPState.init(rawValue:))
        let (symbol, tint) = Self.watchStatusAppearance(watchState)
        // The phone can ask the watch to arm, never to disarm (ADR-0008).
        let canAsk = exchange.isReachable && watchState == .disarmed
        let reason =
            exchange.eventRequestFailed
            ? "The watch didn't get the request. Open PTP on your watch and try again."
            : watchState == .disarmed || watchState == nil
                ? "Open PTP on your watch to start an event from here."
                : "An event can be started when the watch is disarmed."

        return List {
            Section {
                VStack(spacing: 8) {
                    Image(systemName: symbol)
                        .font(.system(size: 56))
                        .foregroundStyle(tint)
                        .accessibilityHidden(true)
                    Text("Watch: \(state?.capitalized ?? "no state received")")
                        .font(.title2.bold())
                    Text(ranging.distanceMeters.map { String(format: "%.1f m", $0) } ?? "—")
                        .font(.system(.largeTitle, design: .rounded).monospacedDigit().bold())
                    Text("Your watch alarms if your iPhone is left behind.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    if ranging.isUnavailable || exchange.peerIsBluetoothOnly {
                        Text("Bluetooth only · less precise. PTP judges by signal strength, so it may warn later, or while the phone is close.")
                            .font(.footnote).foregroundStyle(.orange)
                    }
                }
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.vertical)
                .accessibilityElement(children: .combine)
            }

            Section {
                ForEach(DetectionConfig.standard.eventDurations, id: \.self) { duration in
                    Button {
                        exchange.requestEvent(for: duration)
                    } label: {
                        Label("Event \(duration.formatted(.units(allowed: [.hours], width: .wide)))", systemImage: "timer")
                            .foregroundStyle(canAsk ? AnyShapeStyle(.tint) : AnyShapeStyle(.tertiary))
                    }
                    .disabled(!canAsk)
                    .accessibilityHint(canAsk ? "Asks your watch to arm for this long" : reason)
                }
                Button {
                    exchange.requestEvent(for: DetectionConfig.standard.eventUntilHomeLimit)
                } label: {
                    Label("Event until home", systemImage: "house")
                        .foregroundStyle(canAsk ? AnyShapeStyle(.tint) : AnyShapeStyle(.tertiary))
                }
                .disabled(!canAsk)
                .accessibilityHint(canAsk ? "Asks your watch to arm until you reach a safe place" : reason)
            } header: {
                Text("Start an event")
            } footer: {
                if !canAsk || exchange.eventRequestFailed {
                    Text(reason).font(.footnote)
                }
            }

            Section {
                NavigationLink {
                    SettingsView(exchange: exchange, visitLearner: visitLearner, placeWatcher: placeWatcher)
                } label: {
                    Label("Settings", systemImage: "gearshape")
                }
                ShareLink("Export alarm log", item: AlarmLogExport(), preview: SharePreview("PTP alarm log"))
                    .disabled(alarmHistory.count == 0)
            }

            Section {
                DisclosureGroup("Diagnostics") {
                    Group {
                        Text(exchange.linkStatus)
                        Text(ranging.state)
                        Text(heartbeat.state)
                        Text("Log: \(readingLog.rows) rows")
                        Text("Alarm log: \(alarmHistory.count) events")
                    }
                    .font(.footnote)
                }
            }
        }
        .navigationTitle("PTP")
        .fullScreenCover(isPresented: Binding(get: { siren.isSounding }, set: { _ in })) {
            SirenView(siren: siren)
        }
        .task {
            ranging.onChange = { [liveActivity, exchange] in
                liveActivity.update(state: $0, distance: $1, watchState: Self.watchState(exchange))
            }
            ranging.onSample = { [readingLog] in readingLog.log(distance: $0, source: .uwb) }
            heartbeat.onBeat = { [readingLog] in readingLog.log(distance: nil, source: .ble) }
            // A callback, not `.onChange`, so the Lock Screen turns red while the phone is locked. `PTPApp` logs it.
            let logWatchState = exchange.onWatchState
            exchange.onWatchState = {
                logWatchState?($0)
                updateLiveActivity()
            }
            // Again here: a launch before the first unlock may have read no settings. Unchanged values aren't resent.
            SettingsView.publishAlertDistances(to: exchange)
            #if DEBUG
            // Simulator evidence only: feeds the debug argument's state into the log.
            alarmHistory.watchStateChanged(to: Self.watchState(exchange).flatMap(PTPState.init(rawValue:)))
            // Simulator evidence only: the siren as a live, fresh Alarm would start it.
            let arguments = UserDefaults.standard.volatileDomain(forName: UserDefaults.argumentDomain)
            if arguments["demoSiren"] != nil {
                siren.receive(WatchReport(state: .alarm, sentAt: .now), live: true)
            }
            #endif
            // Before onboarding, its pages start these so iOS asks for each permission after its reason.
            if onboarded { ranging.start(exchange: exchange) }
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
            siren.resume()
        }
    }

    private static func watchStatusAppearance(_ state: PTPState?) -> (symbol: String, tint: Color) {
        switch state {
        case nil: ("applewatch.slash", .secondary)
        case .disarmed: ("shield", .secondary)
        case .armed: ("checkmark.shield.fill", .green)
        case .warning: ("exclamationmark.shield.fill", .orange)
        case .alarm: ("exclamationmark.shield.fill", .accentColor)
        case .lost: ("iphone.slash", .accentColor)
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
                .foregroundStyle(Color.accentColor)
                .accessibilityHint("Asks for Face ID or the passcode")
        }
        .padding()
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.accentColor)
        .interactiveDismissDisabled()
    }
}
