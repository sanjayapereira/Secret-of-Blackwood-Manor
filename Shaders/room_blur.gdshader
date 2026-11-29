shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float blur_level : hint_range(0.0, 5.0) = 2.0;
uniform float dim_amount : hint_range(0.0, 1.0) = 0.28;

void fragment() {
	vec3 room_color = textureLod(screen_texture, SCREEN_UV, blur_level).rgb;
	COLOR = vec4(room_color * (1.0 - dim_amount), 1.0);
}
