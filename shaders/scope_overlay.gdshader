shader_type canvas_item;

uniform float scope_radius : hint_range(0.0, 1.0) = 0.45;
uniform float edge_softness : hint_range(0.0, 0.5) = 0.05;
uniform float opacity : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	vec2 center = vec2(0.5, 0.5);
	vec2 uv = UV;

	// Adjust for aspect ratio (assuming 16:9)
	float aspect = 16.0 / 9.0;
	uv.x = (uv.x - 0.5) * aspect + 0.5;

	float dist = distance(uv, center);

	// Create circular mask with soft edge
	float circle = smoothstep(scope_radius, scope_radius + edge_softness, dist);

	// Add thin crosshair lines
	float line_thickness = 0.001;
	float cross_h = step(abs(UV.y - 0.5), line_thickness) * step(abs(UV.x - 0.5), 0.15);
	float cross_v = step(abs(UV.x - 0.5), line_thickness) * step(abs(UV.y - 0.5), 0.15);
	float crosshair = max(cross_h, cross_v) * (1.0 - step(dist, 0.02));

	// Black outside circle, transparent inside
	COLOR = vec4(0.0, 0.0, 0.0, (circle + crosshair * 0.5) * opacity);
}
