vec3 pal(vec3 a,vec3 b,vec3 c,vec3 d){float x=fract(T/240.)*4.;float f=smoothstep(.45,1.,fract(x));int i=int(x);
 return i==0?mix(a,b,f):i==1?mix(b,c,f):i==2?mix(c,d,f):mix(d,a,f);}
float prof(float x,out float s){x+=noise(vec2(x*.7,1.))*.75;s=fract(x);float i=floor(x);
 float a=.45+.55*hash(vec2(i,3.)),u=s/.64,v=(1.-s)/.36;
 return a*(s<.64?mix(u*u*(3.-2.*u),u,.3):v*v*(3.-2.*v)*.55+v*.45);}
void main(){
 vec2 uv=gl_FragCoord.xy/R.y;float asp=R.x/R.y;
 // sunset, dusk, night, dawn
 vec3 top=pal(vec3(.29,.16,.30),vec3(.10,.09,.24),vec3(.025,.035,.10),vec3(.30,.36,.52));
 vec3 hor=pal(vec3(.99,.60,.33),vec3(.78,.33,.35),vec3(.12,.17,.32),vec3(.98,.76,.62));
 vec3 lit=pal(vec3(.93,.46,.22),vec3(.60,.24,.27),vec3(.13,.17,.31),vec3(.89,.58,.43));
 vec3 shd=pal(vec3(.36,.12,.17),vec3(.17,.075,.19),vec3(.025,.035,.095),vec3(.39,.24,.33));
 vec3 orb=pal(vec3(1.,.87,.62),vec3(1.,.62,.45),vec3(.86,.90,1.),vec3(1.,.95,.84));
 vec3 c=mix(hor,top,smoothstep(.36,1.02,uv.y));
 float night=pal(vec3(0),vec3(.35),vec3(1),vec3(0)).x;
 vec2 z=uv*75.,i=floor(z);if(hash(i)>.95)c+=night*smoothstep(.13,0.,length(fract(z)-.5))*(.5+.4*sin(T+hash(i+2.)*50.))*smoothstep(.45,.7,uv.y);
 vec2 sp=vec2(asp*.64,.655+.02*sin(T*.02));float l=length(uv-sp);
 c+=orb*exp(-l*5.)*.24;c=mix(c,orb,smoothstep(.1312,.1300,l));
 for(int k=0;k<6;k++){
  float f=float(k)/5.,sc=mix(3.1,.62,pow(f,.8)),x=uv.x*sc+T*mix(.0025,.013,f)+float(k)*17.3;
  float s,s2,base=mix(.40,-.10,pow(f,1.05)),amp=mix(.085,.36,f);
  float h=base+amp*prof(x,s);float dd=h-uv.y;
  float m=smoothstep(-.0009,.0009,dd);
  if(m>0.){float q=max(dd,0.)/amp;
   prof(x-(q*.42+.10*sin(q*5.+float(k)*2.))*.8,s2);
   float edge=.0022*sc+q*.05;
   float isl=smoothstep(.64-edge,.64+edge,s2)*(1.-smoothstep(.90,1.,s2));
   vec3 lc=mix(lit,shd,.05+.38*f)*(1.-.30*clamp(q,0.,1.3)),sc2=mix(shd,shd*.55,f);
   float rp=sin((dd*mix(420.,120.,f)+noise(vec2(x*5.,dd*18.))*7.));
   lc*=1.+.035*rp*f;
   vec3 a=mix(lc,sc2,isl*.9);
   a+=orb*.20*exp(-max(dd,0.)*260.)*(1.-isl);
   a=mix(a,hor,(1.-f)*.62*exp(-f*1.3)+.16*(1.-f)*clamp(q,0.,1.));
   c=mix(c,a,m);}
  // sand lifting off each crest
  float up=-dd;if(up>0.&&up<.06){float g=noise(vec2(x*9.-T*.35,up*90.+float(k)*5.))*noise(vec2(x*2.5-T*.2,float(k)));
   c=mix(c,mix(lit,orb,.5),g*exp(-up*85.)*.75*smoothstep(.45,.64,s)*(1.-smoothstep(.75,1.,s)));}}
 float v=length((gl_FragCoord.xy-.5*R)/R.y);c*=1.-.16*v*v;
 O=vec4(c+(hash(gl_FragCoord.xy+fract(T)*53.)-.5)*.013,1);}
