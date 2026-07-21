shader_type canvas_item;

varying vec2 marble_position;
uniform float marble_radius = 0.5;
uniform float gradient_power = 1.0;
uniform float ring_strength = 1.0;
uniform bool is_red_team = false;

void vertex() {
	marble_position = VERTEX;
}

void fragment() {
	float distance_from_center = length(marble_position) / marble_radius;
	distance_from_center = pow(distance_from_center, gradient_power);
	
	
	vec3 dark_blue = vec3(0.0, 0.0, 0.2);
	vec3 bright_blue = vec3(0.02, 0.25, 1.0);
	
	vec3 final_blue = mix(
	dark_blue,
	bright_blue,
	distance_from_center
	);
	
	vec3 dark_red = vec3(0.2, 0.0, 0.0);
	vec3 bright_red = vec3(1.0, 0.2, 0.2);
	
	vec3 final_red = mix(
	dark_red,
	bright_red,
	distance_from_center
	);
	
	float ring = smoothstep(0.4, 1.0, distance_from_center);
	vec3 ring_color = vec3(1.0, 1.0, 1.0);
	
	final_blue += ring_color * ring * ring_strength;
	final_red += ring_color * ring * ring_strength;
	
	vec3 team_color;
	
	if (is_red_team) {
		team_color = final_red;
	} else {
		team_color = final_blue;
	}
	
	COLOR = vec4(team_color, 1.0);
}