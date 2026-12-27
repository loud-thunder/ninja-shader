// Drifting layered atmospheric fog shader

fn hash_fog(p: vec2<f32>) -> f32 {
    return fract(sin(dot(p, vec2<f32>(127.1, 311.7))) * 43758.5453);
}

fn noise_fog(p: vec2<f32>) -> f32 {
    let i = floor(p);
    let f = fract(p);
    let u = f * f * (3.0 - 2.0 * f);
    return mix(
        mix(hash_fog(i + vec2<f32>(0.0, 0.0)), hash_fog(i + vec2<f32>(1.0, 0.0)), u.x),
        mix(hash_fog(i + vec2<f32>(0.0, 1.0)), hash_fog(i + vec2<f32>(1.0, 1.0)), u.x),
        u.y
    );
}

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let base = textureSampleLevel(input_tex, linear_sampler, in.uv, 0.0);
    let t = globals.time * params.speed;
    let p = in.uv * vec2<f32>(4.5, 3.0) + vec2<f32>(t, -t * 0.2);

    var n = 0.0;
    n = n + noise_fog(p) * 0.55;
    n = n + noise_fog(p * 2.1 + vec2<f32>(-t * 0.6, 1.7)) * 0.30;
    n = n + noise_fog(p * 4.2 + vec2<f32>(t * 0.4, 3.2)) * 0.15;

    let height_fade = smoothstep(0.05, 0.95, in.uv.y) * 0.75 + 0.25;
    let fog_a = clamp(n * height_fade * params.density, 0.0, 0.92);
    let out_rgb = mix(base.rgb, params.fog_color.rgb, fog_a);
    return vec4<f32>(out_rgb, base.a);
}
