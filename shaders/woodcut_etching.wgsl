// Woodcut cross-hatching engraving shader

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let base = textureSampleLevel(input_tex, linear_sampler, in.uv, 0.0);
    var luma = dot(base.rgb, vec3<f32>(0.299, 0.587, 0.114));
    luma = clamp((luma - 0.5) * params.contrast + 0.5, 0.0, 1.0);

    let p = in.uv * vec2<f32>(params.density, params.density * (globals.resolution.y / max(globals.resolution.x, 1.0)));
    let h1 = step(0.45, fract(p.x + p.y));
    let h2 = step(0.45, fract(p.x - p.y));
    let h3 = step(0.55, fract(p.y * 1.3));

    var ink = 1.0;
    if (luma < 0.72) { ink = min(ink, h1); }
    if (luma < 0.45) { ink = min(ink, h2); }
    if (luma < 0.22) { ink = min(ink, h3); }

    let out_rgb = mix(params.ink_color.rgb, params.paper_color.rgb, ink);
    return vec4<f32>(out_rgb, base.a);
}
