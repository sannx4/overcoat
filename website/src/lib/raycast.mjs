import {ARENA_COLLIDERS} from './movement.mjs';
export const TARGETS=Object.freeze([
 Object.freeze({id:'clear-target',center:[0,1.48,-6],size:[.9,1,.18],kind:'TARGET'}),
 Object.freeze({id:'occluded-target',center:[2.7,1.48,-10],size:[.9,1,.18],kind:'TARGET'})
]);
const world=ARENA_COLLIDERS.map(b=>{
 const height=b.id==='training-wall'?3.2:b.id.startsWith('crate-')?(b.x1-b.x0):b.id.startsWith('barrel-')?1: b.id==='rear-wall'?10:6;
 return {id:b.id,kind:'WORLD',center:[(b.x0+b.x1)/2,height/2,(b.z0+b.z1)/2],size:[b.x1-b.x0,height,b.z1-b.z0]};
});
export const SHOT_COLLIDERS=Object.freeze([...world,{id:'floor',kind:'WORLD',center:[0,-.16,-12],size:[24,.3,64]},...TARGETS]);
/** Nearest ray/AABB intersection in the browser practice model. The native
 * Godot resolver queries real 3D collision shapes; decorative mesh details
 * are intentionally not part of this browser approximation. */
export function resolveRay(command,colliders=SHOT_COLLIDERS,maxDistance=100){
 const {id,origin,direction}=command;
 const length=Math.hypot(...direction);
 if(origin.length!==3||direction.length!==3||!origin.every(Number.isFinite)||!direction.every(Number.isFinite)||length<1e-6)return {id,kind:'INVALID',position:[...origin],distance:0,collider:''};
 const d=direction.map(n=>n/length);
 let nearest=null;
 for(const b of colliders){
  let near=0,far=maxDistance,normal=[0,0,0],valid=true;
  for(let k=0;k<3;k++){
   const lo=b.center[k]-b.size[k]/2,hi=b.center[k]+b.size[k]/2;
   if(Math.abs(d[k])<1e-9){if(origin[k]<lo||origin[k]>hi){valid=false;break;}continue;}
   let a=(lo-origin[k])/d[k],z=(hi-origin[k])/d[k],sign=-1;
   if(a>z){[a,z]=[z,a];sign=1;}
   if(a>near){near=a;normal=[0,0,0];normal[k]=sign;}
   far=Math.min(far,z);
   if(near>far){valid=false;break;}
  }
  if(valid&&far>=0&&near<=maxDistance&&(!nearest||near<nearest.distance-1e-8||(Math.abs(near-nearest.distance)<1e-8&&b.kind==='WORLD'))){
   nearest={id,kind:b.kind,collider:b.id,distance:near,normal,position:origin.map((n,i)=>n+d[i]*near)};
  }
 }
 return nearest??{id,kind:'MISS',collider:'',distance:maxDistance,position:origin.map((n,i)=>n+d[i]*maxDistance)};
}
