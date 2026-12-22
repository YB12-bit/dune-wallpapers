#if SCENE==1
const vec3 L=normalize(vec3(-.46,.17,.9)); const float MIR=1., SEED=3.;
#elif SCENE==2
const vec3 L=normalize(vec3(.44,.22,.9)); const float MIR=-1., SEED=58.;
#else
const vec3 L=normalize(vec3(-.8,.42,.55)); const float MIR=1., SEED=77.;
#endif
float gS; // position across the big dune: crest at .72
vec2 worm(){float x=40.-mod(T*2.4+22.,84.);return vec2(x,25.+3.*sin(x*.09));}
float ridge(vec2 p,float f,float warp,float sd){
 float x=p.x*f+noise(p*f*.6+sd)*warp+noise(p*f*1.7+sd+9.)*.22;
 float s=fract(x);gS=s;float u=s/.72,v=(1.-s)/.28;
 return s<.72?mix(u*u*(3.-2.*u),u,.4):v*sqrt(v);}
float height(vec2 p){
 vec2 q=p;q.x*=MIR;q=mat2(.86,.5,-.5,.86)*q;
 q+=SCENE==2?vec2(9.4,63.7):vec2(.37,.71);q.x-=T*.035;
 float far=smoothstep(18.,95.,p.y);
 float amp=(1.1+2.5*noise(q*.045+SEED))*(1.+far*1.5);
 float h=.38*ridge(q+vec2(0,3),.21,1.3,SEED+5.);
 h+=amp*ridge(q,.068,2.1,SEED);
#if SCENE==3
 h*=.62;
 vec2 w=worm();float dx=p.x-w.x,wz=p.y-(25.+3.*sin(p.x*.09));
 float along=dx<0.?exp(-dx*dx*.32):exp(-dx*.07);
 float wd=dx<0.?1.6:1.6+dx*.03;
 h+=1.9*along*exp(-wz*wz/(wd*wd))*(.8+.35*noise(p*1.7));
#endif
 return h;}
vec3 sky(vec3 d){
 float s=max(dot(d,L),0.),y=max(d.y,0.);
#if SCENE==1
 vec3 c=mix(vec3(1.,.53,.24),vec3(.34,.30,.44),smoothstep(0.,.34,y));
 c=mix(c,vec3(.10,.14,.30),smoothstep(.22,.75,y));
 c+=vec3(1.,.42,.12)*pow(s,7.)*.45+vec3(1.,.65,.3)*pow(s,70.)*.6;
 c+=vec3(3.,2.1,1.2)*smoothstep(.99935,.99955,s);
 float cl=fbm(vec2(d.x*2.5+T*.004,d.y*17.+3.));
 c=mix(c,vec3(1.,.50,.32),smoothstep(.48,.8,cl)*.45*smoothstep(.02,.12,y)*(1.-smoothstep(.25,.5,y)));
 return c;
#elif SCENE==2
 vec3 c=mix(vec3(.115,.15,.25),vec3(.012,.02,.055),smoothstep(0.,.5,y));
 vec2 g=d.xy/d.z;
 float band=exp(-pow((g.y-.34+g.x*.42)*4.5,2.));
 c+=vec3(.10,.085,.14)*band*fbm(g*7.+3.)*1.3;
 for(int k=0;k<2;k++){vec2 z=g*(k==0?95.:170.);vec2 i=floor(z);float r=hash(i+float(k)*31.);
  if(r>.93-band*.05){vec2 o=vec2(hash(i+3.),hash(i+7.))*.6+.2;
   c+=mix(vec3(.7,.8,1.),vec3(1.,.8,.6),hash(i+11.))*smoothstep(.17,.0,length(fract(z)-o))*(.25+.85*hash(i+5.))*(.72+.28*sin(T*(.6+2.*hash(i+2.))+r*900.))*smoothstep(.0,.12,y);}}
 for(int k=0;k<2;k++){
  vec2 m=k==0?L.xy/L.z:vec2(.27,.285);float rad=k==0?.082:.032;
  vec2 e=(g-m)/rad;float l=length(e);
  c+=vec3(.45,.55,.8)*exp(-l*(k==0?.75:1.1))*(k==0?.34:.16);
  if(l<1.03){vec3 n=vec3(e,sqrt(max(0.,1.-l*l)));
   float lit=clamp(dot(n,normalize(vec3(-.55,.35,.62)))*1.25+.04,0.,1.);
   float tex=.62+.55*fbm(e*2.6+float(k)*8.);
   vec3 mc=(k==0?vec3(1.05,.98,.86):vec3(1.,.66,.46))*lit*tex*1.15+c*.35;
   c=mix(c,mc,smoothstep(1.02,.97,l));}}
 return c;
#else
 vec3 c=mix(vec3(.86,.64,.41),vec3(.50,.42,.36),smoothstep(0.,.5,y));
 c+=vec3(.9,.6,.3)*pow(s,8.)*.35;
 c=mix(c,vec3(.95,.72,.47),.4*fbm(vec2(d.x*2.-T*.012,d.y*8.)));
 return c;
#endif
}
void main(){
 vec2 uv=(gl_FragCoord.xy-.5*R)/R.y;
 vec3 ro=vec3(1.4*sin(T*.027),5.6+.25*sin(T*.041),0.);
 float yaw=.045*sin(T*.021);
#if SCENE==3
 ro.y=5.1;
#endif
 vec3 d=normalize(vec3(uv.x,uv.y-.02,1.18));
 float pt=-.065;d.yz=mat2(cos(pt),-sin(pt),sin(pt),cos(pt))*d.yz;
 d.xz=mat2(cos(yaw),-sin(yaw),sin(yaw),cos(yaw))*d.xz;
#if SCENE==1
 float hz=exp(-abs(d.y)*30.);d.y+=hz*.0016*sin(uv.x*70.+T*2.+sin(uv.y*260.+T*3.));
#endif
 float t=.5+hash(gl_FragCoord.xy)*.15,dust=0.;bool hit=false;
#if SCENE==3
 vec2 w=worm();
#endif
 for(int i=0;i<190;i++){
  vec3 p=ro+d*t;float g=p.y-height(p.xz);float cs=gS;
  if(g<.0015*t){hit=true;break;}
  float st=max(g*mix(.44,.2,smoothstep(15.,80.,t)),.0016*t);
  if(g<1.4&&dust<1.){
   float a=smoothstep(.60,.74,cs)*(1.-smoothstep(.80,1.,cs));
   vec2 f=vec2(p.x*.55-T*1.5*MIR,p.z*.9+p.y*2.4);
   dust+=st*exp(-g*3.6)*a*smoothstep(.42,.85,noise(f)*.65+noise(f*2.7)*.35)*.55;}
#if SCENE==3
  vec2 q=p.xz-w;q.x-=max(0.,min(q.x,14.));
  float cl=exp(-dot(q,q)*.10-max(g,0.)*.75);
  if(cl>.02)dust+=st*cl*.95*smoothstep(.25,.8,fbm(vec2(p.x*.7-T*.5,p.y*1.1-T*.7+p.z*.4)));
#endif
  t+=st;if(t>170.||(d.y>0.&&p.y>12.))break;}
 if(!hit&&d.y<-.01&&t<170.)hit=true;
 vec3 bg=sky(d),c=bg;
#if SCENE==1
 vec3 alb=vec3(.80,.43,.20),sun=vec3(2.7,1.50,.72),amb=vec3(.30,.22,.30),dc=vec3(1.35,.78,.42);float fog=.0135;
#elif SCENE==2
 vec3 alb=vec3(.42,.44,.52),sun=vec3(.62,.72,.98),amb=vec3(.050,.070,.135),dc=vec3(.30,.36,.52);float fog=.0085;
#else
 vec3 alb=vec3(.76,.50,.29),sun=vec3(1.55,1.18,.80),amb=vec3(.36,.29,.25),dc=vec3(.93,.68,.43);float fog=.015;
#endif
 if(hit){
  vec3 p=ro+d*t;float e=.012+.0022*t;
  float h0=height(p.xz);
  vec3 n=normalize(vec3(h0-height(p.xz+vec2(e,0)),e,h0-height(p.xz+vec2(0,e))));
  vec3 gn=n;
  float fade=exp(-t*.075);
  vec2 r=p.xz;r.x*=MIR;
  float ph=r.x*13.+r.y*4.+noise(r*.9)*7.+noise(r*3.)*1.6-T*.25;
  n.x+=MIR*cos(ph)*.17*fade*smoothstep(.72,.95,gn.y);
  n+=(vec3(hash(floor(p.xz*90.)),.5,hash(floor(p.xz*90.)+9.))-.5)*.16*exp(-t*.12);
  n=normalize(n);
  float sh=1.,s=.12+.01*t;
  if(dot(gn,L)>0.){for(int i=0;i<36;i++){vec3 q=p+L*s;float g=q.y-height(q.xz);
   sh=min(sh,.5+.5*g/(.05*s+.02));if(sh<=0.||q.y>9.)break;s+=max(g*.6,.08+.03*s);}}
  sh=smoothstep(0.,1.,clamp(sh,0.,1.));
  float df=max(dot(n,L),0.);
  float tone=.88+.24*noise(p.xz*.22+20.);
  c=alb*tone*(sun*df*sh*1.25+amb*(.55+.45*n.y)+sun*.07*max(dot(n,normalize(vec3(-L.x,.3,-L.z))),0.));
  c+=sun*alb*pow(max(dot(d,L),0.),5.)*sh*.22*(1.-n.y*.5);
  vec2 cell=floor(p.xz*70.);float gl=hash(cell);
#if SCENE==2
  if(gl>.988)c+=vec3(1.,.50,.16)*pow(.5+.5*sin(T*(.5+gl*40.-39.)+hash(cell+4.)*6.3),8.)*1.6*exp(-t*.07);
  float vein=smoothstep(.60,.80,fbm(p.xz*.16+vec2(T*.01,4.)));
  c+=vec3(.55,.20,.05)*vein*.17*(.4+sh*df);
#else
  if(gl>.99)c+=sun*pow(.5+.5*sin(T*1.5+gl*3000.),12.)*sh*.35*exp(-t*.15);
#endif
  vec3 hd=normalize(vec3(d.x,.015,d.z));
  c=mix(sky(hd)*(SCENE==1?.88:1.),c,exp(-t*fog));}
 c=mix(c,dc*(.75+.5*pow(max(dot(d,L),0.),4.)),1.-exp(-dust*(SCENE==2?.6:.85)));
#if SCENE==2
 // floating motes of spice
 for(int k=0;k<3;k++){float z=7.+float(k)*5.;vec2 q=uv*z+vec2(-T*(.10+.05*float(k)),sin(T*.13+float(k))*.4);vec2 i=floor(q);
  float r=hash(i+float(k)*17.);if(r>.62){vec2 o=.5+.3*vec2(sin(T*.31+r*40.),cos(T*.23+r*70.));
   float l=length(fract(q)-o);c+=vec3(1.,.47,.14)*(exp(-l*l*1500.)*.8+exp(-l*l*160.)*.08)*(.4+.6*sin(T*.7+r*90.)*sin(T*.7+r*90.))*smoothstep(.32,-.2,uv.y);}}
#endif
#if SCENE==1
 c*=vec3(.60,.50,.47);
#elif SCENE==3
 c=pow(c,vec3(1.35))*vec3(.62,.50,.42);
#else
 c=pow(c,vec3(1.18))*.60;
#endif
 c*=1.-.32*dot(uv,uv);
 c=c*(2.51*c+.03)/(c*(2.43*c+.59)+.14);
 c=pow(clamp(c,0.,1.),vec3(1./2.2));
 O=vec4(c+(hash(gl_FragCoord.xy+fract(T)*61.)-.5)*.014,1);}
