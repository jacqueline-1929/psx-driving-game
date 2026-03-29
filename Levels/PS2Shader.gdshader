// PS2-style vertex snapping shader
// How to use:
//   1. Select a MeshInstance3D in the editor
//   2. In the Inspector, open its material slot
//   3. Create a new ShaderMaterial and point it to this file
//   4. Adjust "Snap Resolution" — lower = more wobble (try 64–128)
//      and "Albedo Color" to match your desired surface colour

shader_type spatial;
render_mode diffuse_lambert, specular_disabled;

uniform vec4 albedo_color : source_color = vec4(0.8, 0.6, 0.4, 1.0);
uniform float snap_resolution : hint_range(16.0, 512.0, 1.0) = 96.0;

void vertex() {
	// Snap clip-space position to a low-res grid — gives the classic PS2 vertex wobble
	vec4 clip_pos = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
	float aspect = VIEWPORT_SIZE.x / VIEWPORT_SIZE.y;
	vec2 snap = vec2(snap_resolution * aspect, snap_resolution);
	clip_pos.xy = floor(clip_pos.xy / clip_pos.w * snap + 0.5) / snap * clip_pos.w;
	POSITION = clip_pos;
}

void fragment() {
	ALBEDO = albedo_color.rgb;
}
