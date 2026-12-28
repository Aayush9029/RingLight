import AppKit
import QuartzCore

/// Draws the light only when it changes. A still light uses no GPU time.
final class LightView: NSView {
    var settings = LightSettings() {
        didSet { if settings != oldValue { drawIfNeeded() } }
    }

    private let metalLayer = CAMetalLayer()
    private var link: CADisplayLink?
    private var fade: Fade?
    private var level = 0.0
    private var settlesAt = 0.0
    private var drawn: LightUniforms?

    private struct Fade {
        let from, to, start, duration: Double
        let completion: () -> Void
    }

    init() {
        super.init(frame: .zero)
        metalLayer.device = LightRenderer.shared?.device
        metalLayer.pixelFormat = LightRenderer.pixelFormat
        metalLayer.colorspace = CGColorSpace(name: CGColorSpace.extendedLinearSRGB)
        metalLayer.wantsExtendedDynamicRangeContent = true
        metalLayer.isOpaque = false
        // The light has no hard edges, so one pixel for each point is enough on Retina displays.
        metalLayer.contentsScale = 1
        wantsLayer = true
        setAccessibilityElement(false)
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) { fatalError() }

    override func makeBackingLayer() -> CALayer { metalLayer }

    override func setFrameSize(_ size: NSSize) {
        super.setFrameSize(size)
        metalLayer.drawableSize = size
        drawIfNeeded()
    }

    func fade(to target: Double, completion: @escaping () -> Void = {}) {
        fade = Fade(from: level, to: target, start: CACurrentMediaTime(), duration: target > level ? 0.35 : 0.25, completion: completion)
        // A display needs a moment to raise its peak brightness after bright content appears.
        settlesAt = CACurrentMediaTime() + 3
        startLink()
    }

    func displayChanged() {
        settlesAt = CACurrentMediaTime() + 3
        startLink()
    }

    func stop() {
        link?.invalidate()
        link = nil
        fade = nil
    }

    private func startLink() {
        guard link == nil else { return }
        link = displayLink(target: self, selector: #selector(step))
        link?.add(to: .main, forMode: .common)
    }

    @objc private func step() {
        let now = CACurrentMediaTime()
        if let fade {
            let progress = ((now - fade.start) / fade.duration).clamped(to: 0...1)
            level = fade.from + (fade.to - fade.from) * progress * progress * (3 - 2 * progress)
            if progress == 1 {
                self.fade = nil
                fade.completion()
            }
        }
        drawIfNeeded()
        if fade == nil, now > settlesAt {
            link?.invalidate()
            link = nil
        }
    }

    private func drawIfNeeded() {
        guard let renderer = LightRenderer.shared, let screen = window?.screen, bounds.width > 0, bounds.height > 0 else { return }
        let uniforms = LightUniforms(
            settings: settings,
            size: SIMD2(bounds.width, bounds.height),
            headroom: screen.maximumExtendedDynamicRangeColorComponentValue,
            level: level
        )
        guard uniforms != drawn, let drawable = metalLayer.nextDrawable() else { return }
        let pass = MTLRenderPassDescriptor()
        pass.colorAttachments[0].texture = drawable.texture
        pass.colorAttachments[0].loadAction = .dontCare
        pass.colorAttachments[0].storeAction = .store
        guard let buffer = renderer.queue.makeCommandBuffer(),
              let encoder = buffer.makeRenderCommandEncoder(descriptor: pass)
        else { return }
        withUnsafeBytes(of: uniforms) { encoder.setFragmentBytes($0.baseAddress!, length: MemoryLayout<LightUniforms>.stride, index: 0) }
        encoder.setRenderPipelineState(renderer.pipeline)
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        encoder.endEncoding()
        buffer.present(drawable)
        buffer.commit()
        drawn = uniforms
    }
}
