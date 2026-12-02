import CoreLocation
import Foundation
import Observation
import PTPStore
import UIKit
import UserNotifications

@MainActor
@Observable
final class PlaceWatcher: NSObject, CLLocationManagerDelegate {
    private(set) var riskyCount = 0
    private(set) var safeCount = 0
    private(set) var isLocating = false
    /// Why the last "Mark here" saved nothing, shown under the buttons.
    private(set) var markProblem: String?
    /// Since when the phone has been inside a safe place, or nil once it left them all, for the watch to end an
    /// Event (ADR-0019). Replayed when set, so an arrival from before, such as a background relaunch's, still goes.
    var onSafePlaceArrival: ((Date?) -> Void)? {
        didSet { onSafePlaceArrival?(safePlaceArrival) }
    }
    private var safePlaceArrival: Date?
    private var insideSafePlaces: Set<String> = []

    private let manager = CLLocationManager()
    private let config = StoreConfig.standard
    private let store: ChosenPlaceStore?
    private var pendingKind: ChosenPlaceKind?
    private var isRemoving = false
    private var monitor: CLMonitor?
    /// Background region events need an explicit Always session held while places are watched (iOS 18).
    private var serviceSession: CLServiceSession?
    private var monitorStartup: Task<Void, Never>?

    override init() {
        store = openStore("chosen-places.sqlite") { try ChosenPlaceStore(path: $0) }

        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        // Created at launch, so a background relaunch for a region event gets it back at once.
        if manager.authorizationStatus == .authorizedAlways {
            serviceSession = CLServiceSession(authorization: .always)
        }
        refreshCounts()
        // A CLMonitor makes iOS ask for location, so before the owner has answered it waits for the first mark
        // (onboarding asks after its reason, ADR-0017). Without permission there are no places to watch.
        if manager.authorizationStatus != .notDetermined { startMonitor() }
    }

    private func startMonitor() {
        let startup = Task { [weak self] in
            let monitor = await CLMonitor("PTPPlaces")  // Letters only: CLMonitor rejects "ptp-places" at launch.
            guard let self else { return }
            self.monitor = monitor
            guard let places = try? store?.places() else { return }
            let identifiers = Set(await monitor.identifiers)
            let storedIdentifiers = Set(places.map(identifier(for:)))
            for identifier in identifiers.subtracting(storedIdentifiers) {
                await monitor.remove(identifier)
            }
            for place in places where !identifiers.contains(identifier(for: place)) {
                await monitor.add(condition(for: place), identifier: identifier(for: place))
            }
        }
        monitorStartup = startup

        Task { [weak self] in
            await startup.value
            guard let monitor = self?.monitor else { return }
            do {
                for try await event in await monitor.events {
                    guard let self else { return }
                    guard !isRemoving, let places = try? store?.places(),
                        places.contains(where: { identifier(for: $0) == event.identifier })
                    else { continue }
                    if event.identifier.hasPrefix("safe-") {
                        safePlaceChanged(event.identifier, inside: event.state == .satisfied, at: event.date)
                    } else if event.state == .satisfied, SettingsView.isOn(SettingsView.promptRiskyPlacesKey) {
                        postRiskyPlacePrompt()
                    }
                }
            } catch {
                return
            }
        }
    }

    /// The arrival stands from entering the first safe place until leaving the last, so an old one can't end an
    /// Event somewhere else later (ADR-0019).
    private func safePlaceChanged(_ identifier: String, inside: Bool, at date: Date) {
        let wasInside = !insideSafePlaces.isEmpty
        if inside { insideSafePlaces.insert(identifier) } else { insideSafePlaces.remove(identifier) }
        guard wasInside != !insideSafePlaces.isEmpty else { return }
        safePlaceArrival = wasInside ? nil : date
        onSafePlaceArrival?(safePlaceArrival)
    }

    func mark(_ kind: ChosenPlaceKind) {
        guard !isLocating, !isRemoving, manager.authorizationStatus == .authorizedAlways else { return }
        if serviceSession == nil { serviceSession = CLServiceSession(authorization: .always) }
        if monitorStartup == nil { startMonitor() }
        pendingKind = kind
        markProblem = nil
        isLocating = true
        manager.requestLocation()
    }

    func deleteAll() {
        guard !isLocating, !isRemoving, let store, (try? store.deleteAll()) != nil else { return }
        isRemoving = true
        refreshCounts()
        insideSafePlaces = []
        safePlaceArrival = nil
        onSafePlaceArrival?(nil)
        Task { [weak self] in
            guard let self else { return }
            defer { isRemoving = false }
            await monitorStartup?.value
            guard let monitor else { return }
            for identifier in await monitor.identifiers {
                await monitor.remove(identifier)
            }
        }
    }

    func contains(latitude: Double, longitude: Double) -> Bool {
        (try? store?.place(containingLatitude: latitude, longitude: longitude)) != nil
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let latitude = locations.last?.coordinate.latitude
        let longitude = locations.last?.coordinate.longitude
        let uncertainty = locations.last?.horizontalAccuracy ?? -1
        Task { @MainActor [weak self] in
            guard let self, let kind = pendingKind else { return }
            pendingKind = nil
            defer { isLocating = false }
            // A negative accuracy means no fix; a coarse one could mark the wrong place.
            guard let latitude, let longitude, uncertainty >= 0, uncertainty <= config.chosenPlaceMaxUncertainty
            else {
                markProblem = "Couldn't get a precise location. Try again outdoors."
                return
            }
            await monitorStartup?.value
            guard let store else { return }
            let place: ChosenPlace
            do {
                place = try store.add(kind, latitude: latitude, longitude: longitude)
            } catch {
                markProblem = "Couldn't save this place. PTP keeps at most \(config.maxChosenPlaces); remove some first."
                return
            }
            refreshCounts()
            // Adding may have replaced a nearby place; stop watching it, and stop counting the phone inside it.
            let stored = Set(((try? store.places()) ?? []).map(identifier(for:)))
            let wasInside = !insideSafePlaces.isEmpty
            insideSafePlaces.formIntersection(stored)
            if wasInside, insideSafePlaces.isEmpty {
                safePlaceArrival = nil
                onSafePlaceArrival?(nil)
            }
            guard let monitor else { return }
            for old in await monitor.identifiers where !stored.contains(old) {
                await monitor.remove(old)
            }
            await monitor.add(condition(for: place), identifier: identifier(for: place), assuming: .satisfied)
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {
        Task { @MainActor [weak self] in
            guard let self, pendingKind != nil else { return }
            pendingKind = nil
            markProblem = "Couldn't get a precise location. Try again outdoors."
            isLocating = false
        }
    }

    private func refreshCounts() {
        guard let places = try? store?.places() else { return }
        riskyCount = places.count { $0.kind == .risky }
        safeCount = places.count - riskyCount
    }

    private func identifier(for place: ChosenPlace) -> String {
        "\(place.kind.rawValue)-\(place.id)"
    }

    private func condition(for place: ChosenPlace) -> CLMonitor.CircularGeographicCondition {
        CLMonitor.CircularGeographicCondition(
            center: CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude),
            radius: config.chosenPlaceRadius)
    }

    private func postRiskyPlacePrompt() {
        let content = UNMutableNotificationContent()
        content.title = "Risky place"
        content.body = "Arm PTP on your watch?"
        content.categoryIdentifier = "NEW_AREA"
        content.sound = .default
        let request = UNNotificationRequest(identifier: "risky-place", content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request, withCompletionHandler: nil)
    }
}
