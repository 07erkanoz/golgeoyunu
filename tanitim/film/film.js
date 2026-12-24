import * as T from 'three';
import {EffectComposer} from 'three/addons/postprocessing/EffectComposer.js';
import {RenderPass} from 'three/addons/postprocessing/RenderPass.js';
import {UnrealBloomPass} from 'three/addons/postprocessing/UnrealBloomPass.js';
import {ShaderPass} from 'three/addons/postprocessing/ShaderPass.js';
import {OutputPass} from 'three/addons/postprocessing/OutputPass.js';
import {doku,ss,mix} from './ortak.js';
import {perde} from './perde.js';
import {dusus} from './dusus.js';
import {yol} from './yol.js';
import {yerebatan} from './yerebatan.js';
const Q=new URLSearchParams(location.search),W=+(Q.get('w')||(Q.has('film')||Q.has('an')?1920:832)),H=Math.round(W*9/16);
const R=new T.WebGLRenderer({antialias:true,preserveDrawingBuffer:true});R.setSize(W,H,false);R.shadowMap.enabled=true;R.shadowMap.type=T.PCFShadowMap;R.toneMapping=T.ACESFilmicToneMapping;R.toneMappingExposure=1.25;document.body.append(R.domElement);
const du=document.getElementById('durum');let yu=0;const seri=async(a,n)=>Promise.all([...Array(n)].map((_,i)=>doku(`doku/${a}_${String(i).padStart(3,'0')}.png`).then(t=>(yu++,du.textContent='Yükleniyor %'+Math.round(yu/6),t))));
await new FontFace('Rakkas','url(doku/Rakkas-Regular.ttf)').load().then(f=>document.fonts.add(f));
const N={yuru:196,kandilci:24,dur:96,comel:2,uzan:60,dusus:96,diz:96,kalk:30},v={};for(const k in N)v[k]=await seri(k,N[k]);
const IZLE=!Q.has('film')&&!Q.has('an');if(IZLE)v.gen=640;
const PB=await perde(v),YB=await yerebatan(v),DB=await dusus(v),OB=yol();
const FPS=24,kf=t=>Math.floor(t*FPS+1e-6);
const jar=(p,i)=>i;
const YH=62*.0;const AD=22*1.25/32;
// ---------------------------------------------------------------- çekimler
const CEK=[];let bas=0;const cek=(ad,sn,S,f)=>{CEK.push({ad,b:bas,s:bas+sn,S,f});bas+=sn};
cek('perde',13.4,PB,(t,u)=>{const kg=[];const gir=(g,x0,x1,b,yon)=>{const k=ss(g,g+2.6,t);if(t>g)kg.push({x:mix(x0,x1,k),b,yon,a:ss(g,g+.8,t),kare:kf(t)*(k<1?1:.0)+((k>=1)?6:0)})};gir(5.7,4.6,1.95,1.75,-1);gir(6.3,-4.6,-1.95,1.75,1);gir(7.6,4.9,2.65,2.15,-1);
 const top=ss(8.4,12.2,t);return{t,guc:ss(.4,1.9,t)*mix(1,.52,top)*(t<.9?.6+.4*Math.sin(t*60):1),soguk:.5*top,karagoz:1-ss(3.1,4.1,t),kx:.25*Math.sin(t*1.7),hx:.2*Math.sin(t*1.3+2),sehir:ss(3.3,4.9,t),alev:ss(4.2,5.6,t)*(1-top),kg,poz:v.dur,kare:kf(t),sx:.02,kam:[0,mix(1.75,1.85,u),mix(9.4,6.9,ss(0,1,u))],bak:[0,mix(2.2,2.0,u),0],fov:36,kar:ss(0,.5,t)}});
cek('kizim',4.6,PB,(t,u)=>{const d=ss(3.15,4.5,t),kg=[{x:1.75-.25*ss(0,2,t),b:1.9,yon:-1,kare:6},{x:-1.75+.25*ss(0,2,t),b:1.9,yon:1,kare:6}];const T0=13.4+t;return{t:T0,guc:mix(.52,.10,ss(.2,3.2,t))*(1+.12*Math.sin(t*23)*ss(1,3,t)),soguk:.5*(1-ss(1.5,3.2,t)),karagoz:0,sehir:1-.75*ss(0,2.5,t),alev:0,kg:kg.map(g=>({...g,a:1-ss(1.8,3.1,t)})),poz:t>3.15?v.dusus:v.dur,kare:kf(T0),sx:.02+.25*d,sy:.66-3.1*d*d,sr:-.7*d,kopuk:t>3.15,kam:[.1,1.55,mix(4.6,3.5,ss(0,.9,u))],bak:[.05,1.45,0],fov:34,kar:1-.6*ss(4.2,4.6,t)}});
cek('dusus',5.4,DB,(t,u)=>({t,u,kar:ss(0,.5,t)*(1-ss(5.1,5.4,t))}));
cek('su',3.8,YB,(t,u)=>{const vur=.75,x=2.3,z=-7.6;const h=t<vur?mix(5.4,-.3,(t/vur)**1.6):-9;return{t:20+t,poz:v.dusus,kare:kf(t),saye:t<vur,x,yy:h,isik:.25,yat:-.5,halka:[x,-1.4,Math.max(0,t-vur)+.001,t>vur?1.2*Math.exp(-(t-vur)*.55):0],suz:1,bocek:(i,T,q)=>{const k=ss(vur-.3,vur+1.4,t-.35*q.r[3]);const a=q.f+T*.7*(q.r[0]-.3);const r=.25+1.5*q.r[1]*ss(vur,3,t);return[x+Math.cos(a)*r,mix(5.5+q.r[2]*2,.42+.75*q.r[2]+.08*Math.sin(T*2+q.f),k),-1.4+Math.sin(a)*r*.8,1]},bisik:[x,.9,-1.2],bl:7*ss(vur-.4,vur+.6,t),kam:[2.3,mix(1.7,1.5,u),mix(6.6,6.0,u)],bak:[2.3,mix(2.3,1.7,ss(0,.5,u)),-5],fov:42,kar:ss(0,.25,t)}});
cek('fidan',6.2,YB,(t,u)=>{const top=ss(1.6,4.6,t);const jx=1.95+11.5*1.25/32,jy=.34+5.4*1.25/32;return{t:30+t,poz:v.diz,kare:Math.min(95,kf(t*.62)),x:1.95,jar:[11.5,5.4],isik:.05+.7*top,fidan:ss(-.2,1.7,t),bocek:(i,T,q)=>{const k=ss(1.4+2.4*q.r[3],2.5+2.4*q.r[3],t);const a=q.f+T*(.5+q.r[0]);const hx=3.05+Math.cos(a)*(.2+.45*q.r[1]),hy=.45+.5*q.r[2]*(1+.2*Math.sin(T+q.f)),hz=-2.35+Math.sin(a)*.4;return[mix(hx,jx,k),mix(hy,jy-.08,k)+.35*Math.sin(k*Math.PI),mix(hz,-2.15,k),1-ss(.93,1,k)]},bisik:[mix(3.0,jx,top),.7,-1.9],bl:2.6*(1-top),kam:[mix(2.95,2.7,ss(0,1,u)),mix(1.15,1.0,u),mix(1.35,.55,ss(0,1,u))],bak:[mix(2.65,2.5,u),mix(1.15,.98,u),-3],fov:36,kar:ss(0,.35,t)*(1-ss(5.95,6.2,t))}});
cek('yuruyus',8,YB,(t,u)=>{const x=-4.4+AD*t;return{t:40+t,poz:v.yuru,kare:Math.min(195,kf(t)),x,jar:[10.7,14.4],onsuz:1,uzak:t>2.6?{x:4.3-.95*(t-2.6),z:-20.7,yon:-1,kare:kf(t*.8)}:null,kam:[x+mix(.7,1.5,u),mix(1.0,1.35,u),mix(2.6,4.4,ss(0,1,u))],bak:[x+mix(.7,1.7,u),mix(1.15,2.15,ss(0,1,u)),-5],fov:mix(38,46,u),kar:ss(0,.4,t)*(1-ss(7.75,8,t))}});
const YOL=[['gokyolu',0,.6],['kaf',0,-.45],['nemrut',0,.1],['kayak',0,.5],['deniz',0,.4],['konya',0,-.2],['kubbe',0,-.2]];
for(const [ad,x,yy] of YOL)cek(ad,2.2,OB,(t,u)=>({ad,kare:Math.min(59,kf(t)+2),t,u,x,yy,kar:ss(0,.10,t)}));
cek('karsi',7.2,YB,(t,u)=>{const bul=ss(.9,1.9,t),ac=ss(3.6,5.0,t);const eg=mix(.6,3.3,bul);return{t:60+t,poz:t<2.6?v.dur:v.uzan,kare:t<2.6?kf(t):Math.min(59,kf(t-2.6)),jar:t<2.6?[10.1,15.1]:[11.0,mix(15.1,11.9,ss(2.6,3.6,t))],x:.45,isik:1+.5*ac,kandilci:{x:mix(4.5,4.0,ss(0,1.2,t)),kare:t<1.2?kf(t*.8):6,yon:-1,egim:eg,guc:mix(1,.18,ss(4.4,6.4,t))},bocek:(i,T,q)=>{const k=Math.max(0,t-3.7-1.6*q.r[3]);const a=q.f+T*.9*(q.r[0]-.4);const r=Math.min(2.6,k*.95)*(.4+q.r[1]);return[.88+Math.cos(a)*r+.35*Math.min(k,2.4),.86+Math.min(2.4,k*.8)*q.r[2]*1.2+.1*Math.sin(T*2+q.f),-2.1+Math.sin(a)*r*.6,ss(0,.3,k)]},bisik:[1.0,1.3,-1.8],bl:8*ac,sel:.35*ss(5.4,7.2,t),kam:[mix(2.3,1.9,ss(.3,1,u)),mix(.8,.95,u),mix(3.1,2.35,ss(.2,1,u))],bak:[mix(2.3,1.75,ss(.3,1,u)),mix(1.5,1.4,u),-3],fov:37,kar:ss(0,.3,t)}});
cek('sel',5.4,YB,(t,u)=>({t:70+t,poz:v.uzan,kare:59,jar:[11,11.9],x:-2.7,isik:1.5,sel:.35+.65*ss(0,3.6,t),bocek:(i,T,q)=>{const a=q.f+T*.35*(q.r[0]-.4),r=1.2+7*q.r[1]*ss(-1,4,t);return[-2.3+Math.cos(a)*r,.8+4.6*q.r[2]*ss(-1.5,4,t)+.2*Math.sin(T*1.3+q.f),-4.5+Math.sin(a)*r*.9,1]},bisik:[-2.3,2.2,-3.2],bl:9,kam:[-2.3,mix(1.2,1.7,u),mix(3.4,7.2,ss(0,1,u))],bak:[-2.3,mix(1.9,2.9,ss(0,1,u)),-6],fov:mix(44,52,u),kar:ss(0,.2,t)*(1-ss(4.7,5.4,t))}));
cek('ad',6.6,PB,(t,u)=>({t:90+t,guc:.95*ss(0,1.2,t),karagoz:0,sehir:0,saye:true,poz:v.dur,kare:kf(t),sx:0,sy:.52,kopuk:true,dag:ss(3.2,5.2,t),yazi:ss(.9,3.4,t),kam:[0,2.15,mix(7.6,7.0,u)],bak:[0,2.2,0],fov:36,kar:ss(0,.5,t)*(1-ss(5.7,6.6,t))}));
export const SURE=bas;
const comp=new EffectComposer(R,new T.WebGLRenderTarget(W,H,{type:T.HalfFloatType,samples:Q.has('film')||Q.has('an')?4:0}));const rp=new RenderPass(YB.s,YB.kam);comp.addPass(rp);comp.addPass(new UnrealBloomPass(new T.Vector2(W,H),.42,.75,.62));comp.addPass(new OutputPass());
const son=new ShaderPass({uniforms:{tDiffuse:{value:null},t:{value:0},kar:{value:1}},vertexShader:`varying vec2 u;void main(){u=uv;gl_Position=vec4(position.xy,0.,1.);}`,fragmentShader:`uniform sampler2D tDiffuse;uniform float t,kar;varying vec2 u;float h(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233))+t*3.1)*43758.5453);}void main(){vec2 d=u-.5;vec3 c=vec3(texture2D(tDiffuse,u+d*.0014).r,texture2D(tDiffuse,u).g,texture2D(tDiffuse,u-d*.0014).b);float l=dot(c,vec3(.3,.6,.1));c=mix(c,c*vec3(1.06,.99,.88),1.-smoothstep(0.,.5,l));c*=1.-.62*smoothstep(.32,.92,length(d*vec2(1.05,1.2)));c+=(h(u*vec2(1920.,1080.))-.5)*.022;gl_FragColor=vec4(c*kar,1.);}`});comp.addPass(son);
export function ciz(S,o){S.kare(o);rp.scene=S.s;rp.camera=S.kam;son.uniforms.t.value=o.t%10;son.uniforms.kar.value=o.kar??1;comp.render()}
const bloom=comp.passes[1];
async function an(k){const T0=k/FPS;const c=CEK.find(c=>T0<c.s-1e-6)||CEK.at(-1);const t=T0-c.b,o=c.f(t,t/(c.s-c.b));if(c.S.hazirla)await c.S.hazirla(o);const d=!!c.S.duz;R.toneMapping=d?T.NoToneMapping:T.ACESFilmicToneMapping;bloom.strength=d?.16:.42;bloom.threshold=d?.8:.62;ciz(c.S,o);return c.ad}
const gonder=async(ad,j)=>{const b=await new Promise(r=>R.domElement.toBlob(r,j?'image/jpeg':'image/png',.96));await fetch('/yaz/'+ad,{method:'POST',body:b})};
const say=m=>fetch('/log',{method:'POST',body:m});
if(IZLE){const ses=new Audio(URL.createObjectURL(await(await fetch('ses.wav')).blob()));window.SES=ses;window.SAY=0;for(const [a] of YOL){du.textContent='Yolculuk: '+a;await OB.once(a)}
 du.textContent='';const dg=document.getElementById('oynat'),cu=document.getElementById('cubuk');cu.max=SURE;dg.hidden=false;let el=0;
 const kare=T0=>{T0=Math.min(T0,SURE-.05);const c=CEK.find(c=>T0<c.s)||CEK.at(-1),t=T0-c.b,o=c.f(t,t/(c.s-c.b));if(c.S.canli)c.S.canli(o);const d=!!c.S.duz;R.toneMapping=d?T.NoToneMapping:T.ACESFilmicToneMapping;bloom.strength=d?.16:.42;bloom.threshold=d?.8:.62;ciz(c.S,o)};
 kare(2.5);const don=()=>{if(!ses.paused&&!el){SAY++;kare(ses.currentTime);cu.value=ses.currentTime}requestAnimationFrame(don)};requestAnimationFrame(don);
 dg.onclick=()=>{dg.hidden=true;if(ses.ended)ses.currentTime=0;ses.play()};R.domElement.onclick=()=>{if(!ses.paused){ses.pause();dg.hidden=false}};ses.onended=()=>dg.hidden=false;cu.oninput=()=>{ses.currentTime=+cu.value;kare(+cu.value)};window.git=t=>{ses.currentTime=t;kare(t)};window.HAZIR=true}
else try{if(Q.get('liste'))await say(JSON.stringify(CEK.map(c=>[c.ad,+c.b.toFixed(2),+c.s.toFixed(2)])));
 for(const a of (Q.get('an')||'').split(',').filter(Boolean)){const k=Math.round(+a*FPS);await an(k);await an(k);await gonder('an_'+String(k).padStart(4,'0')+'.jpg',1)}
 if(Q.get('film')){const [x,y]=Q.get('film').split('-').map(Number);const son=Math.min(y,Math.round(SURE*FPS)-1);await an(x);for(let k=x;k<=son;k++){const ad=await an(k);await gonder('f'+String(k).padStart(5,'0')+'.jpg',1);if(k%120==0)await say(k+' '+ad)}}
 await fetch('/bitti',{method:'POST',body:'tamam sure '+SURE})}catch(e){await fetch('/bitti',{method:'POST',body:'HATA '+e.stack})}
