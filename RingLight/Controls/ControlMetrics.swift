import SwiftUI

/// The sizes of Control Center in macOS 26.
enum ControlMetrics {
    static let unit: CGFloat = 64
    static let gap: CGFloat = 12
    static let disk: CGFloat = 36
    static let inset: CGFloat = 14
    static let gridWidth = 4 * unit + 3 * gap
    static let topMargin: CGFloat = 10
    static let sideMargin: CGFloat = 150
    static let sliderRadius: CGFloat = 24
    static let detail = Color.white.opacity(0.7)
    /// A fixed color, because glass washes out the system colors on a white disk.
    static let active = Color(.sRGB, red: 1, green: 0.5, blue: 0.04)
}
