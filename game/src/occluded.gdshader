shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, shadows_disabled;

// Godot 4.8 uses reversed depth. Draw only fragments behind the street geometry.
uniform sampler2D scene_depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec3 highlight : source_color = vec3(1.0, 0.77, 0.23);

void fragment() {
 float front = textureLod(scene_depth, SCREEN_UV, 0.0).r;
 if (front - FRAGCOORD.z < 0.00055) discard;
 ALBEDO = highlight;
 ALPHA = 0.91;
}
