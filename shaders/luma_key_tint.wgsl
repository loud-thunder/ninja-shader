// Selective luminance-band tinting shader

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let base = textureSampleLevel(input_tex, linear_sampler, in.uv, 0.0);
    let y = dot(base.rgb, vec3<f32>(0.299, 0.587, 0.114));
    let dist = abs(y - params.target_luma);
    let mask = 1.0 - smoothstep(0.0, params.band_width, dist);
    let tinted = mix(base.rgb, base.rgb * params.tint_color.rgb * 1.4, mask * params.strength);
    return vec4<f32>(clamp(tinted, vec3<f32>(0.0), vec3<f32>(1.0)), base.a);
}
