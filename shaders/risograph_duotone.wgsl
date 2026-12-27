// Misregistered Risograph 2-ink print shader

fn hash12_riso(p: vec2<f32>) -> f32 {
    return fract(sin(dot(p, vec2<f32>(12.9898, 78.233))) * 43758.5453);
}

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let base = textureSampleLevel(input_tex, linear_sampler, in.uv, 0.0);
    let offset = vec2<f32>(params.misregister, -params.misregister * 0.6);
    let shifted = textureSampleLevel(input_tex, linear_sampler, clamp(in.uv + offset, vec2<f32>(0.0), vec2<f32>(1.0)), 0.0).rgb;

    let g = (hash12_riso(in.uv * globals.resolution) - 0.5) * params.grain;
    let luma_a = clamp(1.0 - dot(base.rgb, vec3<f32>(0.299, 0.587, 0.114)) + g, 0.0, 1.0);
    let luma_b = clamp(1.0 - dot(shifted, vec3<f32>(0.299, 0.587, 0.114)) * 1.1 + g, 0.0, 1.0);

    let paper = vec3<f32>(0.96, 0.94, 0.89);
    let layer_a = mix(paper, params.ink_a.rgb, smoothstep(0.15, 0.85, luma_a));
    let out_rgb = mix(layer_a, layer_a * params.ink_b.rgb * 1.35, smoothstep(0.35, 0.95, luma_b) * 0.72);
    return vec4<f32>(clamp(out_rgb, vec3<f32>(0.0), vec3<f32>(1.0)), base.a);
}
