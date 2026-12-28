shader_type spatial;
// Uçağın en sade çizimi: ekran kartı ayrıntılı malzemeyi kaldıramazsa kullanılır
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
global uniform vec3 g_sun; global uniform vec3 g_suncol; global uniform vec3 g_amb;
uniform sampler2D doku : filter_linear_mipmap, repeat_disable; varying vec3 li;
void vertex(){ vec3 n=normalize(mat3(MODEL_MATRIX)*NORMAL); li=g_amb*(0.9+0.35*n.y)+g_suncol*0.8*max(dot(n,g_sun),0.0); }
void fragment(){ vec3 c=texture(doku,UV).rgb*COLOR.rgb; ALBEDO=c*sqrt(clamp(li,0.02,1.0)); }
