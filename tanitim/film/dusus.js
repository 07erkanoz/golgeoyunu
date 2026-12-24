import * as T from 'three';
import {ss,mix,rnd,hale,tozlar,Kukla,Bocekler,leke} from './ortak.js';
/// Yaprak gibi süzülüş: karanlıkta Sâye ve ateşböcekleri; yukarıda uzaklaşan perde.
export async function dusus(v){const s=new T.Scene();s.background=new T.Color(0x040202);
 const p=new T.Mesh(new T.PlaneGeometry(1.7,1.05),new T.MeshBasicMaterial({color:0xff9a4a,transparent:true}));s.add(p);const ph=hale(0xff8a3c,5,.5);s.add(ph);
 const k=new Kukla(v.dusus,1.25);k.m.geometry.translate(0,-.62,0);s.add(k.m);const b=new Bocekler(16,0xffbe60,.17);s.add(b.g);const h=hale(0xffa040,2.6,.32);h.renderOrder=1;s.add(h);
 const tz=tozlar(500,[-4,4,-14,8,-4,3],.010,0xffb870,5);s.add(tz);const kam=new T.PerspectiveCamera(34,16/9,.05,60);
 return{s,kam,kare({t,u}){tz.material.uniforms.t.value=t;const y=-u*5.5;k.kare(t*24);k.m.position.set(.45*Math.sin(t*1.15),y,0);k.m.rotation.z=.38*Math.sin(t*1.15+.9)-.12;h.position.set(k.m.position.x,y,-.3);
  p.position.set(.2,1.6+2.2*u,-6-7*u);p.material.opacity=1-ss(.55,1,u);p.material.color.setRGB(1,.42,.14).multiplyScalar(.9*(1-.6*u));ph.position.copy(p.position);ph.material.opacity=.7*(1-u);
  b.kos(t,(i,t,q)=>{const a=t*(1.1+.5*q.r[0])+q.f,r=.5+.55*q.r[1];return[k.m.position.x*.6+Math.cos(a)*r,y+.95*(q.r[2]*2-1)+.12*Math.sin(t*2+q.f)+.25,Math.sin(a)*r*.8,1]});
  kam.position.set(0,y+.15+.5*(1-u),4.0-.5*u);kam.lookAt(0,y+.05,0)}}}
