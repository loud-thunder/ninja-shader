// Animated organic analog light leak shader

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let base = textureSampleLevel(input_tex, linear_sampler, in.uv, 0.0);
    let t = globals.time * params.speed;

    let p1 = vec2<f32>(0.05 + sin(t * 0.7) * 0.18, 0.5 + cos(t * 0.5) * 0.35);
    let p2 = vec2<f32>(0.95 + cos(t * 0.6) * 0.15, 0.3 + sin(t * 0.8) * 0.30);

    let g1 = exp(-length((in.uv - p1) * vec2<f32>(2.4, 1.1)) * 3.2);
    let g2 = exp(-length((in.uv - p2) * vec2<f32>(2.8, 1.3)) * 3.8);

    let pulse = 0.7 + 0.3 * sin(t * 1.9);
    let leak = (params.primary_color.rgb * g1 + params.secondary_color.rgb * g2) * params.intensity * pulse;

    // Screen blend for natural photographic glow
    let screened = vec3<f32>(1.0) - (vec3<f32>(1.0) - base.rgb) * (vec3<f32>(1.0) - clamp(leak, vec3<f32>(0.0), vec3<f32>(1.0)));
    return vec4<f32>(clamp(screened, vec3<f32>(0.0), vec3<f32>(1.0)), base.a);
}
