import Foundation

enum BatteryStatusTests {
    struct Failure: Error, CustomStringConvertible {
        let description: String
    }

    static func run() throws -> Int {
        var count = 0
        func check(_ condition: @autoclosure () -> Bool, _ message: String) throws {
            guard condition() else { throw Failure(description: message) }
            count += 1
        }

        // macOS reports the Naga V2 HS as "Bluetooth Low Energy" and the receiver as "USB".
        try check(BatteryStatus.isBluetooth("Bluetooth Low Energy"), "Low Energy counts as Bluetooth")
        try check(BatteryStatus.isBluetooth("Bluetooth"), "Classic Bluetooth counts as Bluetooth")
        try check(!BatteryStatus.isBluetooth("USB"), "The receiver is not Bluetooth")
        try check(!BatteryStatus.isBluetooth(nil), "An unknown transport is not Bluetooth")

        // Over Bluetooth the GATT reading is the live one.
        try check(BatteryStatus.describe(usb: nil, bluetooth: 98, transport: "Bluetooth Low Energy") == "98%",
                  "Bluetooth battery is shown when the receiver cannot report")
        try check(BatteryStatus.level(usb: 40, bluetooth: 98, transport: "Bluetooth Low Energy") == 98,
                  "Bluetooth wins over a stale receiver reading on Bluetooth")
        // Through the receiver the USB protocol is authoritative.
        try check(BatteryStatus.level(usb: 40, bluetooth: 98, transport: "USB") == 40,
                  "The receiver wins on USB")
        try check(BatteryStatus.level(usb: nil, bluetooth: 98, transport: "USB") == 98,
                  "A known level is not blanked by a transport without its own reading")

        // No reading at all stays explicit rather than showing a wrong number.
        try check(BatteryStatus.describe(usb: nil, bluetooth: nil, transport: "Bluetooth Low Energy") == "Unavailable",
                  "No reading reports Unavailable")
        try check(BatteryStatus.describe(usb: nil, bluetooth: nil, transport: nil) == BatteryStatus.unavailable,
                  "Unavailable is the shared placeholder")

        // Out-of-range values are rejected rather than displayed.
        for bad in [-1, 101, 255] {
            try check(BatteryStatus.level(usb: bad, bluetooth: nil, transport: "USB") == nil,
                      "Implausible level \(bad) is ignored")
        }
        try check(BatteryStatus.level(usb: 0, bluetooth: nil, transport: "USB") == 0, "Zero percent is a real reading")
        try check(BatteryStatus.level(usb: 100, bluetooth: nil, transport: "USB") == 100, "Full charge is a real reading")

        // The radio is only engaged while the mouse is on Bluetooth.
        try check(BatteryStatus.shouldMonitorBluetooth(connected: true, transport: "Bluetooth Low Energy"),
                  "A connected Bluetooth mouse is monitored")
        try check(!BatteryStatus.shouldMonitorBluetooth(connected: true, transport: "USB"),
                  "The receiver never starts a Bluetooth session")
        try check(!BatteryStatus.shouldMonitorBluetooth(connected: false, transport: "Bluetooth Low Energy"),
                  "No monitoring without a mouse")
        return count
    }
}
