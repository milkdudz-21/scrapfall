shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
instance uniform float opacity = 1.;
instance uniform float drift = 0.;
uniform sampler2D clouds : repeat_enable, filter_linear_mipmap;
void fragment(){
 vec2 p=UV*2.-1.;
 float envelope=max(0.,1.-dot(p,p));
 float n=texture(clouds,UV*vec2(.87,.53)+vec2(drift,.17*drift)).r;
 ALBEDO=mix(vec3(.74,.25,.09),vec3(1.,.65,.32),n);
 ALPHA=opacity*envelope*envelope*smoothstep(.24,.71,n);
}
