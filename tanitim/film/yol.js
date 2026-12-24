import * as T from 'three';
import {tozlar} from './ortak.js';
/// Oyunun kendi sahnesi iki katman hâlinde: uzaktaki manzara ve öndeki dünya.
export function yol(){const s=new T.Scene();s.background=new T.Color(0);const y=new T.TextureLoader();
 const kat=(z,b,sira)=>{const m=new T.Mesh(new T.PlaneGeometry(16,9),new T.MeshBasicMaterial({transparent:sira>0,depthWrite:false,toneMapped:false}));m.position.z=z;m.scale.setScalar(b);m.renderOrder=sira;s.add(m);return m};
 const D=16/(2*Math.tan(17*Math.PI/180)*16/9)/1,a=kat(-3,(D+3)/D,0),b=kat(0,1,1);const kam=new T.PerspectiveCamera(34,16/9,.1,60);const tz=tozlar(160,[-9,9,-5,5,.5,6],.010,0xffe0b0,12);tz.renderOrder=3;s.add(tz);
 const al=u=>new Promise((ok,no)=>y.load(u,t=>{t.colorSpace=T.SRGBColorSpace;t.generateMipmaps=false;t.minFilter=T.LinearFilter;ok(t)},0,()=>no('yok '+u)));
 const bek=new Map();const once=async ad=>{let n=60;const L=[];for(let i=2;i<60;i++){const k=String(i).padStart(3,'0');L.push(Promise.all([al(`hafif/${ad}/a${k}.webp`),al(`hafif/${ad}/b${k}.webp`)]).then(r=>bek.set(ad+i,r)).catch(()=>{}))}for(let i=0;i<60;i+=12)L.push(al(`oyun_on/${ad}/${String(i).padStart(3,'0')}.png`).then(r=>bek.set(ad+'on'+i,[r,null])).catch(()=>{}));await Promise.all(L)};
 return{s,kam,duz:true,once,canli(o){const r=bek.get(o.ad+o.kare)||bek.get(o.ad+'on'+Math.floor(o.kare/12)*12);if(!r)return;if(a.material.map!==r[0]){a.material.map=r[0];a.material.needsUpdate=!a.u;a.u=1}b.visible=!!r[1];if(r[1]&&b.material.map!==r[1]){b.material.map=r[1];b.material.needsUpdate=!b.u;b.u=1}},async hazirla(o){const n=String(o.kare).padStart(3,'0');const [A,B]=await Promise.all([al(`oyun/${o.ad}/a${n}.png`),al(`oyun/${o.ad}/b${n}.png`)]);a.material.map?.dispose();b.material.map?.dispose();a.material.map=A;b.material.map=B;a.material.needsUpdate=b.material.needsUpdate=true},
  kare({t,u,x=0,yy=0}){tz.material.uniforms.t.value=t;const z=D*(.90-.10*u);kam.position.set(x+.35*(u-.5),yy,z);kam.lookAt(x+.12*(u-.5),yy,-1)}}}
