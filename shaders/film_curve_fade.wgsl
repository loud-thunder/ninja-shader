// Matte film curve and faded black lift shader

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let base = textureSampleLevel(input_tex, linear_sampler, in.uv, 0.0);
    var c = clamp(base.rgb, vec3<f32>(0.0), vec3<f32>(1.0));

    // Smoothstep S-curve blend
    let scurve = c * c * (3.0 - 2.0 * c);
    c = mix(c, scurve, params.s_curve);

    // Remap black floor and highlight ceiling
    c = mix(vec3<f32>(params.black_lift), vec3<f32>(params.highlight_rolloff), c);

    // Gentle saturation control
    let luma = dot(c, vec3<f32>(0.299, 0.587, 0.114));
    c = clamp(mix(vec3<f32>(luma), c, params.saturation), vec3<f32>(0.0), vec3<f32>(1.0));

    return vec4<f32>(c, base.a);
}
