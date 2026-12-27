// 3x3 RGB Channel Mixer shader

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let base = textureSampleLevel(input_tex, linear_sampler, in.uv, 0.0);
    let r = dot(base.rgb, params.red_row);
    let g = dot(base.rgb, params.green_row);
    let b = dot(base.rgb, params.blue_row);
    let mixed = clamp(vec3<f32>(r, g, b), vec3<f32>(0.0), vec3<f32>(1.0));
    let out_rgb = mix(base.rgb, mixed, params.strength);
    return vec4<f32>(out_rgb, base.a);
}
