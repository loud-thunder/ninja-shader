// Rotated 4-screen CMYK offset halftone shader

fn rot_uv(uv: vec2<f32>, angle: f32) -> vec2<f32> {
    let c = cos(angle);
    let s = sin(angle);
    return vec2<f32>(uv.x * c - uv.y * s, uv.x * s + uv.y * c);
}

fn dot_mask(uv: vec2<f32>, scale: f32, angle: f32, val: f32) -> f32 {
    let r = rot_uv(uv, angle) * scale;
    let cell = fract(r) - vec2<f32>(0.5);
    let dist = length(cell);
    let radius = sqrt(clamp(val, 0.0, 1.0)) * 0.48;
    return 1.0 - smoothstep(radius - 0.06, radius + 0.06, dist);
}

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let base = textureSampleLevel(input_tex, linear_sampler, in.uv, 0.0);
    let rgb = clamp(base.rgb, vec3<f32>(0.0), vec3<f32>(1.0));
    let k = 1.0 - max(rgb.r, max(rgb.g, rgb.b));
    let denom = max(1.0 - k, 0.001);
    let c = (1.0 - rgb.r - k) / denom;
    let m = (1.0 - rgb.g - k) / denom;
    let y = (1.0 - rgb.b - k) / denom;

    let aspect = vec2<f32>(1.0, globals.resolution.y / max(globals.resolution.x, 1.0));
    let u = in.uv * aspect;

    let mc = dot_mask(u, params.dot_scale, 0.2618, c);
    let mm = dot_mask(u, params.dot_scale, 1.3090, m);
    let my = dot_mask(u, params.dot_scale, 0.0000, y);
    let mk = dot_mask(u, params.dot_scale, 0.7854, k);

    let paper = vec3<f32>(0.97, 0.95, 0.90);
    let printed = paper * (vec3<f32>(1.0) - vec3<f32>(mc * 0.85, mm * 0.85, my * 0.85)) * (1.0 - mk * 0.92);
    let out_rgb = mix(base.rgb, clamp(printed, vec3<f32>(0.0), vec3<f32>(1.0)), params.strength);
    return vec4<f32>(out_rgb, base.a);
}
