// Animated rain droplets on glass shader

fn hash_rain(p: vec2<f32>) -> f32 {
    return fract(sin(dot(p, vec2<f32>(41.3, 289.1))) * 43758.5453);
}

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let t = globals.time * params.speed;
    let grid = vec2<f32>(params.density, params.density * 0.45);
    let st = in.uv * grid;
    let col_id = floor(st.x);
    let phase = hash_rain(vec2<f32>(col_id, 1.0)) * 10.0;

    let drop_st = vec2<f32>(fract(st.x) - 0.5, fract(st.y - t * (0.6 + hash_rain(vec2<f32>(col_id, 2.0)) * 0.8) + phase) - 0.5);
    let drop_dist = length(drop_st * vec2<f32>(1.0, 2.2));
    let drop = smoothstep(0.28, 0.04, drop_dist);

    let streak = smoothstep(0.08, 0.01, abs(drop_st.x)) * smoothstep(-0.5, 0.1, drop_st.y) * smoothstep(0.5, 0.1, drop_st.y) * 0.25;
    let refract_uv = clamp(in.uv + drop_st * (drop + streak) * 0.045 * params.intensity, vec2<f32>(0.0), vec2<f32>(1.0));
    let col = textureSampleLevel(input_tex, linear_sampler, refract_uv, 0.0);
    let glint = drop * 0.12 * params.intensity;
    return vec4<f32>(clamp(col.rgb + vec3<f32>(glint), vec3<f32>(0.0), vec3<f32>(1.0)), col.a);
}
