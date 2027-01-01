shader_type spatial;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float hash(vec2 p) {
 vec3 p3=fract(vec3(p.xyx)*.1031);
 p3+=dot(p3,p3.yzx+33.33);
 return fract((p3.x+p3.y)*p3.z);
}
float noise(vec2 p){
 vec2 i=floor(p),f=fract(p);
 f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
void fragment(){
 vec2 p=world.xz;
 float broad=noise(p*.32);
 float grains=noise(p*11.)*.09+noise(p*46.)*.085;
 float streak=noise(p*vec2(.66,3.4)+broad*4.);
 float beds=noise(p*1.65+streak*.44);
 float ripples=sin(28.*p.y+5.*noise(p*.95)+p.x*4.);
 float level=clamp(broad*.52+beds*.25+streak*.18+grains,0.,1.);
 ALBEDO=mix(vec3(.255,.034,.021),vec3(.68,.185,.058),level+smoothstep(.53,.55,level)*.07);
 ALBEDO*=.88+grains+ripples*.026;
 ROUGHNESS=.94;
}
