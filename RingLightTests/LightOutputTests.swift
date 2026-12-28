import Testing

struct LightOutputTests {
    private func output(_ change: (inout LightSettings) -> Void = { _ in }, headroom: Double = 1, level: Double = 1) -> LightUniforms {
        var settings = LightSettings()
        change(&settings)
        return LightUniforms(settings: settings, size: SIMD2(1440, 870), headroom: headroom, level: level)
    }

    @Test(arguments: [1.0, 2.0, 16.0])
    func warmLightNeverClipsToWhite(headroom: Double) {
        let warm = output({ $0.temperature = 2800; $0.brightness = 1 }, headroom: headroom).light
        #expect(Double(warm.x) <= headroom + 1e-6)
        #expect(warm.x > warm.y * 1.5)
        #expect(warm.y > warm.z * 1.5)
    }

    @Test func warmthChangesTheColor() {
        let warm = LightColor(temperature: 2800), cool = LightColor(temperature: 7000)
        #expect(warm.red == 1 && warm.blue < 0.2)
        #expect(cool.blue == 1 && cool.red > 0.85)
    }

    @Test func brightnessRisesAllTheWay() {
        for headroom in [1.0, 4.0] {
            let levels = stride(from: 0.1, through: 1, by: 0.1).map { value in output({ $0.brightness = value }, headroom: headroom).light.x }
            #expect(zip(levels, levels.dropFirst()).allSatisfy { $0 < $1 })
        }
    }

    @Test func aFadedLightIsClear() {
        #expect(output(level: 0).light == .zero)
    }

    @Test func aWideRingLeavesAnOpening() {
        let uniforms = output { $0.width = 400 }
        #expect(uniforms.width * 2 < 870 * 0.85)
        #expect(output { $0.width = 160 }.width == 160)
    }

    @Test func theUniformsMatchTheShader() {
        #expect(MemoryLayout<LightUniforms>.stride == 32)
        #expect(MemoryLayout<LightUniforms>.offset(of: \.size) == 16)
        #expect(MemoryLayout<LightUniforms>.offset(of: \.width) == 24)
    }
}
