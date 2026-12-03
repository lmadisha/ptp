import SwiftUI

@main
struct PTPApp: App {
    /// This launch's heartbeat session ID, published to the watch here and served by the view's `HeartbeatSender`.
    static let heartbeatID = UUID()

    @State private var visitLearner: VisitLearner
    @State private var placeWatcher: PlaceWatcher
    @State private var exchange: TokenExchange
    @State private var alarmHistory: AlarmHistory
    @State private var siren: Siren

    init() {
        TipJar.listen()
        let learner = VisitLearner()
        let watcher = PlaceWatcher()
        let exchange = TokenExchange()
        let alarmHistory = AlarmHistory()
        let siren = Siren()
        // Wired and started here, not in a view: a background relaunch for a visit or a region event never builds
        // the view. Every callback is set before the link starts, so nothing it delivers at once is dropped.
        learner.isInChosenPlace = watcher.contains(latitude:longitude:)
        exchange.onWatchReport = { siren.receive($0, live: $1) }
        exchange.onWatchState = { alarmHistory.watchStateChanged(to: $0, at: exchange.lastReport?.sentAt ?? .now) }
        exchange.onIHaveIt = { alarmHistory.iHaveIt(at: $0) }
        watcher.onSafePlaceArrival = { exchange.publishSafePlaceArrival(at: $0) }
        exchange.publishHeartbeatID(Self.heartbeatID)
        SettingsView.publishAlertDistances(to: exchange)
        exchange.start()

        _visitLearner = State(initialValue: learner)
        _placeWatcher = State(initialValue: watcher)
        _exchange = State(initialValue: exchange)
        _alarmHistory = State(initialValue: alarmHistory)
        _siren = State(initialValue: siren)
    }

    var body: some Scene {
        WindowGroup {
            ContentView(
                exchange: exchange, alarmHistory: alarmHistory, siren: siren, visitLearner: visitLearner,
                placeWatcher: placeWatcher)
        }
    }
}
