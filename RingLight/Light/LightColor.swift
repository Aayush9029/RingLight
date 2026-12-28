import Foundation

/// The color of the light in linear sRGB. The strongest channel is 1.
struct LightColor: Equatable {
    let red, green, blue: Double

    /// Tanner Helland's fit of the black-body curve, for 1900 K to 40000 K.
    init(temperature: Double) {
        let t = temperature / 100
        let encoded = t <= 66
            ? (255, 99.4708025861 * log(t) - 161.1195681661, 138.5177312231 * log(t - 10) - 305.0447927307)
            : (329.698727446 * pow(t - 60, -0.1332047592), 288.1221695283 * pow(t - 60, -0.0755148492), 255)
        red = Self.linear(encoded.0 / 255)
        green = Self.linear(encoded.1 / 255)
        blue = Self.linear(encoded.2 / 255)
    }

    private static func linear(_ value: Double) -> Double {
        let value = value.clamped(to: 0...1)
        return value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
    }
}
