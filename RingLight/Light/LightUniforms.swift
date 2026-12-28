import simd

/// Must match `LightUniforms` in `LightShader.metal`.
struct LightUniforms: Equatable {
    /// Premultiplied linear color, and the opacity in `w`.
    var light: SIMD4<Float>
    var size: SIMD2<Float>
    var width: Float

    static let maximumHeadroom = 4.0

    /// - Parameters:
    ///   - headroom: How much brighter than white the display can go now. The color never exceeds it,
    ///     because a clipped channel would turn warm light white.
    ///   - level: 0 to 1 while the light fades in or out.
    init(settings: LightSettings, size: SIMD2<Double>, headroom: Double, level: Double) {
        let color = LightColor(temperature: settings.temperature)
        let opacity = settings.brightness * level
        let gain = pow(headroom.clamped(to: 1...Self.maximumHeadroom), settings.brightness) * opacity
        light = SIMD4(SIMD4(color.red * gain, color.green * gain, color.blue * gain, opacity))
        self.size = SIMD2(size)
        width = Float(min(settings.width, 0.42 * min(size.x, size.y)))
    }
}
