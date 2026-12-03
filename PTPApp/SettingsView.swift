import PTPCore
import StoreKit
import SwiftUI

/// The owner's settings, kept in the iPhone's UserDefaults. The alert distances also go to the watch, which uses
/// them from its next arm (ADR-0016).
struct SettingsView: View {
    static let alertDistanceKey = "alertDistance"
    static let eventAlertDistanceKey = "eventAlertDistance"
    static let promptNewAreasKey = "promptNewAreas"
    static let promptRiskyPlacesKey = "promptRiskyPlaces"
    static let sirenKey = "siren"
    private static let config = DetectionConfig.standard

    let exchange: TokenExchange
    let visitLearner: VisitLearner
    let placeWatcher: PlaceWatcher
    @State private var tipJar = TipJar()
    @AppStorage(alertDistanceKey) private var alertDistance = Double(config.alertDistance)
    @AppStorage(eventAlertDistanceKey) private var eventAlertDistance = Double(config.eventAlertDistance)
    @AppStorage(promptNewAreasKey) private var promptNewAreas = true
    @AppStorage(promptRiskyPlacesKey) private var promptRiskyPlaces = true
    @AppStorage(sirenKey) private var siren = true

    /// A prompt or the siren is on unless the owner turned it off.
    static func isOn(_ key: String) -> Bool {
        UserDefaults.standard.object(forKey: key) as? Bool ?? true
    }

    static func publishAlertDistances(to exchange: TokenExchange) {
        let defaults = UserDefaults.standard
        exchange.publishAlertDistances(
            alert: defaults.object(forKey: alertDistanceKey) as? Double ?? Double(config.alertDistance),
            event: defaults.object(forKey: eventAlertDistanceKey) as? Double ?? Double(config.eventAlertDistance))
    }

    /// Opens in Safari; PTP itself makes no network call (hard rule 1).
    static let privacyPolicy = URL(string: "https://github.com/lmadisha/ptp/blob/main/docs/PRIVACY.md")!

    var body: some View {
        Form {
            Section {
                distanceStepper("Normal", value: $alertDistance, range: Self.config.alertDistanceRange)
                distanceStepper("Event mode", value: $eventAlertDistance, range: Self.config.eventAlertDistanceRange)
            } header: {
                Text("Alert distance")
            } footer: {
                Text("The watch warns when your iPhone is farther than this. A change applies the next time it arms.")
            }

            Section("Ask to arm") {
                Toggle("In new areas", isOn: $promptNewAreas)
                Toggle("At risky places", isOn: $promptRiskyPlaces)
            }

            Section {
                Toggle("Sound a siren on this iPhone", isOn: $siren)
            } header: {
                Text("When the watch alarms")
            } footer: {
                Text("The watch alarms either way. The siren sounds only while PTP is running on this iPhone.")
            }

            Section {
                LabeledContent("Places learned", value: "\(visitLearner.areas) areas")
                if !visitLearner.isLearning {
                    Button(
                        visitLearner.needsSettings ? "Allow location “Always” in Settings" : "Learn places",
                        action: visitLearner.start)
                }
                Button("Delete learned places", role: .destructive, action: visitLearner.deleteAll)
                LabeledContent("Risky · Safe", value: "\(placeWatcher.riskyCount) · \(placeWatcher.safeCount)")
                Group {
                    Button("Mark here as risky") { placeWatcher.mark(.risky) }
                    Button("Mark here as safe") { placeWatcher.mark(.safe) }
                }
                .disabled(placeWatcher.isLocating || !visitLearner.isLearning)
                Button("Remove chosen places", role: .destructive, action: placeWatcher.deleteAll)
                    .disabled(placeWatcher.isLocating)
            } header: {
                Text("Places")
            } footer: {
                if let problem = placeWatcher.markProblem { Text(problem) }
            }

            if !tipJar.products.isEmpty {
                Section {
                    ForEach(tipJar.products) { product in
                        Button {
                            Task { await tipJar.buy(product) }
                        } label: {
                            LabeledContent(product.displayName, value: product.displayPrice)
                        }
                        .disabled(tipJar.isPurchasing)
                    }
                } header: {
                    Text("Support PTP")
                } footer: {
                    if tipJar.thanked {
                        Text("Thank you for supporting PTP.")
                    } else {
                        Text("PTP is free. A tip is optional and unlocks nothing.")
                    }
                }
            }

            Section {
                Link("Privacy policy", destination: Self.privacyPolicy)
            }
        }
        .navigationTitle("Settings")
        .task { await tipJar.load() }
        .onChange(of: [alertDistance, eventAlertDistance]) { Self.publishAlertDistances(to: exchange) }
    }

    private func distanceStepper(_ label: String, value: Binding<Double>, range: ClosedRange<Float>) -> some View {
        Stepper(
            value: value, in: Double(range.lowerBound)...Double(range.upperBound),
            step: Double(Self.config.ownerDistanceStep)
        ) {
            LabeledContent(label, value: "\(value.wrappedValue.formatted()) m")
        }
    }
}
