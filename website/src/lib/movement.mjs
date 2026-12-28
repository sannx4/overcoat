/** Browser movement lab: deterministic fixed-step approximation of native Godot motion.
 * Colliders are expanded horizontal rectangles; Godot remains authoritative for native collision.
 */
export const DEFAULTS=Object.freeze({deadZone:24,maxSwipe:180,minSpeed:8,maxSpeed:13,carry:.25,maxDistance:5,gravity:18,leapHeight:.56,groundDamping:5,airDamping:1.4,maxRedirects:2,redirectCooldown:.10,kickRetention:.82,kickVerticalFloor:1.7,kickMinApproach:2,kickClearance:.65,kickCooldown:.20,radius:.32,groundY:.86});
const clamp=(v,min,max)=>Math.max(min,Math.min(max,v));
const limit=(x,z,max)=>{const n=Math.hypot(x,z),s=n>max&&n>0?max/n:1;return [x*s,z*s];};
const dot=(x,z,n)=>x*n[0]+z*n[1];
const EPS=1e-7;
export function solveDash(dx,dy,yaw,options={}){
 const c={...DEFAULTS,...options};const n=Math.hypot(dx,dy);
 if(!Number.isFinite(n)||!Number.isFinite(yaw)||n<Math.max(c.deadZone,.001))return [0,0];
 const max=Math.max(0,c.maxSpeed),min=clamp(c.minSpeed,0,max);
 const speed=min+(max-min)*clamp((n-c.deadZone)/Math.max(c.maxSwipe-c.deadZone,.001),0,1);
 const x=dx/n,z=dy/n;return [(x*Math.cos(yaw)+z*Math.sin(yaw))*speed,(-x*Math.sin(yaw)+z*Math.cos(yaw))*speed];
}
export const rect=(x,z,w,d,kick=false,id='wall')=>({x0:x-w/2,x1:x+w/2,z0:z-d/2,z1:z+d/2,kick,id});
export const ARENA_COLLIDERS=Object.freeze([
 rect(-5.9,-14,1.4,48,true,'left-wall'),rect(5.9,-14,1.4,48,true,'right-wall'),
 rect(0,-38,12,1,false,'rear-wall'),rect(0,9.5,12,1,false,'front-wall'),
 rect(-3.8,5.5,.35,4.5,true,'training-wall'),
 ...[[-2.7,-2,1.5],[-3.35,-4.1,1.8],[2.7,-7,1.8],[3.5,-9.1,1.2],[-1.5,-20,1.8]].map(([x,z,s],i)=>rect(x,z,s,s,false,'crate-'+i)),
 ...[[3.7,.3],[3.8,1.2],[-4,-10.6]].map(([x,z],i)=>rect(x,z,.88,.88,false,'barrel-'+i))
]);
/** Swept point vs expanded boxes, returning all equal-time normals (corner detection). */
export function sweep(x,z,dx,dz,boxes,radius){
 let best=null;
 for(const b of boxes){
  let enter=-Infinity,exit=Infinity,normals=[],valid=true;
  for(const [p,d,lo,hi,axis] of [[x,dx,b.x0-radius,b.x1+radius,0],[z,dz,b.z0-radius,b.z1+radius,1]]){
   if(Math.abs(d)<EPS){if(p<lo-EPS||p>hi+EPS){valid=false;break;}continue;}
   let a=(lo-p)/d,h=(hi-p)/d,sign=-1;if(a>h){[a,h]=[h,a];sign=1;}
   const n=axis===0?[sign,0]:[0,sign];
   if(a>enter+EPS){enter=a;normals=[n];}else if(Math.abs(a-enter)<=EPS){normals.push(n);}
   exit=Math.min(exit,h);
   if(enter>exit+EPS){valid=false;break;}
  }
  if(!valid||enter<-EPS||enter>1||exit<0||!normals.length)continue;
  const t=Math.max(0,enter);const hits=normals.map(n=>({n,box:b}));
  if(!best||t<best.t-EPS)best={t,hits};else if(Math.abs(t-best.t)<=EPS)best.hits.push(...hits);
 }
 return best;
}
export class MovementModel{
 constructor({config={},colliders=ARENA_COLLIDERS,spawn=[0,.86,5.5]}={}){this.c={...DEFAULTS,...config};this.colliders=colliders;this.spawn=[...spawn];this.reset();}
 reset(){Object.assign(this,{x:this.spawn[0],y:this.spawn[1],z:this.spawn[2],vx:0,vy:0,vz:0,grounded:true,activeFlight:false,charges:this.c.maxRedirects,kickRemaining:1,redirects:0,kicks:0,landings:0,dashes:0,rejections:0,kickRejections:0,cooldown:0,kickTimer:0,budget:0,flightTime:0,peak:0,launchY:this.spawn[1],pending:null,event:'READY'});}
 queueDash(dx,dy,yaw,deadZone=this.c.deadZone){const target=solveDash(dx,dy,yaw,{...this.c,deadZone});if(Math.hypot(...target)<EPS){this.event='BELOW_THRESHOLD';return false;}if(this.pending){this.event='INPUT_PENDING';return false;}this.pending=target;return true;}
 consume(){if(!this.pending)return;const [tx,tz]=this.pending;this.pending=null;
  if(!this.grounded){
   if(!this.activeFlight||!this.charges||this.cooldown>EPS){this.event=!this.activeFlight?'WAIT_FOR_LANDING':!this.charges?'NO_CHARGES':'COOLDOWN';this.rejections++;return;}
   this.charges--;this.redirects++;this.event='REDIRECT';
  }else{this.vy=Math.sqrt(2*this.c.gravity*this.c.leapHeight);this.grounded=false;this.activeFlight=true;this.flightTime=0;this.peak=0;this.launchY=this.y;this.event='LEAP';}
  [this.vx,this.vz]=limit(this.vx*this.c.carry+tx,this.vz*this.c.carry+tz,this.c.maxSpeed);this.budget=this.c.maxDistance;this.dashes++;this.cooldown=this.c.redirectCooldown;
 }
 step(dt=1/60){
  if(!(dt>0&&dt<=.05))throw new RangeError('Movement step must be >0 and <=0.05 s');
  const c=this.c;this.cooldown=Math.max(0,this.cooldown-dt);this.kickTimer=Math.max(0,this.kickTimer-dt);this.consume();
  if(!this.grounded)this.vy=Math.max(-25,this.vy-c.gravity*dt);else this.vy=0;
  [this.vx,this.vz]=limit(this.vx,this.vz,Math.min(c.maxSpeed,this.budget/dt));
  const ix=this.vx,iz=this.vz,bx=this.x,bz=this.z,contacts=[];
  let dx=this.vx*dt,dz=this.vz*dt;
  for(let i=0;i<3&&Math.hypot(dx,dz)>EPS;i++){
   const hit=sweep(this.x,this.z,dx,dz,this.colliders,c.radius);
   if(!hit){this.x+=dx;this.z+=dz;break;}
   const t=Math.max(0,hit.t-1e-5);this.x+=dx*t;this.z+=dz*t;dx*=1-hit.t;dz*=1-hit.t;
   for(const h of hit.hits){contacts.push(h);const n=h.n;const d=dot(dx,dz,n),v=dot(this.vx,this.vz,n);if(d<0){dx-=d*n[0];dz-=d*n[1];}if(v<0){this.vx-=v*n[0];this.vz-=v*n[1];}}
  }
  this.budget=Math.max(0,this.budget-Math.hypot(this.x-bx,this.z-bz));
  const wasGrounded=this.grounded;this.y+=this.vy*dt;
  if(this.y<=c.groundY&&this.vy<=0){this.y=c.groundY;this.vy=0;this.grounded=true;}else this.grounded=false;
  if(!wasGrounded){this.flightTime+=dt;this.peak=Math.max(this.peak,this.y-this.launchY);if(this.grounded){this.charges=c.maxRedirects;this.kickRemaining=1;this.activeFlight=false;this.cooldown=0;this.landings++;this.event='LANDED';}}
  if(!this.grounded&&this.activeFlight){
   const candidate=contacts.filter(h=>h.box.kick&&-dot(ix,iz,h.n)>=c.kickMinApproach).sort((a,b)=>dot(ix,iz,a.n)-dot(ix,iz,b.n))[0];
   if(candidate){
    const n=candidate.n,d=dot(ix,iz,n);let [rx,rz]=limit((ix-2*d*n[0])*c.kickRetention,(iz-2*d*n[1])*c.kickRetention,c.maxSpeed);
    const length=Math.hypot(rx,rz),corner=contacts.some(h=>dot(h.n[0],h.n[1],n)<.94);
    const blocked=length<EPS||corner||this.budget<.05||!!sweep(this.x,this.z,rx/length*c.kickClearance,rz/length*c.kickClearance,this.colliders,c.radius);
    if(!this.kickRemaining||this.kickTimer>EPS||blocked){this.kickRejections++;if(blocked)this.event='KICK_BLOCKED';}
    else{this.vx=rx;this.vz=rz;this.vy=Math.max(this.vy,c.kickVerticalFloor);this.kickRemaining=0;this.kickTimer=c.kickCooldown;this.kicks++;this.event='WALL_KICK';}
   }
  }
  const damping=Math.exp(-(this.grounded?c.groundDamping:c.airDamping)*dt);this.vx*=damping;this.vz*=damping;if(Math.hypot(this.vx,this.vz)<.02){this.vx=this.vz=0;}
 }
 snapshot(){return {x:this.x,y:this.y,z:this.z,vx:this.vx,vy:this.vy,vz:this.vz,speed:Math.hypot(this.vx,this.vz),grounded:this.grounded,charges:this.charges,maxCharges:this.c.maxRedirects,kickRemaining:this.kickRemaining,kicks:this.kicks,redirects:this.redirects,landings:this.landings,dashes:this.dashes,rejections:this.rejections,kickRejections:this.kickRejections,budget:this.budget,flightTime:this.flightTime,peak:this.peak,event:this.event};}
}
