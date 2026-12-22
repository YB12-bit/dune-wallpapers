// Silhouettes, drawn each frame and handed to the shader as a texture.
// Units: screen height = 1, origin at centre, y up. Red = fold light, blue = distance haze.
const TAU=Math.PI*2;
function cloak(g,t,o){ // strands hang from the shoulders and stream downwind (to the left)
 const N=o.n||11,M=22,S=[];
 for(let i=0;i<N;i++){const u=i/(N-1),st=[],x0=o.x0+(o.x1-o.x0)*u,y0=o.y+.028*Math.sin(u*Math.PI),L=o.len*(1-.13*u+.05*Math.sin(u*9+1));
  for(let j=0;j<=M;j++){const s=j/M*(.74+.26*Math.min(1,u/.38)),gust=1+.16*Math.sin(t*.9+u)+.09*Math.sin(t*2.3+u*2);
   const w=o.wind*gust*(1-.52*u);
   const wave=Math.sin(s*7.5-t*4.2+u*4)*.042*s*s+Math.sin(s*13-t*6.1+u*7)*.014*s*s;
   st.push([x0-w*Math.pow(s,1.7)*o.len+wave*.55+(o.flare||0)*(u-.5)*s, y0-L*(s-.34*w*s*s)+wave]);}
  S.push(st);}
 g.beginPath();S[0].forEach((p,j)=>j?g.lineTo(...p):g.moveTo(...p));
 for(let i=1;i<N;i++){const a=S[i-1][M],b=S[i][M];g.quadraticCurveTo((a[0]+b[0])/2+.006,(a[1]+b[1])/2+.014,...b);}
 for(let j=M;j>=0;j--)g.lineTo(...S[N-1][j]);g.closePath();g.fillStyle=o.col;g.fill();
 g.save();g.clip();g.lineCap='round';
 for(let i=1;i<N-1;i++){g.beginPath();S[i].forEach((p,j)=>j?g.lineTo(...p):g.moveTo(...p));
  g.lineWidth=.016+.008*(i%3);g.strokeStyle=i%2?`rgba(120,0,${o.b||0},.30)`:`rgba(0,0,${o.b||0},.55)`;g.stroke();}
 g.restore();}
function shape(g,c,pts){g.fillStyle=c;g.beginPath();g.moveTo(...pts[0]);
 for(let i=1;i<pts.length;i++){const a=pts[i],b=pts[(i+1)%pts.length];g.quadraticCurveTo(a[0],a[1],(a[0]+b[0])/2,(a[1]+b[1])/2);}g.closePath();g.fill();}
function limb(g,c,p,w){g.strokeStyle=c;g.lineCap=g.lineJoin='round';for(let i=1;i<p.length;i++){const n=8;for(let k=0;k<n;k++){const f=k/n,h=(k+1)/n,m=(i-1+f)/(p.length-1);
 g.lineWidth=w[0]+(w[1]-w[0])*m;g.beginPath();g.moveTo(p[i-1][0]+(p[i][0]-p[i-1][0])*f,p[i-1][1]+(p[i][1]-p[i-1][1])*f);g.lineTo(p[i-1][0]+(p[i][0]-p[i-1][0])*h,p[i-1][1]+(p[i][1]-p[i-1][1])*h);g.stroke();}}}
function hair(g,c,x,y,r,t,k){g.fillStyle=c;for(let i=0;i<k;i++){const a=i/k*Math.PI*1.35-.45,q=r*(.98+.1*Math.sin(i*5.3));g.beginPath();g.arc(x+Math.cos(a)*q*.8-.003*Math.sin(t*3+i),y+Math.sin(a)*q*.85,r*.36,0,TAU);g.fill();}}
function standing(g,t,o){const c=`rgb(${o.r||14},0,${o.b||0})`,br=.004*Math.sin(t*1.1);
 limb(g,c,[[-.055,.5],[-.085,.27],[-.105,.03]],[.105,.056]);limb(g,c,[[.055,.5],[.088,.27],[.115,.03]],[.105,.056]);
 shape(g,c,[[-.14,0],[-.15,.045],[-.08,.05],[-.072,0]]);shape(g,c,[[.082,0],[.09,.05],[.15,.045],[.165,0]]);
 shape(g,c,[[-.10,.46],[-.095,.62],[-.135,.80+br],[-.05,.86+br],[.05,.86+br],[.135,.80+br],[.095,.62],[.10,.46]]);
 if(o.fist){const p=.012*Math.sin(t*1.7);limb(g,c,[[.115,.795+br],[.185,.925+p*.5],[.172,1.085+p]],[.058,.036]);shape(g,c,[[.148,1.075+p],[.146,1.13+p],[.172,1.14+p],[.2,1.13+p],[.198,1.075+p]]);}
 else limb(g,c,[[.118,.775+br],[.158,.62],[.152,.46+br]],[.070,.040]);
 if(o.staff)limb(g,c,[[.142,.52],[.178,.13]],[.013,.007]);
 limb(g,c,[[-.115,.77+br],[-.145,.62],[-.13,.47]],[.06,.036]);
 cloak(g,t,{x0:-.150,x1:.142,y:.785+br,len:o.len||.72,wind:o.wind,flare:o.flare||.1,col:c,b:o.b});
 shape(g,c,[[-.165,.76],[-.150,.832],[-.075,.868+br],[-.035,.90+br],[.035,.90+br],[.075,.868+br],[.150,.832],[.160,.75],[.07,.735],[-.04,.72]]);
 g.fillStyle=c;g.beginPath();g.ellipse(0,.950+br,.045,.055,0,0,TAU);g.fill();g.beginPath();g.ellipse(0,.918+br,.036,.045,0,0,TAU);g.fill();g.fillRect(-.032,.85,.064,.06);for(const d of[-1,1]){g.beginPath();g.ellipse(d*.043,.938+br,.006,.012,0,0,TAU);g.fill();}
 if(o.hair)hair(g,c,0,.955+br,.052,t,15);}
function walking(g,t,P,S){const c='rgb(16,0,0)',c2='rgb(6,0,0)',bob=.008*Math.cos(t/P*TAU*2),hip=[0,.5+bob];
 const leg=(ph,col)=>{ph=((ph%1)+1)%1;let x,y,a=0;if(ph<.6){x=S*(.5-ph/.6);y=0;}else{const f=(ph-.6)/.4;x=S*(-.5+f*f*(3-2*f));y=.055*Math.sin(f*Math.PI);a=-.5*Math.sin(f*Math.PI)*(1-f);}
  const ank=[x-.012,y+.045],dx=ank[0]-hip[0],dy=ank[1]-hip[1],d=Math.min(Math.hypot(dx,dy),.476),l=.24,h=Math.sqrt(Math.max(0,l*l-d*d/4));
  const k=[hip[0]+dx/2-dy/d*h,hip[1]+dy/2+dx/d*h];limb(g,col,[hip,k,ank],[.1,.05]);
  g.save();g.translate(...ank);g.rotate(a);shape(g,col,[[-.035,-.045],[-.035,.03],[.025,.03],[.085,-.02],[.085,-.045]]);g.restore();};
 leg(t/P+.5,c2);leg(t/P,c);
 shape(g,c,[[-.075,.46+bob],[-.08,.62+bob],[-.075,.79+bob],[-.01,.86+bob],[.06,.82+bob],[.075,.68+bob],[.06,.46+bob]]);
 limb(g,c,[[.02,.79+bob],[.035,.64+bob],[.075+.03*Math.sin(t/P*TAU),.52+bob]],[.06,.03]);
 cloak(g,t+2,{x0:-.03,x1:.075,y:.80+bob,len:.62,wind:.34,flare:.16,col:c2,n:9});
 cloak(g,t,{x0:-.085,x1:.055,y:.82+bob,len:.80,wind:.74,flare:.12,col:c,n:12});
 shape(g,c,[[-.085,.78+bob],[-.06,.87+bob],[.02,.895+bob],[.075,.85+bob],[.07,.77+bob]]);
 g.save();g.translate(.035,.925+bob);g.rotate(-.38);g.fillStyle=c;g.beginPath();g.ellipse(0,0,.043,.056,0,0,TAU);g.fill();
 shape(g,c,[[.03,.02],[.052,-.004],[.045,-.012],[.042,-.045],[.0,-.055],[0,.02]]);hair(g,c,-.005,.012,.046,t,12);g.restore();}
function thopter(g,x,y,s,t){g.save();g.translate(x,y);g.scale(s,s);g.fillStyle='rgba(40,0,255,.6)';g.beginPath();g.ellipse(0,0,.5,.13,0,0,TAU);g.fill();
 g.beginPath();g.moveTo(-.4,.03);g.lineTo(-1.25,.1);g.lineTo(-.4,-.05);g.fill();g.strokeStyle='rgba(40,0,255,.42)';g.lineWidth=.06;
 for(const d of[-1,1])for(let k=0;k<3;k++){const a=.16*Math.sin(t*27+k*2.1);g.beginPath();g.moveTo(d*.15,.08);g.lineTo(d*(1.5-.12*k),.14+a+.09*k);g.stroke();}g.restore();}
function at(g,x,y,h,f){g.save();g.translate(x,y);g.scale(h,h);f();g.restore();}
const DRAW={
5:(g,t)=>at(g,.10,-.40,.26,()=>walking(g,t,1.9,.40)),
6:(g,t)=>{for(let i=0;i<4;i++){const s=.030-.005*i;thopter(g,((t*(.012-.0015*i)+i*.13+.62)%2.4)-1.2,.33-.045*i+.008*Math.sin(t*.7+i*2),s,t+i);}
 at(g,-.09,-.425,.29,()=>standing(g,t+3,{b:150,r:10,wind:.75,len:.6,flare:.05}));
 at(g,.36,-.455,.80,()=>standing(g,t,{wind:.62,staff:1,hair:0}));},
7:(g,t)=>at(g,.0,-.40,.52,()=>standing(g,t,{wind:.60,fist:1,hair:1,len:.70,r:8}))};
