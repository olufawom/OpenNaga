import Foundation

/// Chooses which battery reading the Status section shows.
///
/// Through the HyperSpeed receiver the level comes from the Razer USB protocol.
/// Over Bluetooth that transport does not exist, so the reading comes from the
/// mouse's GATT Battery Service instead. Keeping the choice pure lets
/// `Scripts/test.sh` cover it without a radio.
enum BatteryStatus {
    static let unavailable = "Unavailable"

    /// True for any transport macOS reports as Bluetooth, including
    /// "Bluetooth Low Energy", which is what the Naga V2 HS reports.
    static func isBluetooth(_ transport: String?) -> Bool {
        guard let transport else { return false }
        return transport.lowercased().contains("bluetooth")
    }

    /// Only a plausible percentage is shown; anything else counts as no reading.
    private static func valid(_ level: Int?) -> Int? {
        guard let level, (0...100).contains(level) else { return nil }
        return level
    }

    /// The receiver's value wins on USB and the Bluetooth value wins over
    /// Bluetooth. Either stands in for the other when only one is present, so a
    /// transport change does not blank a reading that is still correct.
    static func level(usb: Int?, bluetooth: Int?, transport: String?) -> Int? {
        let usb = valid(usb), bluetooth = valid(bluetooth)
        return isBluetooth(transport) ? (bluetooth ?? usb) : (usb ?? bluetooth)
    }

    static func describe(usb: Int?, bluetooth: Int?, transport: String?) -> String {
        guard let level = level(usb: usb, bluetooth: bluetooth, transport: transport) else {
            return unavailable
        }
        return "\(level)%"
    }

    /// Bluetooth readings are only looked for while the mouse is on Bluetooth,
    /// so the radio stays idle when the receiver is in use.
    static func shouldMonitorBluetooth(connected: Bool, transport: String?) -> Bool {
        connected && isBluetooth(transport)
    }
}
