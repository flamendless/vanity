vec4 effect(vec4 color, Image tex, vec2 texture_coords, vec2 screen_coords) {
    vec4 albedo = Texel(tex, texture_coords);
    return albedo * color;
}
