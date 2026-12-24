import * as T from 'three';
export const rnd=(s=1)=>()=>{s=(s*16807)%2147483647;return(s-1)/2147483646};
export const ss=(a,b,x)=>{x=Math.min(1,Math.max(0,(x-a)/(b-a)));return x*x*(3-2*x)};
export const mix=(a,b,k)=>a+(b-a)*k;
const yuk=new T.TextureLoader();
export const doku=u=>new Promise((ok,no)=>yuk.load(u,t=>{t.colorSpace=T.SRGBColorSpace;t.anisotropy=8;ok(t)},0,()=>no(u)));
export function tuval(w,h,ciz,renk=true){const c=document.createElement('canvas');c.width=w;c.height=h;ciz(c.getContext('2d'),w,h);const t=new T.CanvasTexture(c);t.wrapS=t.wrapT=T.RepeatWrapping;t.anisotropy=8;if(renk)t.colorSpace=T.SRGBColorSpace;return t}
/// Mermer: damar, leke, oyuk. İkinci çıktı kabartma.
export function mermer(tohum,temel=[168,140,112]){const r=rnd(tohum);const yol=[];for(let i=0;i<60;i++)yol.push([r(),r(),r(),r(),r()]);
 const ciz=(kab)=>(c,w,h)=>{const [a,b,d]=kab?[150,150,150]:temel;c.fillStyle=`rgb(${a},${b},${d})`;c.fillRect(0,0,w,h);const q=rnd(tohum+5);
  for(let i=0;i<900;i++){const x=q()*w,y=q()*h,s=8+q()*70,k=q()>.5;const g=c.createRadialGradient(x,y,0,x,y,s);const al=.05+.09*q();g.addColorStop(0,k?`rgba(30,18,10,${al})`:`rgba(255,235,205,${al})`);g.addColorStop(1,'rgba(0,0,0,0)');c.fillStyle=g;c.fillRect(x-s,y-s,2*s,2*s)}
  c.lineCap='round';if(!kab)for(const [x,y,k,e,z] of yol){c.strokeStyle=`rgba(60,40,26,${.05+.06*k})`;c.lineWidth=.8+3*z;c.beginPath();let X=x*w,Y=y*h;c.moveTo(X,Y);for(let i=0;i<9;i++){const a=X+(q()-.5)*60+(e-.5)*30,b=Y+30+q()*30;c.quadraticCurveTo(X+(q()-.5)*30,Y+16,a,b);X=a;Y=b}c.stroke()}
  for(let i=0;i<500;i++){c.fillStyle=`rgba(15,8,4,${.1+.4*q()})`;c.beginPath();c.arc(q()*w,q()*h,.6+q()*2.6,0,7);c.fill()}};
 return[tuval(1024,1024,ciz(false)),tuval(1024,1024,ciz(true),false)]}
export function tugla(tohum){const f=kab=>(c,w,h)=>{const q=rnd(tohum);c.fillStyle=kab?'#303030':'#5a4636';c.fillRect(0,0,w,h);const sy=h/24,bx=w/8;for(let s=0;s<24;s++)for(let i=-1;i<9;i++){const x=i*bx+(s%2)*bx/2,p=q();c.fillStyle=kab?`rgb(${150+80*p},${150+80*p},${150+80*p})`:`rgb(${118+56*p},${62+30*p},${40+18*p})`;c.fillRect(x+2+q()*2,s*sy+3+q()*2,bx-5-q()*3,sy-8-q()*2);}
  for(let i=0;i<700;i++){c.fillStyle=`rgba(10,5,2,${.25*q()})`;c.beginPath();c.arc(q()*w,q()*h,2+q()*16,0,7);c.fill()}};return[tuval(1024,1024,f(false)),tuval(1024,1024,f(true),false)]}
export const leke=tuval(128,128,(c,w)=>{const g=c.createRadialGradient(64,64,0,64,64,64);g.addColorStop(0,'rgba(255,255,255,1)');g.addColorStop(.25,'rgba(255,255,255,.45)');g.addColorStop(.6,'rgba(255,255,255,.09)');g.addColorStop(1,'rgba(255,255,255,0)');c.fillStyle=g;c.fillRect(0,0,w,w)});
export function hale(renk,boy,guc=1){const m=new T.Sprite(new T.SpriteMaterial({map:leke,color:new T.Color(renk).multiplyScalar(guc),blending:T.AdditiveBlending,depthWrite:false,transparent:true,fog:false}));m.scale.setScalar(boy);return m}
export function tozlar(n,kutu,boy,renk,tohum=3){const r=rnd(tohum),p=new Float32Array(n*3),f=new Float32Array(n);for(let i=0;i<n;i++){for(let k=0;k<3;k++)p[i*3+k]=kutu[k*2]+(kutu[k*2+1]-kutu[k*2])*r();f[i]=r()*100}
 const g=new T.BufferGeometry();g.setAttribute('position',new T.BufferAttribute(p,3));g.setAttribute('faz',new T.BufferAttribute(f,1));
 const m=new T.ShaderMaterial({uniforms:{t:{value:0},m:{value:leke},c:{value:new T.Color(renk)},b:{value:boy}},vertexShader:`attribute float faz;uniform float t,b;varying float a;void main(){vec3 p=position;p.x+=.35*sin(t*.23+faz);p.y+=.25*sin(t*.31+faz*1.7);p.z+=.3*cos(t*.19+faz*.7);vec4 q=modelViewMatrix*vec4(p,1.);a=(.35+.65*sin(t*1.1+faz*3.)*.5+.3)*smoothstep(.25,1.4,-q.z)*exp(-.06*-q.z);gl_PointSize=min(90.,b*(0.5+fract(faz))*900./-q.z);gl_Position=projectionMatrix*q;}`,
 fragmentShader:`uniform sampler2D m;uniform vec3 c;varying float a;void main(){float s=texture2D(m,gl_PointCoord).a;gl_FragColor=vec4(c*s*a,1.);}`,transparent:true,depthWrite:false,blending:T.AdditiveBlending});return new T.Points(g,m)}
/// Havada görünen ışık (koni): kenarı yumuşak, uzaklıkla söner, içinde duman.
export function huzme(renk,guc,uc,dip,boy){const g=new T.CylinderGeometry(uc,dip,boy,200,1,true);g.translate(0,-boy/2,0);
 return new T.Mesh(g,new T.ShaderMaterial({uniforms:{c:{value:new T.Color(renk)},g:{value:guc},h:{value:boy},t:{value:0}},vertexShader:`varying vec3 n,v,w;varying float y;uniform float h;void main(){y=-position.y/h;n=normalize(normalMatrix*normal);vec4 q=modelViewMatrix*vec4(position,1.);v=normalize(-q.xyz);w=(modelMatrix*vec4(position,1.)).xyz;gl_Position=projectionMatrix*q;}`,
 fragmentShader:`varying vec3 n,v,w;varying float y;uniform vec3 c;uniform float g,t,h;float h3(vec3 p){return fract(sin(dot(p,vec3(12.9,78.2,37.7)))*43758.5);}float no(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(mix(h3(i),h3(i+vec3(1,0,0)),f.x),mix(h3(i+vec3(0,1,0)),h3(i+vec3(1,1,0)),f.x),f.y),mix(mix(h3(i+vec3(0,0,1)),h3(i+vec3(1,0,1)),f.x),mix(h3(i+vec3(0,1,1)),h3(i+vec3(1,1,1)),f.x),f.y),f.z);}
 void main(){float k=pow(abs(dot(normalize(n),normalize(v))),2.6);float d=.55+.6*no(w*1.3+vec3(t*.12,-t*.05,0))+.25*no(w*3.7-vec3(0,t*.1,0));float a=k*pow(1.-y,1.35)*smoothstep(0.,mix(.03,.22,step(.3,h*.03)),y)*g*d;gl_FragColor=vec4(c*a,1.);}`,transparent:true,depthWrite:false,side:T.DoubleSide,blending:T.AdditiveBlending}))}
/// Oyunun kendi çizimi: kareler. 17 px = 1 kukla birimi, ayak (400,760).
export class Kukla{constructor(kareler,boy=1.25,olcek=17){this.k=kareler;this.b=boy/32*(17/olcek);const e=800/17*boy/32*1;this.e=800/olcek*(boy/32)*(olcek/17);const en=800/17*boy/32;this.en=en;
  const g=new T.PlaneGeometry(en,en);g.translate(0,en*(760/800-.5),0);this.mat=new T.MeshBasicMaterial({map:kareler[0],transparent:true,alphaTest:.02,side:T.DoubleSide,depthWrite:false,fog:true,color:new T.Color(.62,.6,.6)});this.m=new T.Mesh(g,this.mat);this.m.renderOrder=5}
 kare(i){const n=this.k.length;this.mat.map=this.k[((Math.floor(i)%n)+n)%n]}}

/// Oyunun motifleri (perde_motif.dart): koçboynuzu, göz, Selçuklu yıldızı.
export function motif(c,ad,x,y,b,renk){c.save();c.translate(x,y);c.scale(b/20,b/20);c.strokeStyle=c.fillStyle=renk;c.lineWidth=2.1;c.lineJoin='miter';
 const yol=(p,k)=>{c.beginPath();p.forEach((a,i)=>i?c.lineTo(...a):c.moveTo(...a));if(k)c.closePath();c.stroke()};const bak=(w)=>{c.beginPath();c.moveTo(0,-w);c.lineTo(w,0);c.lineTo(0,w);c.lineTo(-w,0);c.fill()};
 if(ad=='koc'){bak(2.6);for(const Y of[-1,1])for(const X of[-1,1])yol([[X*1.4,Y*3.2],[X*1.4,Y*8.6],[X*8.4,Y*8.6],[X*8.4,Y*3.2],[X*4.9,Y*3.2],[X*4.9,Y*5.6]])}
 if(ad=='goz'){yol([[0,-9],[9,0],[0,9],[-9,0]],1);yol([[0,-5],[5,0],[0,5],[-5,0]],1);bak(2)}
 if(ad=='yildiz'){yol([[-6.4,-6.4],[6.4,-6.4],[6.4,6.4],[-6.4,6.4]],1);yol([[0,-9],[9,0],[0,9],[-9,0]],1);bak(2.4)}c.restore()}
/// Ateşböcekleri: her biri yeri(i,t) ile gezer.
export class Bocekler{constructor(n,renk=0xffc46a,boy=.16){this.g=new T.Group();this.l=[];const r=rnd(77);for(let i=0;i<n;i++){const h=hale(renk,boy*(.7+.6*r()),1.5),o=hale(0xfff2c8,boy*.22,2);o.position.z=.001;h.add(o);o.scale.setScalar(.2);this.g.add(h);this.l.push({m:h,b:boy*(.7+.6*r()),f:r()*50,r:[r(),r(),r(),r()]})}}
 kos(t,yer,guc=1){this.l.forEach((b,i)=>{const p=yer(i,t,b);b.m.position.set(p[0],p[1],p[2]);const a=(p[3]??1)*guc*(.65+.35*Math.sin(t*5+b.f));b.m.visible=a>.01;b.m.material.opacity=a;b.m.children[0].material.opacity=a})}}
