#include <metal_stdlib>
using namespace metal;

struct LightUniforms {
    float4 light;
    float2 size;
    float width;
};

vertex float4 lightVertex(uint id [[vertex_id]]) {
    return float4(id == 1 ? 3.0 : -1.0, id == 2 ? 3.0 : -1.0, 0.0, 1.0);
}

static float roundedBox(float2 point, float2 halfSize, float radius) {
    float2 q = abs(point) - halfSize + radius;
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - radius;
}

fragment float4 lightFragment(float4 position [[position]], constant LightUniforms &uniforms [[buffer(0)]]) {
    float2 center = uniforms.size * 0.5;
    float2 opening = center - uniforms.width;
    float radius = min(uniforms.width * 0.9 + 24.0, min(opening.x, opening.y));
    float depth = roundedBox(position.xy - center, opening, radius) / uniforms.width;
    return uniforms.light * smoothstep(0.0, 0.72, depth);
}
