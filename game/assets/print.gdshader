shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
instance uniform float opacity = 1.0;
void fragment(){
 vec2 p = (UV-.5)*2.;
 p.x=abs(p.x);
 float edge=max(p.x+.6*max(abs(p.y)-.67,0.),abs(p.y));
 float sole=1.-smoothstep(.85,.96,edge);
 float lug=1.-smoothstep(.036,.079,abs(fract((p.y-.22*p.x)*4.0)-.5)*.27);
 float heel=smoothstep(.065,.16,abs(p.y-.23));
 float rim=smoothstep(.81,.87,edge)*(1.-smoothstep(.93,1.,edge));
 ALBEDO=mix(vec3(.106,.021,.009),vec3(.92,.36,.12),rim);
 ALPHA=opacity*(sole*(.27+.51*lug)*heel+.33*rim);
}
