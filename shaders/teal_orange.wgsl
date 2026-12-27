// Teal & Orange cinematic color grading shader

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let base = textureSampleLevel(input_tex, linear_sampler, in.uv, 0.0);
    var c = base.rgb;
    let luma = dot(c, vec3<f32>(0.299, 0.587, 0.114));

    let teal = vec3<f32>(0.05, 0.38, 0.48);
    let orange = vec3<f32>(1.0, 0.58, 0.22);

    let shadow_w = pow(clamp(1.0 - luma, 0.0, 1.0), 1.6) * params.coolness;
    let high_w = pow(clamp(luma, 0.0, 1.0), 1.2) * params.warmth;

    c = c + (teal - c) * shadow_w * 0.65;
    c = c + (orange - c) * high_w * 0.45;
    c = clamp((c - 0.5) * params.contrast + 0.5, vec3<f32>(0.0), vec3<f32>(1.0));

    let out_rgb = mix(base.rgb, c, params.strength);
    return vec4<f32>(out_rgb, base.a);
}
