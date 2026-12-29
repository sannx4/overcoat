import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {GestureMachine,NONE} from '../src/lib/gesture.mjs';
const fixtures=JSON.parse(readFileSync(new URL('../../game/tests/fixtures/gestures.json',import.meta.url)));
for(const fixture of fixtures)test(fixture.name,()=>{const m=new GestureMachine();m.cancelZoneY=fixture.cancel_zone_y??Infinity;for(const e of fixture.events)m.run(e);assert.deepEqual(m.actions.map(a=>a.type),fixture.expect);assert.equal(m.state,fixture.state);assert.equal(m.activeId,NONE);});
test('custom thresholds apply and aim is a clamped view update',()=>{const m=new GestureMachine({deadZone:40,holdMs:100});m.press(1,[0,0],0);m.move(1,[30,0],10);assert.equal(m.state,'TRACKING');m.move(1,[40,0],20);m.advance(119);assert.equal(m.state,'DASH');m.advance(120);assert.equal(m.state,'AIM');m.move(1,[90000,-90000],121);assert.equal(m.pitch,80*Math.PI/180);assert.ok(Math.abs(m.yaw)<=Math.PI);m.cancel(1,122);assert.ok(!m.actions.some(a=>a.type==='SHOT'));});
test('bounded trace and no secondary ownership',()=>{const m=new GestureMachine();m.press(1,[0,0],0);for(let i=0;i<400;i++)m.move(1,[i,i],i);assert.equal(m.samples.length,256);assert.equal(m.press(2,[0,0],401),false);assert.equal(m.activeId,1);});
test('handedness does not reverse angular movement and scope has its own sensitivity',()=>{
 const angles=[];
 for(const hand of ['left','right']){
  const m=new GestureMachine();m.hand=hand;m.unscopedSensitivity=.004;m.scopedSensitivity=.002;
  m.lookDelta(100,-50);assert.ok(Math.abs(m.yaw+.4)<1e-8);assert.ok(Math.abs(m.pitch-.2)<1e-8);
  m.reset();m.press(1,[100,100],0);m.move(1,[140,100],10);m.advance(210);m.move(1,[240,50],220);
  angles.push([m.yaw,m.pitch]);m.move(1,[9000,-9000],230);assert.equal(m.pitch,80*Math.PI/180);
  m.move(1,[8700,-8970],240);assert.ok(m.pitch<80*Math.PI/180);
 }
 assert.deepEqual(angles[0],angles[1]);assert.ok(Math.abs(angles[0][0]+.2)<1e-8);assert.ok(Math.abs(angles[0][1]-.1)<1e-8);
});
