import PTPCore
import Testing

@Test func readingRowUsesExpectedCSVColumns() {
    #expect(ReadingRow.csvHeader == "t_ms,distance_m,source,app_state,battery_pct,rssi_dbm")
}

@Test func readingRowFormatsDistanceToTwoDecimalPlaces() {
    let row = ReadingRow(
        tMs: 1_700_000_000_123, distanceMeters: 2.5, source: .uwb,
        appState: "active", batteryPercent: 87)

    #expect(row.csvLine == "1700000000123,2.50,uwb,active,87,")
}

@Test func readingRowLeavesMissingDistanceAndBatteryBlank() {
    let row = ReadingRow(
        tMs: 1_700_000_000_456, distanceMeters: nil, source: .ble,
        appState: "background", batteryPercent: nil)

    #expect(row.csvLine == "1700000000456,,ble,background,,")
}

@Test func readingRowWritesSignalStrengthLast() {
    let row = ReadingRow(
        tMs: 1_700_000_000_789, distanceMeters: nil, source: .ble,
        appState: "background", batteryPercent: 64, rssi: -72)

    #expect(row.csvLine == "1700000000789,,ble,background,64,-72")
}

@Test func readingRowReadsBackWhatItWrites() {
    let row = ReadingRow(
        tMs: 1_234, distanceMeters: 7.25, source: .uwb, appState: "inactive", batteryPercent: 55, rssi: -81)
    #expect(ReadingRow(csvLine: Substring(row.csvLine)) == row)
    #expect(ReadingRow(csvLine: "1234,,ble,background,,") == ReadingRow(
        tMs: 1_234, distanceMeters: nil, source: .ble, appState: "background", batteryPercent: nil))
}

@Test func readingRowReadsLogsWrittenBeforeTheSignalColumn() {
    #expect(ReadingRow(csvLine: "5,1.50,uwb,active,90")?.distanceMeters == 1.5)
}

@Test func readingRowRejectsALineItCannotRead() {
    #expect(ReadingRow(csvLine: "t_ms,distance_m,source,app_state,battery_pct,rssi_dbm") == nil)
    #expect(ReadingRow(csvLine: "5,1.50,wifi,active,90,") == nil)
    #expect(ReadingRow(csvLine: "5,1.50") == nil)
}
