// Watercolor pigment edge pooling shader

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let base = textureSampleLevel(input_tex, linear_sampler, in.uv, 0.0);
    let px = globals.inv_resolution * params.edge_radius;

    let c_l = textureSampleLevel(input_tex, linear_sampler, clamp(in.uv - vec2<f32>(px.x, 0.0), vec2<f32>(0.0), vec2<f32>(1.0)), 0.0).rgb;
    let c_r = textureSampleLevel(input_tex, linear_sampler, clamp(in.uv + vec2<f32>(px.x, 0.0), vec2<f32>(0.0), vec2<f32>(1.0)), 0.0).rgb;
    let c_u = textureSampleLevel(input_tex, linear_sampler, clamp(in.uv - vec2<f32>(0.0, px.y), vec2<f32>(0.0), vec2<f32>(1.0)), 0.0).rgb;
    let c_d = textureSampleLevel(input_tex, linear_sampler, clamp(in.uv + vec2<f32>(0.0, px.y), vec2<f32>(0.0), vec2<f32>(1.0)), 0.0).rgb;

    let grad = length(c_r - c_l) + length(c_d - c_u);
    let edge = clamp(grad * params.edge_strength, 0.0, 0.85);

    let paper = vec3<f32>(0.97, 0.94, 0.87);
    let wash = mix(base.rgb, paper, params.paper_warmth * dot(base.rgb, vec3<f32>(0.299, 0.587, 0.114)));
    let pooled = wash * (1.0 - edge * 0.55);

    return vec4<f32>(clamp(pooled, vec3<f32>(0.0), vec3<f32>(1.0)), base.a);
}
