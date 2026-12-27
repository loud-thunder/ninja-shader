// Petzval swirl optical edge softness shader

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let base = textureSampleLevel(input_tex, linear_sampler, in.uv, 0.0);
    let d = in.uv - vec2<f32>(0.5);
    let r = length(d);
    let edge = smoothstep(params.inner_radius, 0.72, r);
    let tang = vec2<f32>(-d.y, d.x);
    let dir = normalize(tang + vec2<f32>(0.0001));

    let rad = globals.inv_resolution * params.blur_amount * edge;
    var acc = base.rgb * 0.25;
    for (var i = -2; i <= 2; i = i + 1) {
        if (i == 0) { continue; }
        let offs = dir * f32(i) * rad * (1.0 + params.swirl);
        acc = acc + textureSampleLevel(input_tex, linear_sampler, clamp(in.uv + offs, vec2<f32>(0.0), vec2<f32>(1.0)), 0.0).rgb * 0.1875;
    }

    return vec4<f32>(clamp(acc, vec3<f32>(0.0), vec3<f32>(1.0)), base.a);
}
