shader_type canvas_item;
// شیدر سبک موج و درخشش سطح آب برای Godot 4 موبایل (سازگار با Compatibility Renderer)

uniform float speed : hint_range(0.1, 4.0) = 1.15;
uniform float amplitude : hint_range(0.0, 0.02) = 0.004;
uniform float frequency : hint_range(2.0, 40.0) = 18.0;
uniform float shimmer_strength : hint_range(0.0, 0.35) = 0.12;
uniform vec4 tint : source_color = vec4(0.88, 0.96, 1.0, 1.0);

void fragment() {
	vec2 uv = UV;
	float wave_x = sin(uv.y * frequency + TIME * speed * 1.4) * amplitude;
	float wave_y = cos(uv.x * frequency * 0.8 - TIME * speed) * amplitude * 0.7;
	vec4 tex = texture(TEXTURE, uv + vec2(wave_x, wave_y));
	float shimmer = smoothstep(0.65, 1.0, sin((uv.x + uv.y) * frequency * 0.9 + TIME * speed * 2.0) * 0.5 + 0.5);
	tex.rgb = mix(tex.rgb, tex.rgb * tint.rgb + vec3(0.22, 0.32, 0.38), shimmer * shimmer_strength);
	COLOR = tex;
}
