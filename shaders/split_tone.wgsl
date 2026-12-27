// Three-way split toning shader

fn luma_st(c: vec3<f32>) -> f32 {
    return dot(c, vec3<f32>(0.299, 0.587, 0.114));
}

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let base = textureSampleLevel(input_tex, linear_sampler, in.uv, 0.0);
    let y = luma_st(base.rgb);
    let pivot = clamp(0.5 + params.balance * 0.35, 0.05, 0.95);

    let shadow_mask = clamp((pivot - y) / max(pivot, 0.001), 0.0, 1.0);
    let highlight_mask = clamp((y - pivot) / max(1.0 - pivot, 0.001), 0.0, 1.0);

    let toned_shadow = mix(base.rgb, base.rgb * 0.6 + params.shadow_tint.rgb * 0.55, shadow_mask * shadow_mask);
    let toned = mix(toned_shadow, toned_shadow * 0.75 + params.highlight_tint.rgb * 0.45, highlight_mask * highlight_mask);

    let out_rgb = clamp(mix(base.rgb, toned, params.strength), vec3<f32>(0.0), vec3<f32>(1.0));
    return vec4<f32>(out_rgb, base.a);
}
