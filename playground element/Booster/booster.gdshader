shader_type spatial;
render_mode unshaded;

uniform sampler2D image : source_color;
uniform float roughness;
uniform float scrolling;

void vertex() {
	ROUGHNESS = roughness;
	// Called for every vertex the material is visible on.
}

void fragment() {
	vec4 color;
	vec2 uv_mod = UV;
	
	uv_mod.y += TIME * scrolling;
		
	color = texture(image, uv_mod);
	ALBEDO = color.rgb;
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
