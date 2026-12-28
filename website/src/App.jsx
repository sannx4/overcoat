import {useCallback,useEffect,useRef,useState} from 'react';
import {animate} from 'animejs';
import {ArrowDown,ArrowUpRight,ChevronRight,Hand,MousePointer2,RotateCcw,Crosshair,MoveUpRight,ShieldCheck,Check,Menu,X} from 'lucide-react';
import BlurText from './components/reactbits/BlurText.jsx';
import StatusBadge from './components/watermelon/StatusBadge.jsx';
import CommandButton from './components/kokonutui/CommandButton.tsx';
import Arena from './components/Arena.jsx';
import TraceChart from './components/TraceChart.jsx';
import {GestureMachine,NONE} from './lib/gesture.mjs';

const DAYS=[['001','Repository & scene','Main scene, floor, light, documented setup'],['002','Portrait bootstrap','60 Hz physics, input map, autoload'],['003','Character capsule','Gravity, collision and floor contact'],['004','Camera rig','Independent yaw, pitch and view model root'],['005','Pointer recorder','Single pointer, timestamps and trace'],['006','Gesture state machine','Swipe, hold, aim, release and cancellation']];
const INSTRUCTIONS={IDLE:'Swipe anywhere in the arena.',TRACKING:'Keep moving past the dead zone.',DASH:'Stop your thumb without lifting to aim.',HOLD:'Hold detected.',AIM:'Drag to aim. Lift to send a shot intent.',RELEASE:'Gesture released. Swipe again to retry.',CANCEL:'Input canceled safely. Swipe to start again.'};
const STEPS=['TRACKING','DASH','HOLD','AIM','RELEASE'];
const fmt=(n)=>String(Math.round(n)).padStart(2,'0');
const reduce=()=>window.matchMedia('(prefers-reduced-motion: reduce)').matches;
function App(){
 const machine=useRef(new GestureMachine()),arena=useRef(null),timers=useRef([]),simRef=useRef(false),pointerOwner=useRef(null),hero=useRef(null);
 const [snapshot,setSnapshot]=useState(()=>machine.current.snapshot()),[hand,setHand]=useState('right'),[deadZone,setDeadZone]=useState(24),[holdMs,setHoldMs]=useState(200),[simulating,setSimulating]=useState(false),[menu,setMenu]=useState(false),[reduced,setReduced]=useState(()=>reduce()),[error,setError]=useState('');
 const sync=useCallback(()=>setSnapshot(machine.current.snapshot()),[]);
 const cancel=useCallback(()=>{timers.current.forEach(clearTimeout);timers.current=[];simRef.current=false;setSimulating(false);const m=machine.current;if(m.activeId!==NONE)m.cancel(m.activeId,performance.now());const id=pointerOwner.current;pointerOwner.current=null;if(id!==null&&arena.current?.hasPointerCapture(id))arena.current.releasePointerCapture(id);sync();},[sync]);
 const reset=useCallback(()=>{cancel();machine.current.reset();setError('');sync();},[cancel,sync]);
 useEffect(()=>{let last=0;const timer=setInterval(()=>{const m=machine.current;if(m.activeId!==NONE&&!simRef.current){let now=performance.now();if(m.advance(now)||now-last>=80){last=now;sync();}}},25);const onVisibility=()=>{if(document.hidden)cancel();};const esc=e=>{if(e.key==='Escape')cancel();};window.addEventListener('blur',cancel);window.addEventListener('keydown',esc);document.addEventListener('visibilitychange',onVisibility);const pref=window.matchMedia('(prefers-reduced-motion: reduce)');const onPref=e=>setReduced(e.matches);pref.addEventListener('change',onPref);return()=>{clearInterval(timer);timers.current.forEach(clearTimeout);window.removeEventListener('blur',cancel);window.removeEventListener('keydown',esc);document.removeEventListener('visibilitychange',onVisibility);pref.removeEventListener('change',onPref);};},[cancel,sync]);
 useEffect(()=>{if(reduced)return;const el=hero.current;if(!el)return;const anim=animate(el.querySelectorAll('[data-intro]'),{opacity:[0,1],y:[12,0],duration:550,delay:(_,i)=>i*70,ease:'outQuad'});return()=>{anim.cancel();};},[reduced]);
 const bounds=()=>{const r=arena.current.getBoundingClientRect();return {r,scale:540/Math.max(1,r.width)};};
 const point=e=>{const {r,scale}=bounds();return [(e.clientX-r.left)*scale,(e.clientY-r.top)*scale];};
 const start=e=>{if(e.button!==0||simRef.current||machine.current.activeId!==NONE)return;const m=machine.current;const id=e.pointerId;if(m.press(id,point(e),performance.now())){pointerOwner.current=id;try{e.currentTarget.setPointerCapture(id);}catch{m.cancel(id,performance.now());pointerOwner.current=null;setError('Pointer capture failed. Start another swipe inside the arena.');}sync();}};
 const move=e=>{if(pointerOwner.current===e.pointerId&&machine.current.move(e.pointerId,point(e),performance.now()))sync();};
 const end=e=>{if(pointerOwner.current!==e.pointerId)return;machine.current.release(e.pointerId,point(e),performance.now());pointerOwner.current=null;if(e.currentTarget.hasPointerCapture(e.pointerId))e.currentTarget.releasePointerCapture(e.pointerId);sync();};
 const interrupted=e=>{if(pointerOwner.current===e.pointerId){machine.current.cancel(e.pointerId,performance.now());pointerOwner.current=null;sync();}};
 const simulate=(kind)=>{if(machine.current.activeId!==NONE||simRef.current)return;setError('');const {r,scale}=bounds();const h=r.height*scale;const origin=[hand==='right'?390:150,h*.77];const sign=hand==='right'?-1:1;
   const d=Math.max(deadZone+24,66),p=[origin[0]+sign*d*.72,origin[1]-d*.78],aim=[p[0]+sign*18,p[1]-15],base=performance.now(),id=999;
   const events=[['down',id,...origin,0],['move',id,...p,110]];
   if(kind==='quick')events.push(['up',id,...p,170]);
   else {events.push(['tick',0,0,0,110+holdMs],['move',id,...aim,160+holdMs]);events.push([kind==='cancel'?'cancel':'up',id,...aim,240+holdMs]);}
   simRef.current=true;setSimulating(true);for(const e of events){const run=()=>{const event=[...e];event[4]=base+e[4];machine.current.run(event);sync();if(e===events[events.length-1]){simRef.current=false;setSimulating(false);timers.current=[];}};if(e[4]===0)run();else timers.current.push(setTimeout(run,e[4]));}
 };
 const applyThreshold=(zone,hold)=>{reset();machine.current.configure({deadZone:zone,holdMs:hold});setDeadZone(zone);setHoldMs(hold);};
 const {state,samples,actions,transitions,elapsed,activeId,yaw,pitch}=snapshot;
 const last=samples.at(-1),shotCount=actions.filter(a=>a.type==='SHOT').length,active=activeId!==NONE;
 const trace= samples.map(s=>s.x+','+s.y).join(' ');
 const viewHeight=arena.current?Math.round(arena.current.clientHeight*540/Math.max(1,arena.current.clientWidth)):960;
 return <>
 <header className="header"><div className="header-inner"><a className="brand" href="#top"><img src="/mark.svg" alt="" width="34" height="34"/><span>OVERCOAT<span className="brand-sub">DEVELOPMENT STUDIO</span></span></a><button className="menu-toggle" aria-label={menu?'Close navigation':'Open navigation'} aria-expanded={menu} onClick={()=>setMenu(!menu)}>{menu?<X/>:<Menu/>}</button><nav className={menu?'nav open':'nav'} aria-label="Main navigation"><a href="#lab" onClick={()=>setMenu(false)}>Gesture lab</a><a href="#foundation" onClick={()=>setMenu(false)}>Foundation</a><a href="/legacy-demo.html" className="nav-demo">Legacy demo <ArrowUpRight size={15}/></a></nav><span className="version">BUILD 0.6.0</span></div></header>
 <main id="top" className="site-main">
   <section className="hero" ref={hero} aria-labelledby="hero-title">
     <div className="hero-copy">
       <p className="eyebrow" data-intro><span className="rule"/> THE PORTRAIT FPS <span className="muted">/</span> FOUNDATION 006</p>
       <h1 id="hero-title">{reduced?<span>One thumb.<br/>A different kind<br/><span className="accent">of duel.</span></span>:<><BlurText text="One thumb." delay={40} className="headline-line" trigger="load" stepDuration={.23} distance={12}/><BlurText text="A different kind" delay={50} className="headline-line middle" trigger="load" stepDuration={.23} distance={12}/><BlurText text="of duel." delay={60} className="headline-line accent" trigger="load" stepDuration={.23} distance={12}/></>}</h1>
       <p className="hero-description" data-intro>Swipe to move. Hold to aim. Release to strike. Test the input foundation of an original, one-handed noir FPS.</p>
       <div className="hero-actions" data-intro><a className="button primary" href="#lab">Enter gesture lab <ArrowDown size={18}/></a><a className="button secondary" href="#foundation">View build <ChevronRight size={18}/></a></div>
       <div className="hero-stats" data-intro><div><strong>06</strong><span>Days implemented</span></div><div><strong>60 <small>Hz</small></strong><span>Native physics tick</span></div><div><strong>01</strong><span>Active pointer</span></div></div>
     </div>
     <div className="hero-art" aria-hidden="true"><div className="art-photo"/><div className="art-noise"/><div className="art-label"><span><i/> INDUSTRIAL QUARTER</span><span>ENVIRONMENT STUDY / 01</span></div></div>
   </section>
   <section id="lab" className="section">
      <div className="section-head"><div><p className="eyebrow"><span className="rule"/> INTERACTIVE BUILD</p><h2>Gesture lab</h2><p>Use your thumb or mouse. This is an input sandbox; dash and shot are intents, not combat.</p></div><div className="hand-control" role="group" aria-label="Preferred hand"><Hand size={18}/><button onClick={()=>{setHand('left');}} aria-pressed={hand==='left'}>Left</button><button onClick={()=>{setHand('right');}} aria-pressed={hand==='right'}>Right</button></div></div>
      <div className="lab-grid">
        <div className="arena-panel">
          <div className="panel-header"><div className="panel-title"><span className="live-dot"/> <span>ARENA / INPUT VIEW</span></div><StatusBadge state={state}/></div>
          <div className={'gesture-stage '+hand} ref={arena} onPointerDown={start} onPointerMove={move} onPointerUp={end} onPointerCancel={interrupted} onLostPointerCapture={interrupted} onContextMenu={e=>e.preventDefault()} data-testid="arena" role="region" aria-label="Swipe input arena. Quick swipe then release for dash intent; pause after swipe to aim; lift to send shot intent.">
            <Arena yaw={yaw} pitch={pitch}/>
            <div className="stage-shade"/>
            <div className="stage-top"><span>THE FOUNDRY</span><span><MousePointer2 size={13}/> 01</span></div>
            <div className="crosshair"><span/><span/><i/></div>
            <div className={'thumb-guide '+hand} aria-hidden="true"><MoveUpRight size={30}/><span>SWIPE</span></div>
            {samples.length>0&&<svg className="trace-overlay" viewBox={'0 0 540 '+viewHeight} preserveAspectRatio="none" aria-hidden="true"><polyline points={trace} fill="none" stroke="#e8c087" strokeWidth="4" strokeLinecap="round" strokeLinejoin="round"/><circle cx={samples[0].x} cy={samples[0].y} r="7" fill="#e6e2ce"/><circle cx={last.x} cy={last.y} r="9" fill="#d5ae70" stroke="#111511" strokeWidth="2"/></svg>}
            <div className="stage-message"><Crosshair size={18}/><span>{INSTRUCTIONS[state]}</span></div>
          </div>
          <div className="control-row"><div className="control-prompt"><span>TRY A GESTURE</span><small>Runs the same state machine.</small></div><div className="simulation-buttons"><button disabled={active||simulating} onClick={()=>simulate('quick')}>Quick swipe</button><button disabled={active||simulating} onClick={()=>simulate('aim')}>Hold & aim</button><button disabled={active||simulating} onClick={()=>simulate('cancel')}>Cancel test</button></div></div>
          {error&&<p className="error" role="alert">{error}</p>}
        </div>
        <aside className="diagnostics">
          <div className="panel telemetry"><div className="panel-header"><div className="panel-title">LIVE TELEMETRY</div><CommandButton className="reset-command" shortcut="r" onClick={reset}><RotateCcw size={15}/> Reset</CommandButton></div>
            <div className="metrics"><div><span>Displacement</span><strong data-testid="distance">{last?fmt(last.distance):'00'}<small> px</small></strong></div><div><span>Elapsed</span><strong>{fmt(elapsed)}<small> ms</small></strong></div><div><span>Shot intents</span><strong data-testid="shots">{fmt(shotCount)}</strong></div><div><span>Pointer owner</span><strong>{active?String(activeId):'—'}</strong></div></div>
            <div className="chart-wrap"><div className="chart-title">Distance over time <span>{samples.length} samples</span></div><TraceChart samples={samples}/>{!samples.length&&<span className="chart-empty">Swipe to record a trace</span>}</div>
          </div>
          <div className="panel flow-panel"><div className="panel-header"><div className="panel-title">GESTURE STATE</div><span className="text-muted">LIVE</span></div><div className="state-flow">{STEPS.map((step,i)=><div key={step} className={'flow-step '+(transitions.includes(step)?'visited ':'')+(state===step?'current':'')}><i>{transitions.includes(step)?<Check size={15}/>:i+1}</i><span>{step==='DASH'?'Dash intent':step[0]+step.slice(1).toLowerCase()}</span>{state===step?<span className="flow-indicator"/>:null}</div>)}{state==='CANCEL'&&<div className="cancel-notice">Canceled — no shot intent sent.</div>}</div>
          <div className="event-log" aria-live="polite"><span>LAST INTENT</span><strong data-testid="last-intent">{actions.at(-1)?.type.replaceAll('_',' ')||'Waiting for input'}</strong></div></div>
          <div className="panel thresholds"><div className="panel-header"><div className="panel-title">INPUT TUNING</div></div><label htmlFor="deadzone">Swipe dead zone <strong>{deadZone} px</strong></label><input id="deadzone" type="range" min="8" max="60" step="2" value={deadZone} disabled={active||simulating} onChange={e=>applyThreshold(+e.target.value,holdMs)}/><label htmlFor="hold">Aim hold <strong>{holdMs} ms</strong></label><input id="hold" type="range" min="100" max="500" step="25" value={holdMs} disabled={active||simulating} onChange={e=>applyThreshold(deadZone,+e.target.value)}/><p>Defaults: 24 px / 200 ms. Inputs are scaled to a 540 px virtual width.</p></div>
        </aside>
      </div>
   </section>
   <section id="foundation" className="section foundation">
      <div className="section-head"><div><p className="eyebrow"><span className="rule"/> DEVELOPMENT PROGRESS</p><h2>Foundation, days <span className="no-wrap">001–006</span></h2><p>Six native checkpoints and a browser gesture lab. The next build adds movement physics.</p></div><div className="verified"><ShieldCheck size={20}/> 6 checkpoints</div></div>
      <div className="days-grid">{DAYS.map(([n,title,desc])=><article className="day-card" key={n}><div className="day-number">DAY {n}<Check size={17}/></div><h3>{title}</h3><p>{desc}</p></article>)}</div>
      <div className="legacy-banner"><div><h3>Explore the earlier reels prototype</h3><p>Legacy browser experiment. Separate from the six-day Godot foundation.</p></div><a className="button secondary" href="/legacy-demo.html">Open demo <ArrowUpRight size={16}/></a></div>
   </section>
 </main>
 <footer><div><a className="brand footer-brand" href="#top"><img src="/mark.svg" width="30" height="30" alt=""/> OVERCOAT</a><span>Native foundation / browser lab</span></div><span>v0.6.0 · Local development build</span></footer>
 </>;
}
export default App;
