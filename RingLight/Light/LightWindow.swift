import AppKit

final class LightWindow: NSPanel {
    private let light = LightView()

    init() {
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        contentView = light
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        ignoresMouseEvents = true
        isReleasedWhenClosed = false
        hidesOnDeactivate = false
        animationBehavior = .none
        // Above every app window, and below the Dock, the menu bar and the controls.
        level = NSWindow.Level(Int(CGWindowLevelForKey(.dockWindow)) - 1)
        collectionBehavior = [.canJoinAllSpaces, .canJoinAllApplications, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        setAccessibilityElement(false)
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }

    func show(_ settings: LightSettings, on screen: NSScreen) {
        if frame != screen.lightFrame { setFrame(screen.lightFrame, display: false) }
        light.settings = settings
        light.displayChanged()
        guard !isShowing else { return }
        isShowing = true
        orderFrontRegardless()
        light.fade(to: 1)
    }

    func dismiss(completion: @escaping () -> Void) {
        guard isShowing else { return }
        isShowing = false
        light.fade(to: 0) { [weak self] in
            self?.remove()
            completion()
        }
    }

    func remove() {
        light.stop()
        close()
    }

    private var isShowing = false
}
