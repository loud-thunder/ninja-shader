// Tilt-shift miniature selective focus shader

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let base = textureSampleLevel(input_tex, linear_sampler, in.uv, 0.0);
    let dist = abs(in.uv.y - params.focus_pos);
    let blur_mask = smoothstep(params.focus_width * 0.5, params.focus_width * 0.5 + 0.28, dist);

    let px = globals.inv_resolution * params.blur_radius * blur_mask;
    let offsets = array<vec2<f32>, 8>(
        vec2<f32>( 1.0,  0.0), vec2<f32>(-1.0,  0.0),
        vec2<f32>( 0.0,  1.0), vec2<f32>( 0.0, -1.0),
        vec2<f32>( 0.707,  0.707), vec2<f32>(-0.707,  0.707),
        vec2<f32>( 0.707, -0.707), vec2<f32>(-0.707, -0.707)
    );

    var acc = base.rgb * 0.2;
    for (var i = 0; i < 8; i = i + 1) {
        let uv_s = clamp(in.uv + offsets[i] * px, vec2<f32>(0.0), vec2<f32>(1.0));
        acc = acc + textureSampleLevel(input_tex, linear_sampler, uv_s, 0.0).rgb * 0.1;
    }

    let luma = dot(acc, vec3<f32>(0.299, 0.587, 0.114));
    acc = clamp(mix(vec3<f32>(luma), acc, params.saturation_boost), vec3<f32>(0.0), vec3<f32>(1.0));
    return vec4<f32>(acc, base.a);
}
