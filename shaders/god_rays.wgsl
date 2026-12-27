// Screen-space volumetric crepuscular god rays shader

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let base = textureSampleLevel(input_tex, linear_sampler, in.uv, 0.0);
    let light_pos = vec2<f32>(params.light_x, params.light_y);
    let delta = (light_pos - in.uv) * 0.065;

    var uv_s = in.uv;
    var illum = 1.0;
    var acc = 0.0;
    for (var i = 0; i < 12; i = i + 1) {
        uv_s = clamp(uv_s + delta, vec2<f32>(0.0), vec2<f32>(1.0));
        let col = textureSampleLevel(input_tex, linear_sampler, uv_s, 0.0).rgb;
        let luma = dot(col, vec3<f32>(0.299, 0.587, 0.114));
        acc = acc + max(luma - 0.35, 0.0) * illum;
        illum = illum * params.decay;
    }

    let rays = (acc / 12.0) * params.ray_color.rgb * params.intensity * 1.4;
    return vec4<f32>(clamp(base.rgb + rays, vec3<f32>(0.0), vec3<f32>(1.0)), base.a);
}
