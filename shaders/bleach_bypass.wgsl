// Silver-retention bleach bypass shader

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let base = textureSampleLevel(input_tex, linear_sampler, in.uv, 0.0);
    let luma = dot(base.rgb, vec3<f32>(0.299, 0.587, 0.114));
    let gray = vec3<f32>(luma);

    // Overlay blend of luminance over base color
    let low = 2.0 * base.rgb * gray;
    let high = vec3<f32>(1.0) - 2.0 * (vec3<f32>(1.0) - base.rgb) * (vec3<f32>(1.0) - gray);
    let mask = step(vec3<f32>(0.5), base.rgb);
    var bypassed = mix(low, high, mask);

    // Apply contrast and residual saturation
    bypassed = clamp((bypassed - 0.5) * params.contrast + 0.5, vec3<f32>(0.0), vec3<f32>(1.0));
    let b_luma = dot(bypassed, vec3<f32>(0.299, 0.587, 0.114));
    bypassed = mix(vec3<f32>(b_luma), bypassed, params.saturation);

    let out_rgb = clamp(mix(base.rgb, bypassed, params.strength), vec3<f32>(0.0), vec3<f32>(1.0));
    return vec4<f32>(out_rgb, base.a);
}
