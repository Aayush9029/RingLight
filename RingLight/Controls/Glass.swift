import SwiftUI

/// Liquid Glass on macOS 26 and later, and the system materials on macOS 14 and 15.
struct GlassGroup<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        if #available(macOS 26.0, *), SystemFeatures.glass {
            GlassEffectContainer(spacing: 0) { content }
        } else {
            content
        }
    }
}

extension View {
    @ViewBuilder func tile(cornerRadius: CGFloat, id: String, in namespace: Namespace.ID) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        if #available(macOS 26.0, *), SystemFeatures.glass {
            glassEffect(.regular.tint(.black.opacity(0.22)).interactive(), in: shape)
                .glassEffectID(id, in: namespace)
        } else {
            background {
                MaterialTile(cornerRadius: cornerRadius)
                shape.fill(.white.opacity(0.06))
                shape.strokeBorder(.white.opacity(0.16), lineWidth: 0.5)
            }
                .matchedGeometryEffect(id: id, in: namespace)
        }
    }
}

private struct MaterialTile: NSViewRepresentable {
    let cornerRadius: CGFloat

    func makeNSView(context _: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = .popover
        view.blendingMode = .behindWindow
        view.state = .active
        view.maskImage = Self.mask(cornerRadius: cornerRadius)
        return view
    }

    func updateNSView(_: NSVisualEffectView, context _: Context) {}

    private static func mask(cornerRadius: CGFloat) -> NSImage {
        let side = 2 * cornerRadius + 1
        let image = NSImage(size: NSSize(width: side, height: side), flipped: false) { bounds in
            NSBezierPath(roundedRect: bounds, xRadius: cornerRadius, yRadius: cornerRadius).fill()
            return true
        }
        image.capInsets = NSEdgeInsets(top: cornerRadius, left: cornerRadius, bottom: cornerRadius, right: cornerRadius)
        image.resizingMode = .stretch
        return image
    }
}
