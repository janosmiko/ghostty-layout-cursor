// Hungarian flag: red, white, green stripes from top to bottom.
const vec3 TOP = vec3(0.808, 0.161, 0.224);
const vec3 MIDDLE = vec3(1.0, 1.0, 1.0);
const vec3 BOTTOM = vec3(0.278, 0.439, 0.314);

// Uniform colors arrive in sRGB. The texture is linear or sRGB, depending on the Ghostty color settings.
vec3 toLinear(vec3 c) {
    return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), c));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    fragColor = texture(iChannel0, fragCoord / iResolution.xy);

    // On macOS, fragCoord.y grows downward, so p.y is 0 at the top edge of the cursor.
    vec2 size = iCurrentCursor.zw;
    vec2 p = fragCoord - vec2(iCurrentCursor.x, iCurrentCursor.y - size.y);
    if (p.x < 0.0 || p.y < 0.0 || p.x > size.x || p.y > size.y) return;

    // Repaint only cursor-colored pixels, so the glyph under a block cursor stays readable.
    vec3 cursor = iCurrentCursorColor.rgb;
    bool isLinear = distance(fragColor.rgb, toLinear(cursor)) < 0.1;
    if (!isLinear && distance(fragColor.rgb, cursor) > 0.1) return;

    float fromTop = p.y / size.y;
    vec3 stripe = fromTop < 1.0 / 3.0 ? TOP : (fromTop < 2.0 / 3.0 ? MIDDLE : BOTTOM);
    fragColor.rgb = isLinear ? toLinear(stripe) : stripe;
}
