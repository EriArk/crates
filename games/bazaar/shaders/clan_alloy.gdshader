// SPDX-License-Identifier: GPL-3.0-or-later
shader_type spatial;
// Baked colour alpha is a material tag. The surface stays opaque, including
// the illuminated inlays, so the renderer can keep each module in one batch.
varying float height;
void vertex(){
	height = VERTEX.y;
}
void fragment(){
	float strip = 1.0 - step(.25,COLOR.a);
	float metal = step(.25,COLOR.a) * (1.0-step(.8,COLOR.a));
	vec3 pigment = COLOR.rgb;
	if (OUTPUT_IS_SRGB) pigment = pow(max(pigment,vec3(0.)), vec3(.454545));
	float rim = pow(1.0-max(0.0,dot(NORMAL,VIEW)),3.);
	ALBEDO = pigment * mix(.68,1.,smoothstep(0.,.62,height));
	ROUGHNESS = mix(.58,.34,metal);
	METALLIC = metal*.46;
	EMISSION = strip*pigment*(1.14+.07*sin(TIME*1.8+height*3.)) + rim*metal*vec3(.046,.066,.081);
}
