import CoreGraphics
import Foundation

/// Side-button targets on the bundled mouse photographs.
///
/// Coordinates belong to the bundled images and remain proportional on resize.
/// The type stays free of SwiftUI so `Scripts/test.sh` can check the hit
/// testing without Xcode, which the SwiftUI macro plugin needs. `UI/`
/// draws these points through its own `Shape`.
struct MouseHotspot: Identifiable {
    let id: Int
    let points: [CGPoint]

    static func sideButton(at point: CGPoint, imageSize: CGSize) -> Int? {
        guard imageSize.width > 0, imageSize.height > 0 else { return nil }
        return side.first { $0.contains(point, imageSize: imageSize) }?.id
    }

    /// Ray casting against the quad scaled to `imageSize`. The targets are
    /// simple quads, so this agrees with the filled path the view draws.
    func contains(_ point: CGPoint, imageSize: CGSize) -> Bool {
        guard points.count > 2 else { return false }
        let scaled = points.map { CGPoint(x: $0.x * imageSize.width, y: $0.y * imageSize.height) }
        var inside = false
        var previous = scaled.count - 1
        for current in scaled.indices {
            let a = scaled[current], b = scaled[previous]
            // Only edges straddling the ray matter, so b.y - a.y is never 0 here.
            if (a.y > point.y) != (b.y > point.y) {
                let crossing = a.x + (point.y - a.y) / (b.y - a.y) * (b.x - a.x)
                if point.x < crossing { inside.toggle() }
            }
            previous = current
        }
        return inside
    }

    static let side: [MouseHotspot] = [
        .key(1, [(122,648),(166,626),(183,697),(133,716)]),
        .key(2, [(168,623),(219,599),(240,678),(186,698)]),
        .key(3, [(222,596),(289,567),(319,648),(243,678)]),
        .key(4, [(129,745),(171,723),(184,792),(138,811)]),
        .key(5, [(175,721),(235,697),(249,777),(187,794)]),
        .key(6, [(238,694),(307,671),(339,749),(252,776)]),
        .key(7, [(132,840),(177,818),(186,888),(144,908)]),
        .key(8, [(180,817),(238,793),(254,870),(190,891)]),
        .key(9, [(241,791),(317,767),(348,844),(256,872)]),
        .key(10, [(141,938),(184,918),(193,988),(153,1006)]),
        .key(11, [(187,914),(242,895),(257,969),(195,990)]),
        .key(12, [(245,891),(319,871),(345,943),(259,967)])
    ]

    private static func key(_ id: Int, _ pairs: [(Double, Double)]) -> MouseHotspot {
        MouseHotspot(id: id, points: pairs.map { CGPoint(x: $0.0 / 1024, y: $0.1 / 1536) })
    }
}
