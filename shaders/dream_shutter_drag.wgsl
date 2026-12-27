// Slow-shutter temporal exposure drag shader using prev_frame_tex

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let curr = textureSampleLevel(input_tex, linear_sampler, in.uv, 0.0);
    let prev_uv = clamp(in.uv + vec2<f32>(params.drift_x, params.drift_y), vec2<f32>(0.0), vec2<f32>(1.0));
    let prev = textureSampleLevel(prev_frame_tex, linear_sampler, prev_uv, 0.0);

    let out_rgb = mix(curr.rgb, max(curr.rgb, prev.rgb * 0.985), params.feedback);
    return vec4<f32>(clamp(out_rgb, vec3<f32>(0.0), vec3<f32>(1.0)), curr.a);
}
