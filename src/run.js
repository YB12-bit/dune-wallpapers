const cv=document.querySelector('canvas'),gl=cv.getContext('webgl2',{antialias:false,alpha:false,powerPreference:'low-power'});
const say=m=>{document.body.textContent=m;document.body.style.cssText='color:#ccc;background:#111;font:16px sans-serif;padding:40px'};
if(!gl)say('This wallpaper needs WebGL 2. Turn on hardware acceleration.');else{
const p=gl.createProgram();
for(const [k,s] of [[gl.VERTEX_SHADER,'#version 300 es\nvoid main(){vec2 p=vec2((gl_VertexID<<1)&2,gl_VertexID&2);gl_Position=vec4(p*2.-1.,0,1);}'],[gl.FRAGMENT_SHADER,FRAG]]){
 const o=gl.createShader(k);gl.shaderSource(o,s);gl.compileShader(o);
 if(!gl.getShaderParameter(o,gl.COMPILE_STATUS))console.error(gl.getShaderInfoLog(o));gl.attachShader(p,o);}
gl.linkProgram(p);gl.useProgram(p);
const uR=gl.getUniformLocation(p,'R'),uT=gl.getUniformLocation(p,'T');
const D=typeof DRAW!=='undefined'&&DRAW[SCENE],fc=D&&document.createElement('canvas'),g=D&&fc.getContext('2d');
if(D){gl.bindTexture(gl.TEXTURE_2D,gl.createTexture());gl.pixelStorei(gl.UNPACK_FLIP_Y_WEBGL,true);gl.pixelStorei(gl.UNPACK_PREMULTIPLY_ALPHA_WEBGL,true);
 for(const k of[gl.TEXTURE_WRAP_S,gl.TEXTURE_WRAP_T])gl.texParameteri(gl.TEXTURE_2D,k,gl.CLAMP_TO_EDGE);gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.LINEAR);}
function figures(t){const h=fc.height;g.setTransform(1,0,0,1,0,0);g.clearRect(0,0,fc.width,h);g.setTransform(h,0,0,-h,fc.width/2,h/2);D(g,t);gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,gl.RGBA,gl.UNSIGNED_BYTE,fc);}
const FPS=30,LOOP=3600,start=+(new URLSearchParams(location.search).get('t')||0);
let q=QUALITY,last=0,avg=33,n=0;
function size(){const d=Math.min(devicePixelRatio||1,Math.sqrt(MAXPX/(innerWidth*innerHeight))/QUALITY);cv.width=Math.max(1,innerWidth*d*q|0);cv.height=Math.max(1,innerHeight*d*q|0);gl.viewport(0,0,cv.width,cv.height);if(D){fc.width=cv.width;fc.height=cv.height;}}
addEventListener('resize',size);size();
function frame(now){requestAnimationFrame(frame);
 const dt=now-last;if(dt<1000/FPS-4)return;last=now;
 if(dt<500){avg+=(dt-avg)*.05;if(++n>60&&avg>42&&q>.4){q*=.85;n=0;avg=33;size();}} // slower PC: lower the resolution
 const t=(now/1000+start)%LOOP;
 cv.style.opacity=Math.min(1,now/1500,(LOOP-t)/2,start?1:t/1.5);
 if(D)figures(t);
 gl.uniform2f(uR,cv.width,cv.height);gl.uniform1f(uT,t);gl.drawArrays(gl.TRIANGLES,0,3);}
window.stats=()=>({ms:avg,q,w:cv.width,gpu:gl.getParameter(gl.RENDERER)});
requestAnimationFrame(frame);}
