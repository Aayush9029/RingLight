import Foundation

struct LightSettings: Equatable {
    static let brightnessRange = 0.1...1.0
    static let temperatureRange = 2800.0...7000.0
    static let widthRange = 40.0...400.0

    enum Target: Equatable {
        case all
        case one(id: String, name: String)
    }

    var isOn = false
    var brightness = 0.85
    var temperature = 5200.0
    var width = 160.0
    var target = Target.all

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
        switch target {
        case .all: displays
        case let .one(id, _): displays.filter { $0.id == id }
        }
    }
}

extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
