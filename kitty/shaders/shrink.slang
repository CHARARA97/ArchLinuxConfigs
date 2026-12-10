#language slang 2026
// Cursor "shrink on move": reproduce the subtle compression Obsidian / VS Code
// style carets show while they travel. kitty teleports its cursor, so the
// compression is applied at the moment of the move and released over a short
// animation, which reads as "the caret squashed as it went, then settled back".
//
// kitty has no cursor scale option, so the effect is faked: pixels of the
// cursor's outer ring (outside a rect scaled about the cursor centre) are
// repainted with the background colour. Only pixels that actually carry the
// cursor colour are touched, so glyphs drawn in cursor_text_color survive.
//
// The animation is driven by animation_progress from the pipeline: keep
// animation_duration / animation_stop / animation_curve / animation_step there.

import kitty_custom_shader_types;

// Smallest scale applied at the moment of the move. 1.0 disables the effect.
static const float MIN_SCALE = 0.82;

// How close (linear RGB distance) a pixel must be to the cursor colour to count
// as cursor body.
static const float CURSOR_MATCH = 0.02;

public float4
fragment_main(float4 color, KittyTextures t, KittyCustomShaderData d) {
    if (d.cursor_color.a <= 0.0) return color;

    // Rect of the cursor right after the most recent move. Unlike
    // cursor_trail_edge this stays valid once the trail has finished.
    float4 rect = d.cursor_trail_history_to[0];
    if (rect.y <= rect.x || rect.z <= rect.w) rect = d.cursor_trail_edge;
    if (rect.y <= rect.x || rect.z <= rect.w) return color;

    // progress: 0 = just moved (smallest), 1 = settled (full size)
    float scale = lerp(MIN_SCALE, 1.0, t.animation_progress);
    if (scale >= 0.999) return color;

    float2 pixel_dims = max(float2(d.viewport_size_pixels) * t.viewport.zw, float2(1.0));
    float2 p = t.pos * pixel_dims;

    float2 lo = float2(rect.x, rect.w) * pixel_dims;   // left, bottom
    float2 hi = float2(rect.y, rect.z) * pixel_dims;   // right, top
    if (p.x < lo.x || p.x > hi.x || p.y < lo.y || p.y > hi.y) return color;

    float2 centre = (lo + hi) * 0.5;
    float2 half_size = max((hi - lo) * 0.5, float2(0.5));
    float2 rel = abs(p - centre) / half_size;   // 1.0 on the cursor edge

    if (max(rel.x, rel.y) <= scale) return color;            // inside the shrunken cursor
    if (distance(color.rgb, d.cursor_color.rgb) > CURSOR_MATCH) return color;
    return float4(d.background.rgb, color.a);
}
