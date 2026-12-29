// Presentation-only: preserves actual input samples and discards invalid/duplicate points.
export const TRACE = Object.freeze({dark:'#101713',light:'#f4dfb0',outer:4.5,inner:2,startRadius:3.5,endRadius:4.5});
export function tracePoints(samples) {
  const result=[];
  for(const sample of samples) {
    if(!Number.isFinite(sample?.x)||!Number.isFinite(sample?.y)) continue;
    const last=result.at(-1);
    if(!last||last.x!==sample.x||last.y!==sample.y) result.push({x:sample.x,y:sample.y});
  }
  return result;
}
