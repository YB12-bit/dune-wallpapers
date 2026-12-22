uniform sampler2D F;
vec4 fig(vec2 uv){vec2 q=uv*R.y/R+.5;return (q.x<0.||q.x>1.||q.y<0.||q.y>1.)?vec4(0):texture(F,q);}
float rimL(vec2 uv,vec2 d){float s=0.;for(int i=1;i<=5;i++)s+=fig(uv+d*float(i)).a;return 1.-s*.2;}
float grain(){return (hash(gl_FragCoord.xy+fract(T)*61.)-.5)*.016;}
#if SCENE==5
const float V=.0912; // ground speed matching the walk
float rock(float x){return -.445+.095*noise(vec2(x*1.1,2.))+.012*noise(vec2(x*5.,7.));}
float dune(vec2 p){float x=p.x*.16+noise(p*.13)*1.7+noise(p*.35)*.3,s=fract(x);
 return (.35+1.5*noise(p*.06+9.))*(s<.74?mix(s/.74*s/.74*(3.-2.*s/.74),s/.74,.35):pow((1.-s)/.26,1.4));}
void main(){vec2 uv=(gl_FragCoord.xy-.5*R)/R.y;
 float y=uv.y+.5;
 vec3 c=mix(vec3(1.,.735,.12),vec3(.945,.60,.045),smoothstep(.25,1.05,y));
 c=mix(c,vec3(1.,.80,.27),exp(-pow((y-.27)*5.,2.))*.6);
 c+=(fbm(vec2(uv.x*1.4+T*.006,uv.y*7.))-.45)*vec3(.05,.05,.03);
 for(int k=0;k<2;k++){
  vec2 m=k==0?vec2(-.16+T*.00002,.27):vec2(.53,.34);float rad=k==0?.262:.33;vec2 e=(uv-m)/rad;float l=length(e);
  if(l<1.02){vec3 n=vec3(e,sqrt(max(0.,1.-l*l)));
   float cr=0.;for(int j=0;j<3;j++){float z=4.+float(j)*6.;vec2 q=e/(.45+.55*n.z)*z+float(k*9+j*5),i=floor(q);float r=.18+.24*hash(i+3.);
     float dd=length(fract(q)-.5-.15*vec2(hash(i)-.5,hash(i+8.)-.5))/r;cr+=(smoothstep(1.25,1.,dd)*smoothstep(.55,1.,dd)-.55*smoothstep(1.,.2,dd))*step(.45,hash(i+5.))/(1.+float(j)*.6);}
   float li=dot(n,normalize(k==0?vec3(.88,-.30,-.42):vec3(.93,-.16,-.62)));
   float lit=smoothstep(.0,.42,li+cr*.055+(fbm(e*4.)-.5)*.42+(fbm(e*14.)-.5)*.16);
   c=mix(c,vec3(1.,.90,.52),lit*(k==0?.62:.5)*(.55+.8*fbm(e*6.+4.)+.09*cr)*smoothstep(1.004,.994,l)*smoothstep(-.12,.12,uv.y));}}
 // dune sea
 float hz=-.285;
 if(uv.y<hz+.05){vec3 ro=vec3(T*.55,3.3,0),d=normalize(vec3(uv.x,uv.y-hz-.012,1.25));float t=3.;bool hit=false;
  for(int i=0;i<110;i++){vec3 p=ro+d*t;float g=p.y-dune(p.xz);if(g<.001*t){hit=true;break;}t+=max(g*.42,.003*t);if(t>130.)break;}
  if(!hit&&d.y<-.005&&t<130.)hit=true;
  if(hit){vec3 p=ro+d*t;float e=.02+.002*t,h=dune(p.xz);vec3 n=normalize(vec3(h-dune(p.xz+vec2(e,0)),e,h-dune(p.xz+vec2(0,e))));
   float df=clamp(dot(n,normalize(vec3(-.75,.42,.35))),0.,1.);
   vec3 a=mix(vec3(.80,.40,.02),vec3(1.,.78,.20),smoothstep(.05,.75,df));
   a*=.97+.05*sin(p.x*9.+noise(p.xz*1.3)*6.)*exp(-t*.06);
   c=mix(vec3(1.,.765,.19),a,exp(-t*.021));}}
 // sand streaming low over the dunes
 float st=noise(vec2(uv.x*3.5+T*.32,uv.y*42.))*.6+noise(vec2(uv.x*8.+T*.6,uv.y*85.))*.4;
 c=mix(c,vec3(1.,.83,.36),smoothstep(.45,.85,st)*.55*exp(-pow((uv.y+.345)*15.,2.)));
 float gx=.10;vec2 fu=uv-vec2(0,rock(gx+T*V)+.40-.004);
 vec4 f=fig(fu);float al=f.a;
 float rim=al*rimL(fu,vec2(.0011,.0010));
 vec3 fc=mix(vec3(.20,.035,.012),vec3(.66,.17,.03),f.r*2.2/max(al,.01)*.8)+vec3(.75,.32,.05)*rim*.65;
 fc=mix(fc,vec3(.62,.20,.03),smoothstep(-.18,-.42,uv.y)*.35);
 c=mix(c,fc,al);
 float wx=uv.x+T*V,rk=rock(wx);
 if(uv.y<rk+.002){vec2 p=vec2(wx,(uv.y-rk)*2.3);p.x+=.25*p.y;p+=.05*noise(p*9.);float tx=fbm(p*vec2(8.,11.)+3.)+.5*abs(2.*noise(p*vec2(5.,13.))-1.)+.25*noise(p*55.),t2=fbm(p*vec2(8.,11.)+vec2(3.10,3.16))+.5*abs(2.*noise(p*vec2(5.,13.)+vec2(.07,.13))-1.)+.25*noise(p*55.+vec2(.4,.6));
  float lt=clamp((tx-t2)*1.7+.40,0.,1.)+.35*exp((uv.y-rk)*60.);
  vec3 a=mix(vec3(.36,.035,.012),vec3(.86,.27,.035),lt);a=mix(a,vec3(.34,.03,.015),smoothstep(0.,-.13,uv.y-rk)*.65);
  float sh=smoothstep(.10,.0,abs(uv.x-gx+.07+ (uv.y-rk)*.8))*smoothstep(-.05,-.0,uv.y-rk);a*=1.-.45*sh;
  c=mix(c,a,smoothstep(.002,-.001,uv.y-rk));}
 float s2=noise(vec2(uv.x*4.+T*.75,uv.y*60.))*noise(vec2(uv.x*1.7+T*.45,3.));
 c=mix(c,vec3(1.,.68,.22),smoothstep(.25,.7,s2)*.55*exp(-pow((uv.y-rk-.006)*42.,2.)));
 for(int k=0;k<2;k++){float z=11.+float(k)*8.;vec2 q=uv*z+vec2(T*(1.3+.7*float(k)),.5*sin(T*.6+uv.x*3.)),i=floor(q);float r=hash(i+float(k)*7.);
  if(r>.72)c=mix(c,vec3(.72,.27,.03),smoothstep(.055,.0,length((fract(q)-.5-.3*vec2(hash(i+1.)-.5,hash(i+2.)-.5))*vec2(.45,1.)))*.6*smoothstep(.0,-.35,uv.y));}
 c*=1.-.13*dot(uv,uv);O=vec4(c+grain(),1);}
#elif SCENE==6
float billow(vec2 p){float s=0.,a=.5;for(int i=0;i<5;i++){s+=a*(1.-abs(2.*noise(p)-1.));p=mat2(1.6,1.2,-1.2,1.6)*p+T*.03;a*=.5;}return s;}
vec3 clouds(vec3 c,vec2 uv,float base,float sc,float sp,vec3 li,vec3 da,float op){
 vec2 p=vec2(uv.x*sc+T*sp,uv.y*sc*1.25-T*.02);float b=billow(p),b2=billow(p+vec2(-.05,.13));
 float top=base+.17*(fbm(vec2(uv.x*2.1+T*sp*.6,sc))-.4)+.09*(b-.5);
 float a=smoothstep(.0,.055,top-uv.y);float l=clamp(.52+(b-b2)*2.1+(uv.y-top)*1.6+.18,0.,1.);
 return mix(c,mix(da,li,l),a*op);}
void main(){vec2 uv=(gl_FragCoord.xy-.5*R)/R.y;
 vec2 sp=vec2(.03,.13);float sd=length(uv-sp);
 vec3 c=mix(vec3(.93,.69,.33),vec3(1.,.965,.82),smoothstep(-.35,.42,uv.y));
 float side=smoothstep(.35,.98,abs(uv.x-.02))*smoothstep(.42,-.15,uv.y);
 c=mix(c,vec3(.50,.26,.09),side*(.55+.5*fbm(uv*2.2+vec2(T*.02,0.))));
 c+=vec3(1.,.82,.45)*exp(-sd*4.6)*.55;c=mix(c,vec3(1.,.995,.93),smoothstep(.172,.160,sd));
 // sand thrown up around the worm
 for(int k=0;k<3;k++){float X=k==0?-.62:k==1?-.40:.17;float H=k==1?.42:.31;
  float w=.11+.10*(uv.y+.3);float env=exp(-pow((uv.x-X-.05*sin(uv.y*6.+float(k)))/w,2.))*smoothstep(H,H-.38,uv.y+.06*sin(T*.23+float(k)*2.));
  float n=fbm(vec2(uv.x*9.+float(k)*5.,uv.y*4.2-T*.11))*.7+fbm(vec2(uv.x*26.,uv.y*15.-T*.32))*.42;
  c=mix(c,vec3(.70,.45,.19),smoothstep(.40,.72,n*env*1.45)*.62);}
 // the worm
 float rise=.022*sin(T*.21)+.008*sin(T*.63);vec2 W=vec2(-.33+.012*sin(T*.17),-.10+rise);
 float bx=(uv.x-W.x-.11)/.50;float top=W.y-.42+.735*pow(max(0.,1.-bx*bx),.62)+.007*sin(uv.x*60.+noise(uv*20.)*4.);
 float body=smoothstep(.003,-.003,uv.y-top)*step(abs(bx),1.);
 vec2 m=(uv-W)/vec2(.262,.250);float r=length(m);vec2 dr=m/max(r,.001);
 float ed=noise(dr*7.+3.)*.05+noise(dr*19.)*.025;
 if(body>0.||r<1.2){
  float ring=r*11.+noise(uv*9.)*1.1;float fold=pow(.5+.5*sin(ring*2.2),1.6);
  vec3 b=mix(vec3(.40,.215,.08),vec3(.80,.55,.27),fold*.55+.5*fbm(uv*vec2(22.,30.))-.05);
  b=mix(b,vec3(1.,.83,.50),smoothstep(-.09,0.,uv.y-top)*.62);
  b=mix(b,vec3(.93,.72,.40),.18+.25*smoothstep(.1,.6,uv.x-W.x));
  c=mix(c,b,body);
  float lip=1.05+ed;
  if(r<lip+.02){
   float open=.27+.03*sin(T*.42);
   float fr=noise(dr*(30.)+T*.05)*.55+noise(dr*68.+r*1.5)*.55;
   float len=open+.16*noise(dr*24.+7.);
   vec3 in1=mix(vec3(.13,.05,.015),vec3(.99,.77,.40),smoothstep(.42,.86,fr)*smoothstep(.12,.95,r));
   in1*=.32+.95*smoothstep(.1,1.,r);in1=mix(in1,vec3(.075,.028,.01),smoothstep(len+.07,len-.03,r));
   vec3 lp=mix(vec3(.30,.15,.055),vec3(.93,.68,.36),clamp(.45+.55*dr.y+.35*(noise(dr*30.)-.5),0.,1.));
   vec3 q=mix(in1,lp,smoothstep(.885+ed*.6,.93+ed*.6,r));q*=1.-.45*smoothstep(.1,0.,abs(r-.90));
   q=mix(q,vec3(.93,.70,.38),.12);
   c=mix(c,q,smoothstep(lip+.012,lip-.012,r));}}
 c+=vec3(1.,.75,.36)*exp(-sd*5.)*.16;
 // sand pouring off its back
 float pr=noise(vec2(uv.x*46.,uv.y*5.+T*.55))*noise(vec2(uv.x*11.,uv.y*2.+T*.25+4.));
 c=mix(c,vec3(.96,.76,.44),smoothstep(.25,.6,pr)*.5*body*smoothstep(-.30,.02,uv.y)*smoothstep(1.,1.25,r));
 c=clouds(c,uv,-.19-.05*cos(uv.x*3.),2.6,.030,vec3(1.,.84,.53),vec3(.63,.37,.15),.88);
 vec4 f=fig(uv);float al=f.a,far=clamp(f.b/max(al,.01)*1.7,0.,1.);
 vec2 ld=normalize(sp-uv);
 float rim=al*rimL(uv,ld*mix(.0022,.0008,far))*1.15;
 vec3 fc=mix(vec3(.085,.032,.014),vec3(.50,.235,.085),clamp(f.r/max(al,.01)*2.,0.,1.));
 fc=mix(fc,vec3(.60,.36,.15),far*.30);fc+=vec3(1.,.60,.22)*rim*.62*exp(-length(uv-sp)*1.1);
 if(far>.5){c=mix(c,fc,al);}
 c=clouds(c,uv,-.325+.10*smoothstep(.2,.9,uv.x),3.7,.052,vec3(1.,.80,.47),vec3(.52,.27,.09),.85);
 float gd=-.445+.014*noise(vec2(uv.x*4.,1.))+.004*noise(vec2(uv.x*30.,4.));
 vec3 G=mix(vec3(.10,.038,.016),vec3(.42,.20,.07),fbm(vec2(uv.x*16.,uv.y*60.))*.8);G+=vec3(1.,.6,.22)*smoothstep(-.012,0.,uv.y-gd)*.35;
 c=mix(c,G,smoothstep(.002,-.002,uv.y-gd));
 if(far<=.5)c=mix(c,fc,al);
 float w=noise(vec2(uv.x*3.-T*-.5,uv.y*22.))*fbm(vec2(uv.x*2.+T*.3,uv.y*6.));
 c=mix(c,vec3(.98,.74,.40),smoothstep(.2,.55,w)*.5*exp(-pow((uv.y+.41)*13.,2.)));
 for(int k=0;k<3;k++){float z=6.+float(k)*5.;vec2 q=uv*z+vec2(T*(.35+.2*float(k)),-T*.10+.4*sin(T*.4+float(k))),i=floor(q);float r2=hash(i+float(k)*17.);
  if(r2>.66){float l=length(fract(q)-.5-.3*vec2(sin(T*.5+r2*40.),cos(T*.4+r2*70.)));c+=vec3(1.,.62,.18)*(exp(-l*l*1300.)*.9+exp(-l*l*170.)*.12)*smoothstep(.15,-.35,uv.y);}}
 c*=1.-.22*dot(uv,uv);O=vec4(pow(clamp(c,0.,1.),vec3(1.10))+grain(),1);}
#else
float edge(float x){return .135+.055*sin(x*1.9+.6)+.035*noise(vec2(x*3.,4.))-.05*smoothstep(-.2,-.9,x);}
float seg(vec2 p,vec2 a,vec2 b){p-=a;b-=a;return length(p-b*clamp(dot(p,b)/dot(b,b),0.,1.));}
void main(){vec2 uv=(gl_FragCoord.xy-.5*R)/R.y;uv.x+=.004*sin(T*.13);
 vec3 c;
 float eg=edge(uv.x);
 // cliff
 vec2 q=uv+vec2(0,.05*uv.x);float big=fbm(q*vec2(2.3,3.1)+5.),str=fbm(q*vec2(15.,4.)+big*3.),fine=fbm(q*vec2(38.,26.));
 float b2=fbm((q+vec2(-.018,.022))*vec2(2.3,3.1)+5.),s2=fbm((q+vec2(-.006,.008))*vec2(15.,4.)+b2*3.);
 vec2 cw0=q*vec2(1.7,2.6)+.6*fbm(q*3.);vec2 oo=vec2(-.05,.07);float rg=abs(2.*noise(cw0)-1.)+.5*abs(2.*noise(cw0*2.3+4.)-1.)+.25*abs(2.*noise(cw0*5.1)-1.),rg2=abs(2.*noise(cw0+oo)-1.)+.5*abs(2.*noise((cw0+oo)*2.3+4.)-1.)+.25*abs(2.*noise((cw0+oo)*5.1)-1.);
 float li=clamp(.55+(rg-rg2)*1.5+(big-b2)*3.+(str-s2)*2.2,0.,1.)*(.55+.45*smoothstep(.05,.5,rg));
 c=mix(vec3(.31,.20,.115),vec3(1.,.83,.60),li)*(.82+.42*fine);
 float pit=smoothstep(.60,.72,fbm(q*vec2(9.,5.5)+17.));c=mix(c,vec3(.16,.095,.05),pit*.75);
 float cave=eg+.075+.055*fbm(vec2(uv.x*3.,8.))+.05*sin(uv.x*2.6+2.);
 c=mix(c,vec3(.105,.062,.036)*(.7+.8*fine),smoothstep(.012,-.02,uv.y-cave)*.94);
 // pale sand shelf, then the slope
 float shelf=eg+.03+.035*noise(vec2(uv.x*4.+2.,1.));
 vec3 sand=mix(vec3(.93,.83,.66),vec3(.70,.55,.38),fbm(uv*vec2(8.,20.))*.9);
 c=mix(c,sand,smoothstep(.002,-.002,uv.y-shelf));
 float v0=eg-uv.y;
 if(v0<.0){}else c=mix(c,vec3(.25,.165,.10),smoothstep(0.,.035,v0));
 // the crowd: rows of people, far to near
 const float A=.017,B=.088,K=B*.36;
 float base=v0+.03;
 if(base>-.03){float n0=floor(log((A+B*max(base,0.))/A)/K);
  for(int j=0;j<7;j++){float n=n0+float(j)-0.;if(n<0.)continue;
   float v=(A*exp(K*n)-A)/B-.03,h=A+B*(v+.03);
   float cw=h*.56,xx=uv.x/cw+hash(vec2(n,1.))*7.;
   for(int s=0;s<2;s++){float id=floor(xx)+float(s)*(fract(xx)>.5?1.:-1.);vec2 k=vec2(id,n);
    float r=hash(k),r3=hash(k+31.);if(n<7.&&r3>.12+n*.13)continue;
    float xc=(id+.5+(r-.5)*.55-hash(vec2(n,1.))*7.)*cw;
    float wave=noise(vec2(xc*2.6-T*.42,n*.05+T*.12));
    float up=smoothstep(.36,.60,wave+.35*(r3-.5));
    float hop=up*.09*abs(sin(T*(3.1+r)+r*30.));
    vec2 p=vec2(uv.x-xc,uv.y-(edge(xc)-v))/(h*(.85+.3*r3));p.y-=hop;
    if(p.y<-.1||p.y>1.35||abs(p.x)>.5)continue;
    float bd=abs(p.x)-mix(.17,.135,clamp(p.y/.66,0.,1.))+.10*smoothstep(.60,.76,p.y);bd=max(bd,p.y-.72-.05*(1.-abs(p.x)*9.));
    float d=min(bd,length(p-vec2(0,.84))-.088);float hd=length(p-vec2(0,.85))-.092;
    float sg=r>.5?1.:-1.,sw=.10*sin(T*(3.4+r*1.5)+r*50.);
    vec2 el=mix(vec2(sg*.17,.45),vec2(sg*.15,.90),up),ha=mix(vec2(sg*.13,.28),vec2(sg*(.13+sw),1.20),up);
    d=min(d,min(seg(p,vec2(sg*.08,.68),el),seg(p,el,ha))-.030);
    if(r3>.6){d=min(d,seg(p,vec2(-sg*.08,.68),mix(vec2(-sg*.15,.42),vec2(-sg*(.17-sw),1.12),up))-.030);}
    float aa=1.1/(R.y*h),a=smoothstep(aa,-aa,d);
    vec3 robe=mix(vec3(.34,.23,.15),vec3(.98,.82,.60),hash(k+9.)*hash(k+9.)*.6+.4*r);
    vec3 pc=robe*(.42+.85*smoothstep(.12,-.10,p.x+.02))*mix(.45,1.,smoothstep(.0,.62,p.y));
    pc=mix(pc,vec3(.13,.08,.05)+vec3(.45,.33,.20)*smoothstep(.02,-.08,p.x),smoothstep(aa,-aa,hd));c=mix(c*mix(1.,.62,smoothstep(.16,.0,d)),pc,a);
   }}}
 // drifting dust and light
 float dz=fbm(vec2(uv.x*1.6+T*.035,uv.y*3.-T*.01));c=mix(c,vec3(.80,.64,.44),smoothstep(.35,.85,dz)*.34*smoothstep(-.45,.1,uv.y));
 c*=.86+.24*smoothstep(.35,.7,fbm(vec2(uv.x*.9+T*.02,uv.y*1.2+3.)));
 // rock and leader
 float rk=-.402-.17*pow(abs(uv.x-.0)*1.25,2.)-.012*(noise(vec2(uv.x*7.,2.))-.5);
 vec4 f=fig(uv);float rim=f.a*rimL(uv,vec2(-.0008,.0012));
 vec3 fc=mix(vec3(.022,.020,.018),vec3(.115,.090,.066),clamp(f.r/max(f.a,.01)*2.,0.,1.))+vec3(.50,.37,.22)*rim*.55;
 c=mix(c,fc,f.a);
 vec3 rc=mix(vec3(.030,.030,.028),vec3(.12,.105,.085),fbm(vec2(uv.x*14.,uv.y*34.)))+vec3(.28,.21,.13)*smoothstep(-.010,0.,uv.y-rk);
 c=mix(c,rc,smoothstep(.0025,-.0025,uv.y-rk));
 float w=fbm(vec2(uv.x*3.+T*.42,uv.y*13.));c=mix(c,vec3(.66,.51,.34),smoothstep(.45,.85,w)*.38*exp(-pow((uv.y-rk)*15.,2.)));
 c*=1.18*(1.-.36*dot(uv,uv));O=vec4(c+grain(),1);}
#endif
