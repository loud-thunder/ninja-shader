// Temporal slit-scan ribbon shader using prev_frame_tex

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let curr = textureSampleLevel(input_tex, linear_sampler, in.uv, 0.0);
    let band = fract(in.uv.y * params.band_count);
    let mask = smoothstep(0.1, 0.9, band);
    let prev_uv = clamp(in.uv + vec2<f32>(params.shift * (mask - 0.5), 0.0), vec2<f32>(0.0), vec2<f32>(1.0));
    let prev = textureSampleLevel(prev_frame_tex, linear_sampler, prev_uv, 0.0);

    let keep = mix(0.25, params.decay, mask);
    let out_rgb = mix(curr.rgb, prev.rgb, keep);
    return vec4<f32>(clamp(out_rgb, vec3<f32>(0.0), vec3<f32>(1.0)), curr.a);
}
