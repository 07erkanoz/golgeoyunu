import * as T from 'three';
import {Reflector} from 'three/addons/objects/Reflector.js';
import {rnd,mix,ss,mermer,tugla,hale,tozlar,huzme,Kukla,Bocekler,tuval} from './ortak.js';
const AR=4.6,SUT=6.4,R=.42;
function sutunlar(sahne){
 const [m1,b1]=mermer(11),[m2,b2]=mermer(29,[150,128,108]);
 const mat=[new T.MeshStandardMaterial({map:m1,bumpMap:b1,bumpScale:2.2,roughness:.72}),new T.MeshStandardMaterial({map:m2,bumpMap:b2,bumpScale:2.2,roughness:.66})];
 for(const m of mat){m.map.repeat.set(1,2);m.bumpMap.repeat.set(1,2)}
 const oy=mat[0].clone();oy.map=mat[0].map.clone();oy.map.repeat.set(1,.4);oy.bumpMap=null;
 const govde=new T.CylinderGeometry(R*.88,R,SUT,40,12,true);
 const kaide=new T.LatheGeometry([[.0,0],[.78,0],[.78,.22],[.70,.25],[.68,.36],[.60,.42],[.56,.46],[.60,.52],[.52,.6],[R,.64]].map(p=>new T.Vector2(...p)),40);
 // başlık: iki sıra yaprak, üstünde kare tabla
 const baslik=new T.LatheGeometry([[R*.88,0],[R,.04],[R*.92,.1],[.46,.4],[.62,.82],[.6,.86]].map(p=>new T.Vector2(...p)),40);
 const yap=new T.Shape();yap.moveTo(-.1,0);yap.bezierCurveTo(-.17,.2,-.14,.36,0,.46);yap.bezierCurveTo(.14,.36,.17,.2,.1,0);
 const yg=new T.ExtrudeGeometry(yap,{depth:.05,bevelEnabled:true,bevelSize:.02,bevelThickness:.02,bevelSegments:2,curveSegments:10});
 {const p=yg.attributes.position;for(let i=0;i<p.count;i++){const y=p.getY(i);p.setZ(i,p.getZ(i)+.55*y*y+Math.max(0,y-.34)*.7-.35*Math.abs(p.getX(i)))}yg.computeVertexNormals()}
 const tabla=new T.BoxGeometry(1.42,.2,1.42);
 const N=[];for(let x=-6;x<=6;x++)for(let z=-9;z<=3;z++)N.push([x*AR,z*AR]);
 const D=new T.Object3D();
 const ek=(g,m,l)=>{const i=new T.InstancedMesh(g,m,l.length);l.forEach((a,k)=>{D.position.set(a[0],a[1],a[2]);D.rotation.set(0,a[3]||0,0);D.scale.setScalar(a[4]||1);D.updateMatrix();i.setMatrixAt(k,D.matrix)});i.castShadow=i.receiveShadow=true;hedef.add(i);return i};
 const q=rnd(7);let hedef=sahne;const on=new T.Group();sahne.add(on);
 for(const L of [N.filter(a=>a[1]!==0),N.filter(a=>a[1]===0)]){hedef=L[0][1]===0?on:sahne;
 const t=L.map(([x,z])=>[x,z,q()*6.28]);
 ek(govde,mat[0],t.filter((_,i)=>i%2).map(a=>[a[0],.6+SUT/2,a[1],a[2]]));ek(govde,mat[1],t.filter((_,i)=>!(i%2)).map(a=>[a[0],.6+SUT/2,a[1],a[2]]));
 ek(kaide,oy,t.map(a=>[a[0],0,a[1],a[2]]));ek(baslik,oy,t.map(a=>[a[0],.6+SUT,a[1],a[2]]));ek(tabla,oy,t.map(a=>[a[0],.6+SUT+.95,a[1]]));
 const Y=[];for(const [x,z] of L)for(let s=0;s<2;s++)for(let i=0;i<8;i++){const a=(i+s*.5)*Math.PI/4,r=.40+s*.05;Y.push([x+Math.sin(a)*r,.6+SUT+.05+s*.3,z+Math.cos(a)*r,a,s?1:.92])}ek(yg,oy,Y);}hedef=sahne;

 // tuğla kemerler ve tonoz
 const [t1,tb]=tugla(5);t1.repeat.set(3,.7);tb.repeat.set(3,.7);const tm=new T.MeshStandardMaterial({map:t1,bumpMap:tb,bumpScale:3,roughness:.9,side:T.DoubleSide});
 const ac=AR/2-.5,ks=new T.Shape();ks.absarc(0,0,ac+.42,0,Math.PI,false);ks.absarc(0,0,ac,Math.PI,0,true);
 const kg=new T.ExtrudeGeometry(ks,{depth:.8,bevelEnabled:false,curveSegments:28});kg.translate(0,0,-.4);{const u=kg.attributes.uv;for(let i=0;i<u.count;i++)u.setXY(i,u.getX(i)*.28,u.getY(i)*.28)}
 const km=tm.clone();km.map=t1.clone();km.map.repeat.set(1,1);km.bumpMap=tb.clone();km.bumpMap.repeat.set(1,1);
 const ky=.6+SUT+1.05;const K=[];for(const [x,z] of N){K.push([x+AR/2,ky,z,0]);K.push([x,ky,z+AR/2,Math.PI/2])}ek(kg,km,K);
 const ton=new T.SphereGeometry(AR*.72,28,14,0,Math.PI*2,0,Math.PI*.36);{const u=ton.attributes.uv;for(let i=0;i<u.count;i++)u.setXY(i,u.getX(i)*3,u.getY(i)*2)}
 ek(ton,km,N.map(([x,z])=>[x+AR/2,ky+.1,z+AR/2]));return on;
}
function su(sahne,gen){
 const g=new T.BufferGeometry();g.setAttribute('position',new T.BufferAttribute(new Float32Array([-160,-70,0,160,-70,0,0,170,0]),3));g.setAttribute('normal',new T.BufferAttribute(new Float32Array([0,0,1,0,0,1,0,0,1]),3));const sh={name:'Su',uniforms:{color:{value:null},tDiffuse:{value:null},textureMatrix:{value:null},t:{value:0},hx:{value:new T.Vector4(0,0,0,0)}},
 vertexShader:`uniform mat4 textureMatrix;varying vec4 u;varying vec3 w;void main(){u=textureMatrix*vec4(position,1.);w=(modelMatrix*vec4(position,1.)).xyz;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}`,
 fragmentShader:`uniform sampler2D tDiffuse;uniform float t;uniform vec4 hx;varying vec4 u;varying vec3 w;
 float h(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+1.),f.x),f.y);}
 float d(vec2 p){return n(p*1.1+vec2(t*.13,t*.05))*.6+n(p*2.7-vec2(t*.17,-t*.11))*.3+n(p*6.3+t*.21)*.1;}
 void main(){vec2 p=w.xz;float e=.08;float a=d(p);vec2 g=vec2(d(p+vec2(e,0))-a,d(p+vec2(0,e))-a)/e;
 float r=distance(p,hx.xy);float hl=hx.z>0.?sin(r*9.-hx.z*7.)*exp(-abs(r-hx.z*.75)*1.7)*hx.w:0.;g+=normalize(p-hx.xy+1e-4)*hl;
 vec3 V=normalize(cameraPosition-w);float dist=length(cameraPosition-w);vec2 uv=u.xy/u.w+g*vec2(.020,.05)*min(1.,6./dist+.25);
 vec3 c=vec3(0);float s=0.;for(int i=-4;i<=4;i++){float k=1.-abs(float(i))/5.;c+=k*texture2D(tDiffuse,uv+vec2(g.x*.004,float(i)*.0022)).rgb;s+=k;}c/=s;
 if(!(c.r>=0.&&c.r<9.))c=vec3(.02,.01,.005);c=clamp(c,0.,6.);float F=.16+.84*pow(1.-max(V.y,0.),3.);F=clamp(F,0.,1.);vec3 dip=vec3(.006,.013,.011);gl_FragColor=vec4(mix(dip,c*vec3(.92,.95,.86),F*.93),1.);
 }`};
 const r=new Reflector(g,{textureWidth:gen,textureHeight:Math.round(gen*.5625),clipBias:.002,shader:sh,multisample:gen>1000?4:0});r.rotation.x=-Math.PI/2;r.position.y=.12;sahne.add(r);return r}
export async function yerebatan(v){
 const s=new T.Scene();s.background=new T.Color(0x0a0503);s.fog=new T.FogExp2(0x150a05,.042);
 const on=sutunlar(s);const w=su(s,v.gen||1920);
 // taş yol
 const [m,b]=mermer(77,[120,98,80]);m.repeat.set(1,1);const ym=new T.MeshStandardMaterial({map:m,bumpMap:b,bumpScale:3,roughness:.55});
 const q=rnd(4);for(let x=-26;x<26;x+=1.5){const k=new T.Mesh(new T.BoxGeometry(1.47,.34,1.7),ym);k.position.set(x+.75,.17+.02*q(),-AR/2);k.rotation.y=.01*(q()-.5);k.receiveShadow=k.castShadow=true;s.add(k)}
 s.add(new T.HemisphereLight(0x8a5a3a,0x1a120c,.35));
 // sütun dibinden vuran kandiller
 const kn=[];for(const [x,z,g] of [[-9.2,-13.8,1.2],[4.6,-18.4,1.5],[-4.6,-23,1.2],[13.8,-13.8,1.1],[0,-32,1.7],[-18.4,-18.4,1.1],[18.4,-27.6,1.2]]){const l=new T.PointLight(0xff8a3c,46*g,17,1.7);l.position.set(x+.9,.9,z+.9);s.add(l);const h=hale(0xffa050,2.3*g,.5);h.position.copy(l.position);s.add(h);kn.push([l,46*g,x])}
 // delikten inen gün ışığı
 const H=[];for(const [x,z,d,g] of [[-2.3,-11.5,.16,.42],[11.5,-20.7,-.1,.3]]){const h=huzme(0xffd9a8,g,.45,1.9,10.6);h.position.set(x,10.6,z);h.rotation.z=d;s.add(h);H.push(h);const l=new T.SpotLight(0xffdcae,260*g,16,.2,.8,1.4);l.position.set(x,9.8,z);l.target.position.set(x+d*10,0,z);s.add(l,l.target)}
 const kav=new T.PointLight(0xffb45a,15,11,1.5);kav.castShadow=true;kav.shadow.mapSize.set(v.gen?512:1024,v.gen?512:1024);kav.shadow.bias=-.004;kav.shadow.radius=6;s.add(kav);const kh=hale(0xffa844,1.7,.22);s.add(kh);
 const saye=new Kukla(v.yuru);s.add(saye.m);
 const kan=new Kukla(v.kandilci,1.25);kan.m.scale.set(1.75,1.75,1);s.add(kan.m);
 const sf=new T.SpotLight(0x86ffe6,0,15,.42,.6,1.2);s.add(sf,sf.target);sf.castShadow=true;const sh=huzme(0x7ff0da,.5,.06,2.6,9);s.add(sh);const fh=hale(0x8affea,1.3,.7);s.add(fh);const fl=new T.PointLight(0x7ff0da,0,6,1.6);s.add(fl);
 const tz=tozlar(1500,[-14,14,.2,7,-26,4],.011,0xffc890);s.add(tz);
 // Umay'ın kayın fidanı: ince ak gövde, dalında tek ak çaput
 const fid=new T.Group();s.add(fid);fid.position.set(3.05,.34,-AR/2-.25);
 {const kab=tuval(128,512,(c,w,h)=>{c.fillStyle='#d9d0bf';c.fillRect(0,0,w,h);const q=rnd(3);for(let i=0;i<70;i++){c.fillStyle=`rgba(40,28,20,${.3+.5*q()})`;c.fillRect(q()*w,q()*h,8+q()*46,1.5+q()*5)}});kab.repeat.set(1,3);
  const gm=new T.MeshStandardMaterial({map:kab,roughness:.8,color:0xb4b0a8,emissive:0x24221e,emissiveIntensity:.3});const dal=(p,r)=>{const e=new T.CatmullRomCurve3(p.map(a=>new T.Vector3(...a)));const g=new T.TubeGeometry(e,40,r,10);const a=g.attributes.position;for(let i=0;i<=40;i++){const c=e.getPoint(i/40);for(let k=0;k<=10;k++){const j=i*11+k,f=1-.72*i/40;a.setXYZ(j,c.x+(a.getX(j)-c.x)*f,c.y+(a.getY(j)-c.y)*f,c.z+(a.getZ(j)-c.z)*f)}}g.computeVertexNormals();const m=new T.Mesh(g,gm);m.castShadow=true;fid.add(m)};
  dal([[0,0,0],[.03,.4,0],[-.04,.85,.02],[.03,1.3,0],[0,1.72,0]],.024);dal([[-.03,.8,0],[-.2,1.0,.03],[-.42,1.12,.05]],.014);dal([[.01,1.02,0],[.2,1.22,-.02],[.36,1.42,0]],.013);dal([[0,1.32,0],[-.14,1.5,0],[-.24,1.7,.02]],.010);
  const yp=new T.Shape();yp.moveTo(0,0);yp.bezierCurveTo(.022,.012,.02,.036,0,.056);yp.bezierCurveTo(-.02,.036,-.022,.012,0,0);const ym2=new T.MeshStandardMaterial({color:0x4a5a2c,side:T.DoubleSide,roughness:.7,emissive:0x15180a,emissiveIntensity:.5});const q=rnd(12);const uc=[[-.42,1.12],[-.3,1.06],[-.16,.97],[.36,1.42],[.26,1.29],[.13,1.14],[-.24,1.7],[-.16,1.55],[0,1.74],[.02,1.6],[-.02,1.45],[.04,1.25]];
  for(const [x,y] of uc)for(let i=0;i<13;i++){const m=new T.Mesh(new T.ShapeGeometry(yp),ym2);m.position.set(x+.19*(q()-.5),y+.05-.20*q(),.05*(q()-.3));m.rotation.set(.5*(q()-.5),1.2*(q()-.5),Math.PI+(q()-.5)*2);m.scale.setScalar(.8+.6*q());fid.add(m)}}
 const cg=new T.PlaneGeometry(.075,.42,4,18);cg.translate(0,-.21,0);const cap=new T.Mesh(cg,new T.MeshStandardMaterial({color:0xd8d8d4,side:T.DoubleSide,roughness:.9,emissive:0x8c8f92,emissiveIntensity:.42}));cap.position.set(-.36,1.11,.06);fid.add(cap);const cp0=cg.attributes.position.array.slice();
 const bcg=new Bocekler(42);s.add(bcg.g);const bl=new T.PointLight(0xffb45a,0,9,1.5);s.add(bl);
 // uzakta geçen soğuk fener
 const uz=new Kukla(v.kandilci,1.25);uz.mat.color.set(0x2a2422);uz.m.scale.set(1.75,1.75,1);s.add(uz.m);const uh=hale(0x7ff0da,2.6,.9);s.add(uh);const uh2=hale(0xd8fff6,.5,1.2);s.add(uh2);const ul=new T.PointLight(0x6fe6d0,0,10,1.4);s.add(ul);
 const sel=[];for(const [x,z] of [[-7,-7],[2.3,-9.5],[9,-6],[-2.3,-16],[7,-18],[-11,-15]]){const l=new T.PointLight(0xffb866,0,26,1.25);l.position.set(x,3.4,z);s.add(l);sel.push(l)}
 const kam=new T.PerspectiveCamera(32,16/9,.05,120);
 return{s,kam,kare(o){const {t}=o;w.material.uniforms.t.value=t;tz.material.uniforms.t.value=t;H.forEach(h=>h.material.uniforms.t.value=t);
  kn.forEach(([l,g,x])=>l.intensity=g*(.86+.1*Math.sin(t*7+x)+.05*Math.sin(t*13.1+x*3)));
  const y=.34+(o.yy||0);saye.m.visible=o.saye!==false;saye.k=o.poz;saye.kare(o.kare);saye.m.position.set(o.x,y,-AR/2+.1);saye.m.rotation.y=o.don||0;const u=1.25/32;const jx=(o.jar?.[0]??11.4)*u,jy=(o.jar?.[1]??14.9)*u;
  kav.position.set(o.x+jx,y+jy,-AR/2+.32);kav.intensity=(saye.m.visible?8.5:0)*(o.isik??1)*(.93+.07*Math.sin(t*9));kh.position.set(o.x+jx,y+jy,-AR/2+.12);on.visible=!o.onsuz;kh.visible=saye.m.visible;kh.material.opacity=o.isik??1;saye.m.rotation.z=o.yat||0;
  const F=o.fidan||0;fid.visible=F>.01;fid.scale.setScalar(Math.max(.01,F));{const a=cg.attributes.position;for(let i=0;i<a.count;i++){const d=-cp0[i*3+1]/.42;a.setX(i,cp0[i*3]+d*d*(.10*Math.sin(t*1.7)+.05*Math.sin(t*3.1+d*3)+.05));a.setZ(i,d*.06*Math.sin(t*2.3+d*4))}a.needsUpdate=true}
  if(o.bocek){bcg.kos(t,o.bocek,o.bguc??1);bl.position.set(...(o.bisik||[0,1,-2]));bl.intensity=o.bl||0}else{bcg.kos(t,()=>[0,-5,0,0]);bl.intensity=0}
  const Z=o.uzak;uz.m.visible=uh.visible=uh2.visible=!!Z;ul.intensity=0;if(Z){uz.kare(Z.kare);uz.m.scale.x=1.75*Z.yon;uz.m.position.set(Z.x,.12,Z.z);const q=1.75*1.838/800;uh.position.set(Z.x+Z.yon*244*q,.12+470*q,Z.z+.05);uh2.position.copy(uh.position);ul.position.copy(uh.position);ul.intensity=26}
  sel.forEach((l,i)=>l.intensity=24*ss(i*.09,i*.09+.5,o.sel||0));
  
  const g=o.kandilci;kan.m.visible=sh.visible=fh.visible=!!g;sf.intensity=fl.intensity=0;if(g){kan.kare(g.kare);const yn=g.yon??-1;kan.m.scale.x=1.75*yn;kan.m.position.set(g.x,.34,g.z??-AR/2);const px=1.75*1.838/800,fx=g.x+yn*244*px,fy=.34+470*px;fh.position.set(fx,fy,kan.m.position.z+.06);fl.position.set(fx,fy,kan.m.position.z+.3);fl.intensity=9;sf.position.set(fx,fy,kan.m.position.z);sf.target.position.set(fx+yn*8,fy-(g.egim??2.2),kan.m.position.z);sf.intensity=(g.guc??1)*130;sh.position.copy(sf.position);sh.rotation.z=yn*(Math.PI/2-Math.atan2(g.egim??2.2,8));sh.material.uniforms.t.value=t;sh.material.uniforms.g.value=.5*(g.guc??1)}
  w.material.uniforms.hx.value.set(...(o.halka||[0,0,0,0]));
  kam.position.set(...o.kam);kam.fov=o.fov||32;kam.updateProjectionMatrix();kam.lookAt(...o.bak)}}}
