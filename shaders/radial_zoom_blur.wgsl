// Radial zoom motion blur shader

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let center = vec2<f32>(params.center_x, params.center_y);
    let dir = in.uv - center;
    var acc = vec3<f32>(0.0);
    let samples = 10;

    for (var i = 0; i < samples; i = i + 1) {
        let t = f32(i) / f32(samples - 1);
        let uv_s = clamp(in.uv - dir * (t * params.strength), vec2<f32>(0.0), vec2<f32>(1.0));
        acc = acc + textureSampleLevel(input_tex, linear_sampler, uv_s, 0.0).rgb;
    }

    let base = textureSampleLevel(input_tex, linear_sampler, in.uv, 0.0);
    return vec4<f32>(acc / f32(samples), base.a);
}
