import AppKit
import SwiftUI

/// A clear window that holds the glass tiles and the soft blur behind them.
final class ControlPanel: NSPanel {
    private static let screenMargin: CGFloat = 14
    private let closeControls: () -> Void

    init(model: LightModel, close: @escaping () -> Void) {
        closeControls = close
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        isReleasedWhenClosed = false
        hidesOnDeactivate = false
        animationBehavior = .none
        level = .popUpMenu
        collectionBehavior = [.canJoinAllSpaces, .canJoinAllApplications, .fullScreenAuxiliary, .transient, .ignoresCycle]
        title = "RingLight"
        // Control Center is dark in both system appearances. White on dark glass also stays readable over the light.
        appearance = NSAppearance(named: .darkAqua)

        let hosting = NSHostingView(rootView: ControlsView(model: model, close: close))
        hosting.sizingOptions = [.intrinsicContentSize]
        let size = hosting.fittingSize
        let content = NSView(frame: NSRect(origin: .zero, size: size))
        let backdrop = BackdropView(frame: content.bounds)
        for view in [backdrop, hosting] {
            view.frame = content.bounds
            view.autoresizingMask = [.width, .height]
            content.addSubview(view)
        }
        contentView = content
        setContentSize(size)
    }

    override var canBecomeKey: Bool { true }

    override func cancelOperation(_: Any?) {
        closeControls()
    }

    override func resignKey() {
        super.resignKey()
        closeControls()
    }

    /// AppKit would push the clear margins of the panel back onto the screen.
    override func constrainFrameRect(_ frame: NSRect, to _: NSScreen?) -> NSRect {
        frame
    }

    func show(on screen: NSScreen, below itemX: CGFloat) {
        let reach = ControlMetrics.gridWidth / 2 + Self.screenMargin
        let center = min(max(itemX, screen.frame.minX + reach), screen.frame.maxX - reach)
        setFrameOrigin(NSPoint(x: (center - frame.width / 2).rounded(), y: screen.lightFrame.maxY - frame.height))
        alphaValue = 0
        makeKeyAndOrderFront(nil)
        fade(to: 1, duration: 0.2)
    }

    func hide() {
        ignoresMouseEvents = true
        fade(to: 0, duration: 0.25) { [weak self] in self?.close() }
    }

    private func fade(to alpha: CGFloat, duration: Double, completion: @escaping @MainActor () -> Void = {}) {
        NSAnimationContext.runAnimationGroup { context in
            context.duration = duration
            context.timingFunction = CAMediaTimingFunction(name: .easeOut)
            animator().alphaValue = alpha
        } completionHandler: {
            MainActor.assumeIsolated(completion)
        }
    }
}
