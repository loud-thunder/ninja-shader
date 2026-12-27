// Thin-film iridescent oil-slick shader

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let base = textureSampleLevel(input_tex, linear_sampler, in.uv, 0.0);
    let luma = dot(base.rgb, vec3<f32>(0.299, 0.587, 0.114));
    let phase = luma * params.phase_scale + in.uv.x * 2.5 + in.uv.y * 1.8 + globals.time * params.speed;
    let rainbow = 0.5 + 0.5 * cos(phase + vec3<f32>(0.0, 2.094, 4.188));
    let out_rgb = mix(base.rgb, base.rgb * 0.45 + rainbow * (0.35 + luma * 0.75), params.intensity);
    return vec4<f32>(clamp(out_rgb, vec3<f32>(0.0), vec3<f32>(1.0)), base.a);
}
