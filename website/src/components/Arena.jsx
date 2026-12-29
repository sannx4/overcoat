import {useEffect,useRef,useState} from 'react';
import * as THREE from 'three';
import {FocusView,FOCUS_PROFILES} from '../lib/focus.mjs';
import {TARGETS} from '../lib/raycast.mjs';

function texture(kind){
  const c=document.createElement('canvas');c.width=c.height=256;const g=c.getContext('2d');let seed=475;
  const rand=()=>{seed=(seed*1664525+1013904223)>>>0;return seed/4294967296;};
  g.fillStyle=kind==='brick'?'#393b32':'#3b4039';g.fillRect(0,0,256,256);
  if(kind==='brick'){
    for(let row=0;row<8;row++)for(let col=-1;col<5;col++){let x=col*64+(row%2)*32,y=row*32;const v=35+rand()*32;g.fillStyle='rgb('+Math.round(v+12)+','+Math.round(v+5)+','+Math.round(v)+')';g.fillRect(x+1,y+1,62,29);g.fillStyle='#ffffff0b';g.fillRect(x+1,y+1,62,2);}
  }else{for(let row=0;row<4;row++)for(let col=0;col<4;col++){const v=45+rand()*30;g.fillStyle='rgb('+v+','+(v+4)+','+v+')';g.fillRect(col*64+1,row*64+1,62,62);g.strokeStyle='#1e241f';g.strokeRect(col*64,row*64,64,64);}}
  for(let i=0;i<1800;i++){g.fillStyle=rand()>.5?'#fff1d00b':'#030a0820';g.fillRect(rand()*256,rand()*256,1+rand()*4,1+rand()*3);}
  const t=new THREE.CanvasTexture(c);t.colorSpace=THREE.SRGBColorSpace;t.wrapS=t.wrapT=THREE.RepeatWrapping;t.anisotropy=4;return t;
}
function buildArena(scene){
  const brick=texture('brick');brick.repeat.set(7,3);
  const paving=texture('floor');paving.repeat.set(9,20);
  const materials=[];
  const mat=(p)=>{const m=new THREE.MeshStandardMaterial(p);materials.push(m);return m;};
  const wall=mat({map:brick,roughness:.93,color:0xaba18c});const stone=mat({color:0x55564b,roughness:.88});const metal=mat({color:0x27312d,metalness:.75,roughness:.34});
  const floor=mat({map:paving,roughness:.55,metalness:.36,color:0x7f8d77});const wood=mat({color:0x66553d,roughness:.9});const dark=mat({color:0x171e1c,roughness:.7});
  const glass=mat({color:0x60736b,roughness:.3,metalness:.25,emissive:0x53665b,emissiveIntensity:.28});const amber=mat({color:0xe8c487,emissive:0xeaaa52,emissiveIntensity:2.1});
  const box=(x,y,z,w,h,d,m)=>{const ob=new THREE.Mesh(new THREE.BoxGeometry(w,h,d),m);ob.position.set(x,y,z);scene.add(ob);return ob;};
  box(0,-.16,-12,24,.3,64,floor);
  // A repeating original industrial district; no imported game assets.
  for(const side of [-1,1]){
    box(side*5.9,4.7,-14,1.4,9.4,48,wall);
    box(side*5.0,.18,-14,1.5,.36,48,stone);
    box(side*5.13,3.3,-14,.3,.18,48,stone);
    box(side*5.1,6.0,-14,.36,.24,48,stone);
    box(side*5.12,9.3,-14,.6,.4,48,stone);
    for(let i=0;i<8;i++){
      const z=6-i*5.3;
      box(side*5.0,4.4,z,.42,8.6,.52,stone);
      box(side*5.06,4.9,z-2.5,.12,2.05,2.35,dark);
      box(side*4.98,4.9,z-2.5,.12,1.82,2.02,glass);
      for(const offset of [-.68,0,.68])box(side*4.87,4.9,z-2.5+offset,.16,1.94,.06,metal);
      box(side*4.87,4.9,z-2.5,.16,.075,2.04,metal);
      box(side*4.82,3.85,z-2.5,.5,.18,2.4,stone);
      if(i%2===0){
        box(side*4.68,2.25,z-2.4,.22,3.1,2.8,dark);
        box(side*4.55,2.25,z-2.4,.11,2.75,2.45,metal);
        for(let j=0;j<10;j++)box(side*4.47,1+j*.28,z-2.4,.1,.035,2.45,stone);
        box(side*4.6,3.93,z-2.4,.45,.13,2.95,stone);
      }
      if(i%2===1){
        box(side*4.62,3.0,z,.7,.08,.15,metal);
        box(side*4.24,2.92,z,.23,.33,.23,amber);
        box(side*4.24,3.13,z,.41,.1,.41,metal);
        if(i<6){const light=new THREE.PointLight(0xffc071,19,12,2);light.position.set(side*4.1,2.9,z);scene.add(light);}
      }
    }
  }
  // Solid, brass practice panel placed to the left of the spawn.
  box(-3.8,1.6,5.5,.35,3.2,4.5,wood);
  for(const z of [3.35,7.65])box(-3.59,1.6,z,.07,3.2,.12,amber);
  for(const y of [.25,2.95])box(-3.59,y,5.5,.07,.1,4.3,metal);
  box(0,3,9.5,12,6,1,wall);
  // Railway bridge, far end and factory silhouette.
  box(0,6.85,-14,10.6,1.0,3.4,metal);
  for(let i=0;i<11;i++)box(-5+i,7.5,-12.4,.09,.9,.09,stone);
  box(0,7.98,-12.4,10.2,.08,.08,stone);
  box(0,5.0,-38,12,10,1,wall);box(0,2.2,-37.4,3.1,4.4,.2,dark);
  for(let i=0;i<5;i++)box(-9+i*4.5,13,-39,2.6,8.5,4,wall);
  // Cargo, cross-braces and industrial barrels.
  const crate=(x,z,s)=>{box(x,s*.5,z,s,s,s,wood);for(const dx of [-.4,.4])box(x+dx*s,s*.5,z+s/2+.01,.1*s,s+.05,.055,metal);for(const y of [.12,.88])box(x,y*s,z+s/2+.04,s,.09*s,.08,stone);};
  crate(-2.7,-2,1.5);crate(-3.35,-4.1,1.8);crate(2.7,-7.0,1.8);crate(3.5,-9.1,1.2);crate(-1.5,-20,1.8);
  for(const [x,z] of [[3.7,0.3],[3.8,1.2],[-4,-10.6]]){const b=new THREE.Mesh(new THREE.CylinderGeometry(.4,.43,1,12),metal);b.position.set(x,.5,z);scene.add(b);for(const y of [.14,.85]){const ring=new THREE.Mesh(new THREE.CylinderGeometry(.44,.44,.065,12),stone);ring.position.set(x,y,z);scene.add(ring);}}
  // Faint line of tram tracks with wet highlights.
  for(const x of [-.75,.75])box(x,.014,-14,.055,.025,48,metal);
  const sun=new THREE.DirectionalLight(0xc0d6d2,1.7);sun.position.set(-3,12,-8);scene.add(sun);
  scene.add(new THREE.HemisphereLight(0x929d9c,0x34332c,1.4));
  const distant=new THREE.PointLight(0xd9bf92,20,18);distant.position.set(0,3,-25);scene.add(distant);
  // Original training boards use the same dimensions as the browser ray fixtures.
  const board=mat({color:0x26332d,roughness:.65,metalness:.35});
  const face=mat({color:0xb28a49,roughness:.5,metalness:.2});
  for(const t of TARGETS){const [x,y,z]=t.center;box(x,y,z,...t.size,board);box(x,y,z+.105,.68,.68,.035,face);box(x,y,z+.135,.26,.26,.035,board);box(x,y,z-.04,.12,y*2,.12,metal);}
  return {textures:[brick,paving],materials};
}
export default function Arena({yaw,pitch,position,aiming=false,reduced=false,profile=FOCUS_PROFILES[0],impact=null}){
  const host=useRef(null),render=useRef(null),look=useRef({yaw,pitch,position,aiming,reduced,profile,impact});const [failed,setFailed]=useState(false);
  look.current={yaw,pitch,position,aiming,reduced,profile,impact};
  useEffect(()=>{const el=host.current;let renderer,scene,camera,resources,observer;let disposed=false,raf=0;
    try{
      renderer=new THREE.WebGLRenderer({antialias:true,alpha:false,powerPreference:'high-performance'});renderer.setPixelRatio(Math.min(window.devicePixelRatio||1,1.5));renderer.outputColorSpace=THREE.SRGBColorSpace;renderer.toneMapping=THREE.ACESFilmicToneMapping;renderer.toneMappingExposure=1.25;el.appendChild(renderer.domElement);
      scene=new THREE.Scene();scene.background=new THREE.Color(0x37433f);scene.fog=new THREE.FogExp2(0x3b4742,.045);
      camera=new THREE.PerspectiveCamera(64,1,.05,110);camera.position.set(0,1.65,5.5);camera.rotation.order='YXZ';resources=buildArena(scene);
      const view=new FocusView();let lastTime=performance.now(),previous=null,lastImpact=null,impactUntil=0,lastFrame=null;
      const marker=new THREE.Mesh(new THREE.SphereGeometry(.045,12,8),new THREE.MeshBasicMaterial({color:0xf0cd82}));marker.visible=false;scene.add(marker);
      const draw=(now=performance.now(),force=false)=>{
        if(disposed)return;const q=look.current,p=q.position,dt=Math.max(0,(now-lastTime)/1000);lastTime=now;
        if(previous&&p&&(p.dashes<previous.dashes||p.landings<previous.landings||p.kicks<previous.kicks))view.reset();
        view.setReduced(q.reduced);view.setAim(q.aiming);
        if(previous&&p){if(p.dashes>previous.dashes||p.kicks>previous.kicks){const speed=Math.hypot(p.vx,p.vz)||1;view.dash((p.vx*Math.cos(q.yaw)-p.vz*Math.sin(q.yaw))/speed);}if(p.landings>previous.landings)view.land();}
        previous=p;
        const visual=view.step(dt,q.profile);camera.rotation.set(q.pitch,q.yaw,visual.bank,'YXZ');camera.fov=visual.fov;camera.updateProjectionMatrix();
        if(p)camera.position.set(p.x,p.y+.62+visual.settle,p.z);
        if(q.impact!==lastImpact){lastImpact=q.impact;impactUntil=now+1250;if(q.impact?.kind==='TARGET'||q.impact?.kind==='WORLD'){const hit=q.impact,n=hit.normal??[0,0,0];marker.position.set(...hit.position.map((v,i)=>v+n[i]*.045));marker.material.color.set(hit.kind==='TARGET'?0xf0cd82:0xd78b73);}}
        marker.visible=!!lastImpact&&['TARGET','WORLD'].includes(lastImpact.kind)&&now<impactUntil;
        renderer.domElement.dataset.fov=visual.fov.toFixed(2);
        const key=[camera.position.x,camera.position.y,camera.position.z,q.yaw,q.pitch,visual.bank,visual.fov,marker.visible,lastImpact?.id];
        if(force||!lastFrame||key.some((v,i)=>typeof v==="number"?Math.abs(v-(lastFrame[i]??Infinity))>1e-5:v!==lastFrame[i])){renderer.render(scene,camera);lastFrame=key;}
      };
      const frame=now=>{draw(now);if(!disposed)raf=requestAnimationFrame(frame);};
      raf=requestAnimationFrame(frame);
      const resize=()=>{const w=Math.max(1,el.clientWidth),h=Math.max(1,el.clientHeight);camera.aspect=w/h;camera.updateProjectionMatrix();renderer.setSize(w,h,false);draw(performance.now(),true);};render.current=draw;observer=new ResizeObserver(resize);observer.observe(el);resize();
      const onLost=(event)=>{event.preventDefault();setFailed(true);};renderer.domElement.addEventListener('webglcontextlost',onLost);return()=>{disposed=true;cancelAnimationFrame(raf);observer.disconnect();render.current=null;renderer.domElement.removeEventListener('webglcontextlost',onLost);scene.traverse(o=>{if(o.geometry)o.geometry.dispose();});marker.material.dispose();resources.materials.forEach(m=>m.dispose());resources.textures.forEach(t=>t.dispose());renderer.dispose();renderer.domElement.remove();};
    }catch(error){console.warn('WebGL arena unavailable',error);setFailed(true);cancelAnimationFrame(raf);renderer?.dispose();return()=>{observer?.disconnect();renderer?.domElement.remove();};}
  },[]);
  return <div ref={host} className="arena-render" aria-hidden="true">{failed&&<div className="arena-fallback">3D preview unavailable. Gesture input still works; enable WebGL or use a compatible browser.</div>}</div>;
}
