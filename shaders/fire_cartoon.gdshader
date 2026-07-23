shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;

// ---------------------------------------------------------
// Fogo cartoonizado com corpo 3D real (nao e' um plano/card).
// Deforma os vertices de um mesh solido (ex: CylinderMesh
// afunilado) com ruido, criando volume de verdade visivel
// de qualquer angulo, sem billboard e sem planos cruzados.
//
// Malha recomendada: CylinderMesh
//   - Top Radius   = 0.0 ~ 0.08  (afunila em cima)
//   - Bottom Radius= 0.3 ~ 0.5   (base larga)
//   - Height       = 1.0 ~ 1.5   (defina "Mesh Height" abaixo IGUAL a este valor)
//   - Radial Segments = 10 ~ 14  (poligonos ao redor)
//   - Rings        = 8 ~ 14      (quanto mais, mais suave a deformacao vertical)
// ---------------------------------------------------------

uniform sampler2D noise_tex : hint_default_black, repeat_enable;

uniform vec4 color_core : source_color = vec4(1.0, 0.95, 0.35, 1.0); // amarelo (centro/base)
uniform vec4 color_mid  : source_color = vec4(1.0, 0.5, 0.08, 1.0);  // laranja (meio)
uniform vec4 color_edge : source_color = vec4(0.75, 0.12, 0.05, 1.0); // vermelho (ponta/borda)

uniform float mesh_height : hint_range(0.1, 10.0) = 1.2; // deve bater com o "Height" do CylinderMesh
uniform float speed : hint_range(0.0, 5.0) = 1.6;
uniform float displacement_strength : hint_range(0.0, 1.0) = 0.35; // quanto os vertices se movem
uniform float bands : hint_range(2.0, 10.0) = 4.0; // niveis de cor tipo "toon"
uniform float fresnel_glow : hint_range(0.0, 2.0) = 0.6;

varying float height_ratio; // 0 = base, 1 = ponta da chama

void vertex() {
	// 0 na base, 1 na ponta (assume mesh centralizado, como o CylinderMesh do Godot)
	height_ratio = clamp((VERTEX.y + mesh_height * 0.5) / mesh_height, 0.0, 1.0);

	vec2 scroll_uv = UV + vec2(0.0, -TIME * speed);
	float n1 = texture(noise_tex, scroll_uv * 1.3).r;
	float n2 = texture(noise_tex, scroll_uv * 2.8 + vec2(0.4, 0.15)).r;
	float turbulence = (n1 * 0.6 + n2 * 0.4) - 0.5;

	// empurra o vertice pra fora (no plano XZ), mais forte perto da ponta
	vec2 xz = VERTEX.xz;
	vec2 outward = length(xz) > 0.001 ? normalize(xz) : vec2(0.0);
	float disp = displacement_strength * height_ratio * turbulence;
	VERTEX.x += outward.x * disp;
	VERTEX.z += outward.y * disp;

	// flicker vertical na ponta, da vida extra ao topo da chama
	VERTEX.y += turbulence * 0.18 * height_ratio * mesh_height;
}

void fragment() {
	float n = texture(noise_tex, UV * 3.0 + vec2(0.0, -TIME * speed * 1.4)).r;
	float intensity = clamp((1.0 - height_ratio * 0.55) * (0.6 + 0.4 * n), 0.0, 1.0);

	// quantiza em degraus (visual toon, sem gradiente suave)
	float banded = floor(clamp(intensity, 0.0, 0.999) * bands) / bands;

	vec3 color;
	if (banded > 0.66) {
		color = color_core.rgb;
	} else if (banded > 0.33) {
		color = color_mid.rgb;
	} else {
		color = color_edge.rgb;
	}

	// fresnel: como agora e' geometria real (nao plano chapado), o rim light
	// funciona de verdade e reforca a sensacao de volume nas bordas
	float fresnel = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 2.0);
	color += color_edge.rgb * fresnel * fresnel_glow;

	ALBEDO = color;
	EMISSION = color * 2.0;
}