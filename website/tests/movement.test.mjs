import {test} from 'node:test';
import assert from 'node:assert/strict';
import {solveDash,MovementModel,rect,DEFAULTS} from '../src/lib/movement.mjs';
const near=(a,b,e=.001)=>assert.ok(Math.abs(a-b)<e, a+' differs from '+b);
const tick=(m,n,dt=1/60)=>{for(let i=0;i<n;i++)m.step(dt);};
test('threshold, cardinals, finite input and cap',()=>{
 assert.deepEqual(solveDash(23,0,0),[0,0]);assert.deepEqual(solveDash(Infinity,0,0),[0,0]);
 near(solveDash(24,0,0)[0],8);near(solveDash(180,0,0)[0],13);near(solveDash(0,-180,0)[1],-13);
 for(const [x,y] of [[180,180],[-180,-180],[0,1000]])near(Math.hypot(...solveDash(x,y,0)),13);
 near(solveDash(0,-180,Math.PI/2)[0],-13);
});
test('vault bounds at 30, 60 and 120 fixed ticks',()=>{
 const durations=[],heights=[];
 for(const rate of [30,60,120]){
  const m=new MovementModel({colliders:[]});
  m.queueDash(180,0,0);m.step(1/rate);
  while(!m.grounded&&m.flightTime<1)m.step(1/rate);
  assert.ok(m.grounded&&m.peak>.40&&m.peak<.60&&m.flightTime>.35&&m.flightTime<.65);
  assert.ok(m.x>2&&m.x<=DEFAULTS.maxDistance+.01);durations.push(m.flightTime);heights.push(m.peak);
 }
 assert.ok(Math.max(...durations)-Math.min(...durations)<.08);assert.ok(Math.max(...heights)-Math.min(...heights)<.1);
});
test('two redirects, cooldown, vertical preservation and landing restoration',()=>{
 const m=new MovementModel({colliders:[]});m.queueDash(180,0,0);tick(m,1);
 assert.ok(m.queueDash(0,-180,0));assert.equal(m.queueDash(-180,0,0),false);tick(m,1);
 assert.equal(m.charges,2);assert.equal(m.event,'COOLDOWN');tick(m,7);
 let vy=m.vy;m.queueDash(0,-180,0);tick(m,1);assert.equal(m.charges,1);near(m.vy,vy-DEFAULTS.gravity/60);
 tick(m,6);m.queueDash(-180,0,0);tick(m,1);assert.equal(m.charges,0);assert.equal(m.redirects,2);
 tick(m,6);m.queueDash(0,180,0);tick(m,1);assert.equal(m.event,'NO_CHARGES');assert.equal(m.charges,0);
 tick(m,60);assert.ok(m.grounded);assert.equal(m.charges,2);
});
test('designated wall reflects once and cannot be farmed midair',()=>{
 const m=new MovementModel({colliders:[rect(-3.8,5.5,.35,4.5,true)]});m.queueDash(-180,0,0);
 for(let i=0;i<40&&m.kicks===0;i++)m.step();
 assert.equal(m.kicks,1);assert.ok(m.vx>0);assert.equal(m.kickRemaining,0);
 m.queueDash(-180,0,0);tick(m,8);assert.equal(m.kicks,1);assert.ok(m.kickRejections>0);
 tick(m,80);assert.ok(m.grounded);assert.equal(m.kickRemaining,1);
});
test('ordinary obstacle and real blocked corner',()=>{
 let m=new MovementModel({colliders:[rect(2,5.5,.25,4,false)]});m.queueDash(180,0,0);tick(m,60);assert.equal(m.kicks,0);assert.ok(m.x<2-.125-.32+.001);
 m=new MovementModel({colliders:[rect(-1.8,5.5,.25,5,true),rect(0,3.7,5,.25,false)]});m.queueDash(-180,-180,0);tick(m,60);assert.equal(m.kicks,0);assert.ok(m.kickRejections>0);
});
test('segment travel budget and reset',()=>{const m=new MovementModel({colliders:[]});m.queueDash(180,0,0);tick(m,180);assert.ok(m.x<=DEFAULTS.maxDistance+.001);m.reset();assert.equal(m.x,0);assert.equal(m.dashes,0);assert.equal(m.charges,2);});
