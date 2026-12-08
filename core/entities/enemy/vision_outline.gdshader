shader_type canvas_item;

uniform float cone_angle : hint_range(1.0, 360.0) = 70.0;
uniform float aim_degrees : hint_range(-180.0, 180.0) = 0.0;
uniform float radius : hint_range(0.05, 0.5) = 0.45;
uniform float outline_width : hint_range(0.001, 0.05) = 0.008;
uniform float softness : hint_range(0.0005, 0.02) = 0.002;

uniform vec4 outline_color : source_color = vec4(1.0, 1.0, 0.85, 1.0);
uniform vec4 fill_color : source_color = vec4(1.0, 0.95, 0.7, 0.45);

float angle_diff_deg(float a, float b) {
	float d = mod(a - b + 180.0, 360.0) - 180.0;
	return d < -180.0 ? d + 360.0 : d;
}

void fragment() {
	vec2 uv = UV - vec2(0.5);
	float dist = length(uv);
	float pixel_deg = degrees(atan(uv.y, uv.x));
	float ang_dist = abs(angle_diff_deg(pixel_deg, aim_degrees));
	float half_angle = cone_angle * 0.5;

	// Solid cone mask (no pulsing)
	float radius_mask = 1.0 - smoothstep(radius - softness, radius + softness, dist);
	float angle_mask = 1.0 - smoothstep(half_angle - 1.0, half_angle + 1.0, ang_dist);
	float inside_mask = radius_mask * angle_mask;

	// Distance to outer arc and boundary rays
	float arc_edge_dist = abs(dist - radius);
	float ray_edge_dist = dist * sin(radians(max(half_angle - ang_dist, 0.0)));

	float arc_outline = 1.0 - smoothstep(outline_width - softness, outline_width + softness, arc_edge_dist);
	float ray_outline = 1.0 - smoothstep(outline_width - softness, outline_width + softness, ray_edge_dist);
	ray_outline *= step(ang_dist, half_angle + 1.0);

	float outline_mask = clamp(max(arc_outline, ray_outline), 0.0, 1.0) * inside_mask;
	float fill_mask = clamp(inside_mask - outline_mask, 0.0, 1.0);

	// Distance attenuation from the light origin
	float falloff = clamp(1.0 - (dist / max(radius, 0.001)), 0.0, 1.0);

	vec4 fill_out = vec4(fill_color.rgb, fill_color.a * falloff) * fill_mask;
	vec4 outline_out = vec4(outline_color.rgb, outline_color.a) * outline_mask;

	COLOR = outline_out + fill_out;
}