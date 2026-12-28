import Foundation

struct LightSettings: Equatable {
    static let brightnessRange = 0.1...1.0
    static let temperatureRange = 2800.0...7000.0
    static let widthRange = 40.0...400.0

    var isOn = false
    var brightness = 0.85
    var temperature = 5200.0
    var width = 160.0

    /// Empty follows all screens. Explicit selections survive disconnects, keyed by display UUID.
    var selectedDisplays: [String: String] = [:]

    /// 0 is the coolest light and 1 is the warmest.
    var warmth: Double {
        get {
            let range = Self.temperatureRange
            return (range.upperBound - temperature) / (range.upperBound - range.lowerBound)
        }
        set {
            let range = Self.temperatureRange
            temperature = (range.upperBound - newValue * (range.upperBound - range.lowerBound)).clamped(to: range)
        }
    }

    func targets(in displays: [Display]) -> [Display] {
        selectedDisplays.isEmpty ? displays : displays.filter { selectedDisplays[$0.id] != nil }
    }

    mutating func toggle(_ display: Display) {
        if selectedDisplays.removeValue(forKey: display.id) == nil {
            selectedDisplays[display.id] = display.name
        }
    }
}

extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
