export const FOCUS_PROFILES=Object.freeze([
 Object.freeze({id:'long_glass',label:'Long glass',fov:36,mask:true}),
 Object.freeze({id:'iron_sight',label:'Iron sight',fov:48,mask:false})
]);
const clamp=(v,lo,hi)=>Math.max(lo,Math.min(hi,v));
const lerp=(a,b,t)=>a+(b-a)*t;
export class FocusView{
 constructor(){this.reset();}
 reset(){Object.assign(this,{bank:0,pulse:0,settle:0,focusFov:64,bankTarget:0,pulseTarget:0,settleTarget:0,aiming:false,reduced:false});}
 dash(localX){if(!this.reduced&&!this.aiming){this.bankTarget=-clamp(localX,-1,1)*4*Math.PI/180;this.pulseTarget=4;}}
 land(){if(!this.reduced&&!this.aiming)this.settleTarget=-.04;}
 setReduced(value){this.reduced=!!value;if(this.reduced){this.bank=this.pulse=this.settle=this.bankTarget=this.pulseTarget=this.settleTarget=0;}}
 setAim(value){if(this.aiming===value)return;this.aiming=value;if(value){this.focusFov+=this.pulse;this.pulse=this.bankTarget=this.pulseTarget=this.settleTarget=0;}}
 step(delta,profile=FOCUS_PROFILES[0]){
  const dt=clamp(delta,0,.1),e=1-Math.exp(-22*dt),d=Math.exp(-9*dt);
  if(!this.reduced){this.bank=lerp(this.bank,this.bankTarget,e);this.pulse=lerp(this.pulse,this.pulseTarget,e);this.settle=lerp(this.settle,this.settleTarget,e);this.bankTarget*=d;this.pulseTarget*=d;this.settleTarget*=d;}
  const target=this.aiming?profile.fov:64;this.focusFov=lerp(this.focusFov,target,1-Math.exp(-16*dt));if(Math.abs(this.focusFov-target)<.01)this.focusFov=target;
  return {bank:this.bank,settle:this.settle,fov:this.focusFov+this.pulse};
 }
}
export class ShotGate{
 constructor(cooldownMs=350){this.cooldownMs=cooldownMs;this.nextId=1;this.reset();}
 reset(){this.lastAt=-Infinity;this.accepted=0;this.rejected=0;this.begin();}
 begin(){this.armed=false;this.current=null;this.status='READY';}
 arm(){this.armed=true;this.status='AIMING';}
 disarm(){this.armed=false;}
 cancel(){this.disarm();this.status='CANCELED';}
 release(time,origin,direction,profileId){
  if(!this.armed)return null;this.armed=false;
  if(!Number.isFinite(time)||time<0||time-this.lastAt<this.cooldownMs){this.rejected++;this.status='COOLDOWN';return null;}
  const length=Math.hypot(...direction);
  if(origin.length!==3||direction.length!==3||!origin.every(Number.isFinite)||!direction.every(Number.isFinite)||length<1e-6){this.rejected++;this.status='INVALID_AIM';return null;}
  this.current={id:this.nextId++,timeMs:time,origin:[...origin],direction:direction.map(n=>n/length),profileId};this.lastAt=time;this.accepted++;this.status='FIRED';return this.current;
 }
 snapshot(){return {current:this.current,accepted:this.accepted,rejected:this.rejected,status:this.status};}
}
export function aimDirection(yaw,pitch){const c=Math.cos(pitch);return [-Math.sin(yaw)*c,Math.sin(pitch),-Math.cos(yaw)*c];}
