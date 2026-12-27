// Log-polar Droste spiral warp shader

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let base = textureSampleLevel(input_tex, linear_sampler, in.uv, 0.0);
    let p = in.uv - vec2<f32>(0.5);
    let r = max(length(p), 0.001);
    let a = atan2(p.y, p.x);

    let swirl_a = a + params.twist * log(r * 2.0 + 0.1) + globals.time * params.zoom_speed * 0.4;
    let ring_r = fract(r * 1.4 - globals.time * params.zoom_speed * 0.15) * 0.55;
    let spiral_uv = clamp(vec2<f32>(cos(swirl_a), sin(swirl_a)) * ring_r + vec2<f32>(0.5), vec2<f32>(0.0), vec2<f32>(1.0));
    let warped = textureSampleLevel(input_tex, linear_sampler, spiral_uv, 0.0);
    return vec4<f32>(mix(base.rgb, warped.rgb, params.mix_amount), base.a);
}
