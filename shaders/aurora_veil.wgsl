// Animated vertical aurora veil shader

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let base = textureSampleLevel(input_tex, linear_sampler, in.uv, 0.0);
    let t = globals.time * params.speed;

    let wave = sin(in.uv.x * 7.0 + t) * 0.5 + sin(in.uv.x * 13.0 - t * 1.4) * 0.3 + 0.5;
    let curtain = exp(-pow((in.uv.y - (0.32 + wave * 0.22)) * 3.8, 2.0));
    let streaks = 0.65 + 0.35 * sin(in.uv.x * 42.0 + t * 2.1);

    let grad = mix(params.color_b.rgb, params.color_a.rgb, clamp(in.uv.y * 1.6, 0.0, 1.0));
    let aurora = grad * curtain * streaks * params.intensity;

    let screened = vec3<f32>(1.0) - (vec3<f32>(1.0) - base.rgb) * (vec3<f32>(1.0) - clamp(aurora, vec3<f32>(0.0), vec3<f32>(1.0)));
    return vec4<f32>(clamp(screened, vec3<f32>(0.0), vec3<f32>(1.0)), base.a);
}
