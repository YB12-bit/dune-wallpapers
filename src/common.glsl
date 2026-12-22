#version 300 es
precision highp float;
uniform vec2 R; uniform float T; out vec4 O;
float hash(vec2 p){uvec2 q=uvec2(ivec2(floor(p)));uint n=q.x*1597334673u^q.y*3812015801u;n=(n^(n>>15))*2654435769u;n=(n^(n>>13))*3266489917u;n^=n>>16;return float(n>>8)/16777216.;}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*f*(f*(f*6.-15.)+10.);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
float fbm(vec2 p){float a=.5,s=0.;for(int i=0;i<4;i++){s+=a*noise(p);p=mat2(1.6,1.2,-1.2,1.6)*p;a*=.5;}return s;}
