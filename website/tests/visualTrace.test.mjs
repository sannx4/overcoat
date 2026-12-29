import test from 'node:test';
import assert from 'node:assert/strict';
import {TRACE,tracePoints} from '../src/lib/visualTrace.mjs';
const luminance=hex=>{const components=hex.slice(1).match(/../g).map(c=>parseInt(c,16)/255).map(c=>c<=.04045?c/12.92:((c+.055)/1.055)**2.4);return components[0]*.2126+components[1]*.7152+components[2]*.0722;};
test('visual trace rejects invalid samples, removes duplicates and retains endpoints',()=>{
  const samples=[{x:0,y:0},{x:0,y:0},{x:NaN,y:2},null,{x:33,y:75}];
  assert.deepEqual(tracePoints(samples),[{x:0,y:0},{x:33,y:75}]);assert.equal(samples.length,5);assert.deepEqual(tracePoints([]),[]);
});
test('thin dual stroke has high internal luminance contrast on dark and bright surfaces',()=>{
  assert.ok(TRACE.inner<TRACE.outer);assert.ok((luminance(TRACE.light)+.05)/(luminance(TRACE.dark)+.05)>7);
  assert.ok((luminance(TRACE.light)+.05)/(luminance('#151b18')+.05)>7);
  assert.ok((luminance('#e5e1cf')+.05)/(luminance(TRACE.dark)+.05)>7);
});
