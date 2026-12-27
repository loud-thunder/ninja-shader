// Horizontal anamorphic lens flare streak shader

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let base = textureSampleLevel(input_tex, linear_sampler, in.uv, 0.0);
    let step_x = globals.inv_resolution.x * params.spread;

    var streak = vec3<f32>(0.0);
    var w_sum = 0.0;
    for (var i = -6; i <= 6; i = i + 1) {
        let fi = f32(i);
        let uv_s = clamp(in.uv + vec2<f32>(fi * step_x, 0.0), vec2<f32>(0.0), vec2<f32>(1.0));
        let col = textureSampleLevel(input_tex, linear_sampler, uv_s, 0.0).rgb;
        let luma = dot(col, vec3<f32>(0.299, 0.587, 0.114));
        let bright = max(luma - params.threshold, 0.0) / max(1.0 - params.threshold, 0.001);
        let w = exp(-abs(fi) * 0.35);
        streak = streak + col * bright * w;
        w_sum = w_sum + w;
    }

    let flare = (streak / max(w_sum, 0.001)) * params.tint.rgb * params.intensity;
    return vec4<f32>(clamp(base.rgb + flare, vec3<f32>(0.0), vec3<f32>(1.0)), base.a);
}
