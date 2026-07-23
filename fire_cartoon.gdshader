shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

// ---------------------------------------------------------
// Shader de fogo cartoonizado (toon fire) para Godot 4
// Uso: aplique em um QuadMesh/PlaneMesh vertical (billboard)
// posicionado na base da chama. Funciona melhor com 2-3
// planos cruzados (tipo X) pra dar volume, como sprites 3D.
// ---------------------------------------------------------

uniform sampler2D noise_tex : hint_default_black, repeat_enable;

uniform vec4 color_core : source_color = vec4(1.0, 0.95, 0.35, 1.0); // amarelo (centro)
uniform vec4 color_mid  : source_color = vec4(1.0, 0.5, 0.08, 1.0);  // laranja (meio)
uniform vec4 color_edge : source_color = vec4(0.75, 0.12, 0.05, 1.0); // vermelho (borda)

uniform float speed : hint_range(0.0, 5.0) = 1.4;
uniform float distortion_strength : hint_range(0.0, 1.0) = 0.18;
uniform float bands : hint_range(2.0, 10.0) = 4.0; // niveis de cor tipo "toon"
uniform float flame_sharpness : hint_range(0.1, 5.0) = 1.6; // afinamento da ponta
uniform float sway_amount : hint_range(0.0, 0.2) = 0.04; // balanco do vertice

void vertex() {
	// leve balanco tipo chama viva, mais forte no topo
	float sway = sin(TIME * 3.0 + VERTEX.y * 6.0 + VERTEX.x * 4.0) * sway_amount * VERTEX.y;
	VERTEX.x += sway;
}

void fragment() {
	vec2 uv = UV;

	// ruido subindo (efeito de chama subindo)
	vec2 scroll_uv = uv + vec2(0.0, -TIME * speed);
	float n1 = texture(noise_tex, scroll_uv * 1.5).r;
	float n2 = texture(noise_tex, scroll_uv * 3.0 + vec2(0.35, 0.1)).r;

	// distorce o uv com ruido pra dar turbulencia (mais forte perto da base)
	vec2 distorted_uv = uv + (n1 - 0.5) * distortion_strength * (1.0 - uv.y);

	// mascara do formato de chama: larga embaixo, afina em cima
	float center_dist = abs(distorted_uv.x - 0.5) * 2.0;
	float height_taper = pow(max(1.0 - uv.y, 0.001), flame_sharpness);
	float shape_mask = smoothstep(1.0, 0.15, center_dist / max(height_taper, 0.05));

	// intensidade com flicker do ruido secundario
	float intensity = shape_mask * (0.55 + 0.45 * n2);
	intensity *= (1.0 - uv.y * 0.25); // some um pouco mais perto do topo

	// quantiza em "degraus" pra dar o visual toon (em vez de gradiente suave)
	float banded = floor(clamp(intensity, 0.0, 0.999) * bands) / bands;

	vec3 color;
	if (banded > 0.66) {
		color = color_core.rgb;
	} else if (banded > 0.33) {
		color = color_mid.rgb;
	} else {
		color = color_edge.rgb;
	}

	float alpha = smoothstep(0.05, 0.35, intensity);

	ALBEDO = color;
	EMISSION = color * 2.2; // brilho pra destacar com bloom
	ALPHA = alpha;
}