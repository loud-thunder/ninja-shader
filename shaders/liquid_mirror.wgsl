// Smooth animated liquid mirror distortion shader

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let t = globals.time * params.speed;
    let dx = sin(in.uv.y * params.frequency + t) * cos(in.uv.x * params.frequency * 0.7 - t * 0.6);
    let dy = cos(in.uv.x * params.frequency - t * 0.9) * sin(in.uv.y * params.frequency * 0.8 + t * 0.5);
    let warped = clamp(in.uv + vec2<f32>(dx, dy) * params.amplitude, vec2<f32>(0.0), vec2<f32>(1.0));
    return textureSampleLevel(input_tex, linear_sampler, warped, 0.0);
}
