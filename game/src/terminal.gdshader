shader_type spatial;
render_mode unshaded, shadows_disabled;

uniform vec3 department : source_color;
uniform bool active = true;
uniform float phase = 0.0;

void fragment() {
 vec2 p = UV;
 vec3 paper = vec3(0.76,0.87,0.88);
 vec3 ink = vec3(0.04,0.12,0.18);
 vec3 color = paper;
 if (p.y < 0.14) {
  color = department;
 } else if (p.x < 0.18) {
  color = mix(ink,department,0.35);
  if (fract(p.y*8.0)<0.35 && abs(p.x-0.09)<0.045) color=paper;
 } else {
  float line = (p.y-0.23)*10.0;
  float number = floor(line);
  float cursor = floor(phase*16.0)/16.0;
  float width = number==5.0 ? cursor : 0.45+0.15*sin(number*7.0);
  if (line>=0.0 && line<6.0 && fract(line)<0.39 && p.x>0.26 && p.x<0.26+width)
   color = mix(ink,department,0.22);
 }
 ALBEDO = color;
 if (!active) ALBEDO = vec3(0.025);
}
