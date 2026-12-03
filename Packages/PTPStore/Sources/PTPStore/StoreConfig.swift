import Foundation

/// Retention and place learning settings for the on-device stores (ADR-0005).
public struct StoreConfig: Sendable, Equatable {
    /// Alarm events older than this are deleted.
    public var alarmLogRetention: Duration
    /// Visits with a stored day older than this are deleted.
    public var placeRetention: Duration = .seconds(60 * 24 * 60 * 60)
    /// Width and height of an area cell in degrees.
    public var placeGridDegrees: Double = 0.0025
    /// Minimum distinct visit days within retention for an area to be familiar.
    public var newAreaMinVisits: Int = 3
    /// From the earliest stored visit day, how long every area counts as new (ADR-0003, ADR-0011).
    public var placeLearningPeriod: Duration = .seconds(14 * 24 * 60 * 60)
    /// Decimal places retained for chosen-place coordinates.
    public var chosenPlaceDecimals: Int = 3
    /// Radius of a chosen place in metres.
    public var chosenPlaceRadius: Double = 150
    /// Maximum number of chosen places stored and monitored.
    public var maxChosenPlaces: Int = 20
    /// A location fix less certain than this (metres) is not used to mark a place.
    public var chosenPlaceMaxUncertainty: Double = 100

    public static let standard = StoreConfig(alarmLogRetention: .seconds(30 * 24 * 60 * 60))
}

func seconds(_ duration: Duration) -> TimeInterval {
    let components = duration.components
    return TimeInterval(components.seconds) + TimeInterval(components.attoseconds) / 1e18
}
