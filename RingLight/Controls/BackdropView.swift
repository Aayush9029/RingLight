import AppKit

/// Blurs the desktop behind the tiles, and fades out toward every side.
final class BackdropView: NSVisualEffectView {
    override init(frame: NSRect) {
        super.init(frame: frame)
        material = .fullScreenUI
        blendingMode = .behindWindow
        state = .active
        maskImage = Self.mask(feather: ControlMetrics.sideMargin)
        setAccessibilityElement(false)
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) { fatalError() }

    private static func mask(feather: CGFloat) -> NSImage {
        let side = 2 * feather + 1
        let image = NSImage(size: NSSize(width: side, height: side), flipped: false) { bounds in
            let stops = stride(from: 0.0, through: 1, by: 0.1).map { $0 }
            let colors = stops.map { NSColor.black.withAlphaComponent(1 - $0 * $0 * (3 - 2 * $0)) }
            NSGradient(colors: colors, atLocations: stops.map { CGFloat($0) }, colorSpace: .deviceRGB)?
                .draw(fromCenter: NSPoint(x: bounds.midX, y: bounds.midY), radius: 0,
                      toCenter: NSPoint(x: bounds.midX, y: bounds.midY), radius: feather)
            return true
        }
        image.capInsets = NSEdgeInsets(top: feather, left: feather, bottom: feather, right: feather)
        image.resizingMode = .stretch
        return image
    }
}
