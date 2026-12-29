import test from 'node:test';
import assert from 'node:assert/strict';
import {FocusView,FOCUS_PROFILES,ShotGate,aimDirection} from '../src/lib/focus.mjs';
import {resolveRay} from '../src/lib/raycast.mjs';
import {MovementModel} from '../src/lib/movement.mjs';
test('camera feedback bounded and reduced motion cancels optional effects',()=>{
 const f=new FocusView();
 for(let i=0;i<100;i++){f.dash(i%2?1:-1);const s=f.step(1/60);assert.ok(Math.abs(s.bank)<=4*Math.PI/180);assert.ok(s.fov<=68);}
 f.land();assert.ok(f.step(.05).settle<0);f.setReduced(true);f.dash(1);f.land();const s=f.step(.05);assert.equal(s.bank,0);assert.equal(s.settle,0);assert.equal(s.fov,64);
});
test('scope transitions monotonically and uses a single view state',()=>{
 const f=new FocusView();f.setAim(true);let p=64;
 for(let i=0;i<90;i++){const v=f.step(1/60).fov;assert.ok(v<=p&&v>=36);p=v;}assert.equal(p,36);
 f.setAim(false);for(let i=0;i<90;i++){const v=f.step(1/60).fov;assert.ok(v>=p&&v<=64);p=v;}assert.equal(p,64);
 f.setAim(true);for(let i=0;i<90;i++)p=f.step(1/60,FOCUS_PROFILES[1]).fov;assert.equal(p,48);
});
test('scope entry starts from current visual FOV without a jump',()=>{
 const f=new FocusView();f.dash(1);const before=f.step(.05).fov;f.setAim(true);assert.equal(f.step(0).fov,before);
});
test('shot gate enforces edge, cooldown, cancel and monotonic IDs after reset',()=>{
 const g=new ShotGate(),p=[0,1.48,5.5],d=[0,0,-1];
 assert.equal(g.release(0,p,d,'long_glass'),null);g.arm();assert.equal(g.release(100,p,d,'long_glass').id,1);
 assert.equal(g.release(100,p,d,'long_glass'),null);g.begin();g.arm();assert.equal(g.release(449,p,d,'long_glass'),null);assert.equal(g.rejected,1);
 g.begin();g.arm();g.cancel();assert.equal(g.release(450,p,d,'long_glass'),null);g.begin();g.arm();assert.equal(g.release(450,p,d,'long_glass').id,2);
 g.reset();g.arm();assert.equal(g.release(20,p,d,'long_glass').id,3);
});
test('direction from unrolled aim, clear target, wall occlusion and miss',()=>{
 const clear=resolveRay({id:1,origin:[0,1.48,5.5],direction:aimDirection(0,0)});assert.equal(clear.kind,'TARGET');assert.equal(clear.collider,'clear-target');assert.ok(Math.abs(clear.position[2]+5.91)<1e-8);
 const blocked=resolveRay({id:2,origin:[2.7,1.48,5.5],direction:[0,0,-1]});assert.equal(blocked.kind,'WORLD');assert.equal(blocked.collider,'crate-2');
 const miss=resolveRay({id:3,origin:[0,3,0],direction:[0,1,0]});assert.equal(miss.kind,'MISS');assert.equal(miss.distance,100);
 assert.equal(resolveRay({id:4,origin:[0,0,0],direction:[0,0,0]}).kind,'INVALID');
});

test('browser drill movement then aim release respects clear and blocked fixtures',()=>{
 for(const [x,kind] of [[0,'TARGET'],[2.7,'WORLD']]){
  const m=new MovementModel();m.x=x;m.queueDash(0,-28,0);
  for(let i=0;i<39;i++)m.step(1/60);
  assert.equal(m.grounded,true);
  const g=new ShotGate();g.arm();const cmd=g.release(650,[m.x,m.y+.62,m.z],aimDirection(0,0),'long_glass');
  assert.equal(resolveRay(cmd).kind,kind);
 }
});
