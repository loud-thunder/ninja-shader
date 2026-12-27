// Procedural Voronoi stained glass shader

fn hash22_sg(p: vec2<f32>) -> vec2<f32> {
    let n = vec2<f32>(dot(p, vec2<f32>(127.1, 311.7)), dot(p, vec2<f32>(269.5, 183.3)));
    return fract(sin(n) * 43758.5453);
}

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let aspect = vec2<f32>(globals.resolution.x / max(globals.resolution.y, 1.0), 1.0);
    let st = in.uv * aspect * params.cell_scale;
    let i_st = floor(st);
    let f_st = fract(st);

    var d1 = 8.0;
    var d2 = 8.0;
    var best_pt = vec2<f32>(0.5);

    for (var y = -1; y <= 1; y = y + 1) {
        for (var x = -1; x <= 1; x = x + 1) {
            let neigh = vec2<f32>(f32(x), f32(y));
            let pt = hash22_sg(i_st + neigh);
            let diff = neigh + pt - f_st;
            let d = length(diff);
            if (d < d1) {
                d2 = d1;
                d1 = d;
                best_pt = i_st + neigh + pt;
            } else if (d < d2) {
                d2 = d;
            }
        }
    }

    let sample_uv = clamp(best_pt / (aspect * params.cell_scale), vec2<f32>(0.0), vec2<f32>(1.0));
    var col = textureSampleLevel(input_tex, linear_sampler, sample_uv, 0.0).rgb;
    let luma = dot(col, vec3<f32>(0.299, 0.587, 0.114));
    col = clamp(mix(vec3<f32>(luma), col, params.saturation), vec3<f32>(0.0), vec3<f32>(1.0));

    let border = smoothstep(params.lead_width * 0.4, params.lead_width, d2 - d1);
    let lead = vec3<f32>(0.06, 0.06, 0.08);
    let out_rgb = mix(lead, col, border);
    return vec4<f32>(out_rgb, 1.0);
}
