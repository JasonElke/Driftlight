shader_type canvas_item;
uniform vec3 hue : source_color = vec3(.02,.46,.54);
uniform vec3 base : source_color = vec3(.013,.045,.119);
void fragment(){
 vec2 p=UV;
 float t=TIME*0.18;
 float u=p.x+p.y*.24+.013*sin(6.*p.y+t);
 float beam=.45+.25*sin(29.*u+t)+.18*sin(53.*u-t)+.12*sin(115.*u+2.*t);
 float light=max(0.,1.-length((p-vec2(.57,-.12))*vec2(1.36,.85)));
 vec3 c=mix(base,hue,light*light*(.7+.55*beam));
 c+=vec3(.01,.085,.13)*(1.-p.y);
 c+=.012*(fract(sin(dot(floor(p*vec2(1280.,720.)),vec2(12.9898,78.233)))*43758.5453)-.5);
 COLOR=vec4(c*COLOR.rgb,1.);
}
