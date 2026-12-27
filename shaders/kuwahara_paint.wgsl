// Compact 4-quadrant Kuwahara oil painting filter

fn sample_quadrant_mean_var(uv: vec2<f32>, dir: vec2<f32>, step_uv: vec2<f32>) -> vec4<f32> {
    var sum = vec3<f32>(0.0);
    var sum2 = vec3<f32>(0.0);
    for (var y = 0; y <= 1; y = y + 1) {
        for (var x = 0; x <= 1; x = x + 1) {
            let offs = vec2<f32>(f32(x), f32(y)) * dir * step_uv;
            let c = textureSampleLevel(input_tex, linear_sampler, clamp(uv + offs, vec2<f32>(0.0), vec2<f32>(1.0)), 0.0).rgb;
            sum = sum + c;
            sum2 = sum2 + c * c;
        }
    }
    let mean = sum * 0.25;
    let variance = abs(sum2 * 0.25 - mean * mean);
    let total_var = variance.r + variance.g + variance.b;
    return vec4<f32>(mean, total_var);
}

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let base = textureSampleLevel(input_tex, linear_sampler, in.uv, 0.0);
    let step_uv = globals.inv_resolution * params.radius;

    let q0 = sample_quadrant_mean_var(in.uv, vec2<f32>(-1.0, -1.0), step_uv);
    let q1 = sample_quadrant_mean_var(in.uv, vec2<f32>( 1.0, -1.0), step_uv);
    let q2 = sample_quadrant_mean_var(in.uv, vec2<f32>(-1.0,  1.0), step_uv);
    let q3 = sample_quadrant_mean_var(in.uv, vec2<f32>( 1.0,  1.0), step_uv);

    var best = q0;
    if (q1.a < best.a) { best = q1; }
    if (q2.a < best.a) { best = q2; }
    if (q3.a < best.a) { best = q3; }

    let out_rgb = mix(base.rgb, best.rgb, params.strength);
    return vec4<f32>(clamp(out_rgb, vec3<f32>(0.0), vec3<f32>(1.0)), base.a);
}
