// Hexagonal prism bokeh highlight scatter shader

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let base = textureSampleLevel(input_tex, linear_sampler, in.uv, 0.0);
    let px = globals.inv_resolution * params.radius;

    var acc = vec3<f32>(0.0);
    var w_sum = 0.0;
    for (var i = 0; i < 6; i = i + 1) {
        let ang = f32(i) * 1.04719755;
        let offs = vec2<f32>(cos(ang), sin(ang)) * px;
        let col = textureSampleLevel(input_tex, linear_sampler, clamp(in.uv + offs, vec2<f32>(0.0), vec2<f32>(1.0)), 0.0).rgb;
        let luma = dot(col, vec3<f32>(0.299, 0.587, 0.114));
        let w = 0.25 + smoothstep(params.threshold, 1.0, luma) * 1.5;
        acc = acc + col * w;
        w_sum = w_sum + w;
    }

    let bokeh = acc / max(w_sum, 0.001);
    let out_rgb = mix(base.rgb, max(base.rgb, bokeh), params.intensity);
    return vec4<f32>(clamp(out_rgb, vec3<f32>(0.0), vec3<f32>(1.0)), base.a);
}
