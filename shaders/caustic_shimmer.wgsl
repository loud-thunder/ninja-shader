// Underwater caustic light web shader

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let base = textureSampleLevel(input_tex, linear_sampler, in.uv, 0.0);
    let t = globals.time * params.speed;
    let p = in.uv * params.scale;

    let w1 = sin(p.x * 1.3 + sin(p.y * 1.1 + t) * 1.8 + t * 0.7);
    let w2 = cos(p.y * 1.4 + cos(p.x * 1.2 - t * 0.8) * 1.6 - t * 0.6);
    let web = pow(clamp(1.0 - abs(w1 + w2) * 0.55, 0.0, 1.0), 4.0);

    let caustic = params.tint.rgb * web * params.intensity;
    return vec4<f32>(clamp(base.rgb + caustic, vec3<f32>(0.0), vec3<f32>(1.0)), base.a);
}
