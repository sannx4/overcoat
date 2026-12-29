import {useCallback,useEffect,useRef,useState} from 'react';
import {animate} from 'animejs';
import {ArrowDown,ArrowUpRight,ChevronRight,Hand,MousePointer2,RotateCcw,Crosshair,MoveUpRight,ShieldCheck,Check,Menu,X} from 'lucide-react';
import BlurText from './components/reactbits/BlurText.jsx';
import StatusBadge from './components/watermelon/StatusBadge.jsx';
import CommandButton from './components/kokonutui/CommandButton.tsx';
import Arena from './components/Arena.jsx';
import {TRACE,tracePoints} from './lib/visualTrace.mjs';
import TraceChart from './components/TraceChart.jsx';
import {GestureMachine,NONE} from './lib/gesture.mjs';
import {MovementModel} from './lib/movement.mjs';
import {FOCUS_PROFILES,ShotGate,aimDirection} from './lib/focus.mjs';
import {resolveRay} from './lib/raycast.mjs';

const DAYS=[['001','Repository & scene','Main scene, floor, light, documented setup'],['002','Portrait bootstrap','60 Hz physics, input map, autoload'],['003','Character capsule','Gravity, collision and floor contact'],['004','Camera rig','Independent yaw, pitch and view model root'],['005','Pointer recorder','Single pointer, timestamps and trace'],['006','Gesture state machine','Swipe, hold, aim, release and cancellation'],['007','Swipe dash','Camera-local impulse and travel cap'],['008','Vault arcs','Low leap and stable landing'],['009','Air redirects','Two charges and input cooldown'],['010','Wall kick','Solid collisions and one kick per flight'],['011','Camera comfort','Bank, FOV pulse and landing settle'],['012','Hold-to-aim','Focus and lower cancel zone'],['013','Aim sensitivity','Hand-independent angular motion'],['014','Scoped view','Two scope profiles, single camera'],['015','Shot command','Unique ID and cooldown'],['016','Raycast','Occlusion and visible impact']];
const INSTRUCTIONS={IDLE:'Swipe to vault. Swipe again midair to redirect.',TRACKING:'Keep moving past the dead zone.',DASH:'Stop your thumb without lifting to aim.',HOLD:'Hold detected.',AIM:'Drag to aim. Release to fire or slide down to cancel.',RELEASE:'Swipe again to redirect or launch another vault.',CANCEL:'Input canceled safely. Swipe to start again.'};
const STEPS=['TRACKING','DASH','HOLD','AIM','RELEASE'];
const fmt=(n)=>String(Math.round(n)).padStart(2,'0');
const reduce=()=>window.matchMedia('(prefers-reduced-motion: reduce)').matches;
function App(){
 const movement=useRef(null),machine=useRef(null),drillRef=useRef(null),arena=useRef(null),timers=useRef([]),simRef=useRef(false),pointerOwner=useRef(null),hero=useRef(null),gate=useRef(null),impactRef=useRef(null),profileRef=useRef(FOCUS_PROFILES[0]);
 if(!movement.current)movement.current=new MovementModel();
 if(!gate.current)gate.current=new ShotGate();
 if(!machine.current)machine.current=new GestureMachine({onState:next=>{if(next==='TRACKING')gate.current.begin();else if(next==='CANCEL')gate.current.cancel();else if(next==='RELEASE')gate.current.disarm();},onAction:a=>{
  const m=machine.current;
  if(a.type==='DASH')movement.current.queueDash(a.dx,a.dy,m.yaw,m.deadZone);
  else if(a.type==='AIM_ENTER')gate.current.arm();
  else if(a.type==='SHOT'&&m.state==='AIM'){const p=movement.current.snapshot();const cmd=gate.current.release(a.time,[p.x,p.y+.62,p.z],aimDirection(m.yaw,m.pitch),profileRef.current.id);if(cmd)impactRef.current=resolveRay(cmd);}
 }});
 const [motion,setMotion]=useState(()=>movement.current.snapshot());
 const [snapshot,setSnapshot]=useState(()=>machine.current.snapshot()),[hand,setHand]=useState('right'),[deadZone,setDeadZone]=useState(24),[holdMs,setHoldMs]=useState(200),[simulating,setSimulating]=useState(false),[menu,setMenu]=useState(false),[reduced,setReduced]=useState(()=>reduce()),[error,setError]=useState(''),[shot,setShot]=useState(()=>gate.current.snapshot()),[impact,setImpact]=useState(null),[profileIndex,setProfileIndex]=useState(0),[scopeSensitivity,setScopeSensitivity]=useState(.0018),[freeSensitivity,setFreeSensitivity]=useState(.0035);
 const sync=useCallback(()=>{setSnapshot(machine.current.snapshot());setShot(gate.current.snapshot());setImpact(impactRef.current);},[]);
 const cancel=useCallback(()=>{timers.current.forEach(clearTimeout);timers.current=[];drillRef.current=null;simRef.current=false;setSimulating(false);const m=machine.current;if(m.activeId!==NONE)m.cancel(m.activeId,performance.now());const id=pointerOwner.current;pointerOwner.current=null;if(id!==null&&arena.current?.hasPointerCapture(id))arena.current.releasePointerCapture(id);sync();},[sync]);
 const reset=useCallback(()=>{cancel();machine.current.reset();gate.current.reset();impactRef.current=null;movement.current.reset();setMotion(movement.current.snapshot());setError('');sync();},[cancel,sync]);
 useEffect(()=>{let last=0;const timer=setInterval(()=>{const m=machine.current;if(m.activeId!==NONE&&!simRef.current){let now=performance.now();if(m.advance(now)||now-last>=80){last=now;sync();}}},25);const onVisibility=()=>{if(document.hidden)cancel();};const esc=e=>{if(e.key==='Escape')cancel();else if(machine.current.activeId===NONE&&['i','j','k','l'].includes(e.key.toLowerCase())&&!['INPUT','SELECT','TEXTAREA','BUTTON'].includes(e.target?.tagName)){const v={i:[0,-18],j:[-18,0],k:[0,18],l:[18,0]}[e.key.toLowerCase()];machine.current.lookDelta(...v);sync();}};window.addEventListener('blur',cancel);window.addEventListener('keydown',esc);document.addEventListener('visibilitychange',onVisibility);const pref=window.matchMedia('(prefers-reduced-motion: reduce)');const onPref=e=>setReduced(e.matches);pref.addEventListener('change',onPref);return()=>{clearInterval(timer);timers.current.forEach(clearTimeout);window.removeEventListener('blur',cancel);window.removeEventListener('keydown',esc);document.removeEventListener('visibilitychange',onVisibility);pref.removeEventListener('change',onPref);};},[cancel,sync]);
 useEffect(()=>{if(reduced)return;const el=hero.current;if(!el)return;const anim=animate(el.querySelectorAll('[data-intro]'),{opacity:[0,1],y:[12,0],duration:550,delay:(_,i)=>i*70,ease:'outQuad'});return()=>{anim.cancel();};},[reduced]);
 // Fixed 60 Hz movement steps, separated from display refresh. Foreground only;
 // bound catch-up to prevent tab suspension from generating a burst of inputs.
 useEffect(()=>{let raf=0,last=performance.now(),acc=0;
   const frame=now=>{if(document.hidden){last=now;acc=0;raf=requestAnimationFrame(frame);return;}
     acc+=Math.min(.20,Math.max(0,(now-last)/1000));last=now;let dirty=false;
     while(acc>=1/60){const model=movement.current,drill=drillRef.current;
       if(drill){const i=drill.tick++;
         const dirs=drill.kind==='kick'?{0:[-180,0]}:{0:[180,0],8:[0,-180],16:[-180,0],24:[0,180]};
         if(dirs[i]){const [dx,dy]=dirs[i],m=machine.current,id=999,t=performance.now(),p=[270,400];m.press(id,p,t);m.move(id,[p[0]+dx,p[1]+dy],t+1);m.release(id,[p[0]+dx,p[1]+dy],t+2);sync();}
         if(i>=65){drillRef.current=null;simRef.current=false;setSimulating(false);}
       }
       if(model.pending||!model.grounded||Math.hypot(model.vx,model.vz)>0){model.step(1/60);dirty=true;}
       else if(model.kickTimer>0||model.cooldown>0){model.step(1/60);dirty=true;}
       acc-=1/60;
     }
     if(dirty)setMotion(movement.current.snapshot());raf=requestAnimationFrame(frame);
   };
   raf=requestAnimationFrame(frame);return()=>cancelAnimationFrame(raf);
 },[sync]);
 const runDrill=kind=>{if(machine.current.activeId!==NONE||simRef.current)return;reset();drillRef.current={kind,tick:0};simRef.current=true;setSimulating(true);};
 const bounds=()=>{const r=arena.current.getBoundingClientRect();return {r,scale:540/Math.max(1,r.width)};};
 const point=e=>{const {r,scale}=bounds();return [(e.clientX-r.left)*scale,(e.clientY-r.top)*scale];};
 const start=e=>{if(e.button!==0||simRef.current||machine.current.activeId!==NONE)return;const m=machine.current;const {r,scale}=bounds();m.cancelZoneY=r.height*scale*.90;const id=e.pointerId;if(m.press(id,point(e),performance.now())){pointerOwner.current=id;try{e.currentTarget.setPointerCapture(id);}catch{m.cancel(id,performance.now());pointerOwner.current=null;setError('Pointer capture failed. Start another swipe inside the arena.');}sync();}};
 const move=e=>{if(pointerOwner.current===e.pointerId&&machine.current.move(e.pointerId,point(e),performance.now())){if(machine.current.activeId===NONE){pointerOwner.current=null;if(e.currentTarget.hasPointerCapture(e.pointerId))e.currentTarget.releasePointerCapture(e.pointerId);}sync();}};
 const end=e=>{if(pointerOwner.current!==e.pointerId)return;machine.current.release(e.pointerId,point(e),performance.now());pointerOwner.current=null;if(e.currentTarget.hasPointerCapture(e.pointerId))e.currentTarget.releasePointerCapture(e.pointerId);sync();};
 const interrupted=e=>{if(pointerOwner.current===e.pointerId){machine.current.cancel(e.pointerId,performance.now());pointerOwner.current=null;sync();}};
 const simulate=(kind)=>{if(machine.current.activeId!==NONE||simRef.current)return;setError('');const {r,scale}=bounds();const h=r.height*scale;machine.current.cancelZoneY=h*.90;const origin=[hand==='right'?390:150,h*.77];const sign=hand==='right'?-1:1;
   const d=Math.max(deadZone+24,66),p=[origin[0]+sign*d*.72,origin[1]-d*.78],aim=[p[0]+sign*18,p[1]-15],base=performance.now(),id=999;
   const events=[['down',id,...origin,0],['move',id,...p,110]];
   if(kind==='quick')events.push(['up',id,...p,170]);
   else {events.push(['tick',0,0,0,110+holdMs],['move',id,...aim,160+holdMs]);events.push([kind==='cancel'?'cancel':'up',id,...aim,240+holdMs]);}
   simRef.current=true;setSimulating(true);for(const e of events){const run=()=>{const event=[...e];event[4]=base+e[4];machine.current.run(event);sync();if(e===events[events.length-1]){simRef.current=false;setSimulating(false);timers.current=[];}};if(e[4]===0)run();else timers.current.push(setTimeout(run,e[4]));}
 };
 const runRayDrill=kind=>{
   if(machine.current.activeId!==NONE||simRef.current)return;
   reset();const m=machine.current,p=movement.current;p.x=kind==='blocked'?2.7:0;setMotion(p.snapshot());
   const h=bounds().r.height*bounds().scale;m.cancelZoneY=h*.90;
   const origin=[270,h*.70],end=[270,h*.70-Math.max(deadZone+4,28)],base=performance.now(),id=998;
   const events=[['down',id,...origin,0],['move',id,...end,30],['tick',0,0,0,30+holdMs],['up',id,...end,Math.max(650,holdMs+70)]];
   simRef.current=true;setSimulating(true);
   for(const event of events){const run=()=>{const e=[...event];e[4]=base+e[4];m.run(e);sync();if(event===events.at(-1)){simRef.current=false;setSimulating(false);timers.current=[];}};if(event[4]===0)run();else timers.current.push(setTimeout(run,event[4]));}
 };
 const changeProfile=index=>{profileRef.current=FOCUS_PROFILES[index];setProfileIndex(index);};
 const applyThreshold=(zone,hold)=>{reset();machine.current.configure({deadZone:zone,holdMs:hold});setDeadZone(zone);setHoldMs(hold);};
 const {state,samples,actions,transitions,elapsed,activeId,yaw,pitch}=snapshot;
 const last=samples.at(-1),shotCount=shot.current?1:0,active=activeId!==NONE;
 const visibleTrace=tracePoints(samples);
 const trace=visibleTrace.map(s=>s.x+','+s.y).join(' ');
 const viewHeight=arena.current?Math.round(arena.current.clientHeight*540/Math.max(1,arena.current.clientWidth)):960;
 return <>
 <header className="header"><div className="header-inner"><a className="brand" href="#top"><img src="/mark.svg" alt="" width="34" height="34"/><span>OVERCOAT<span className="brand-sub">DEVELOPMENT STUDIO</span></span></a><button className="menu-toggle" aria-label={menu?'Close navigation':'Open navigation'} aria-expanded={menu} onClick={()=>setMenu(!menu)}>{menu?<X/>:<Menu/>}</button><nav className={menu?'nav open':'nav'} aria-label="Main navigation"><a href="#lab" onClick={()=>setMenu(false)}>Gesture lab</a><a href="#foundation" onClick={()=>setMenu(false)}>Foundation</a><a href="/legacy-demo.html" className="nav-demo">Legacy demo <ArrowUpRight size={15}/></a></nav><span className="version">BUILD 0.16.0</span></div></header>
 <main id="top" className="site-main">
   <section className="hero" ref={hero} aria-labelledby="hero-title">
     <div className="hero-copy">
       <p className="eyebrow" data-intro><span className="rule"/> THE PORTRAIT FPS <span className="muted">/</span> FOCUS 016</p>
       <h1 id="hero-title">{reduced?<span>One thumb.<br/>A different kind<br/><span className="accent">of duel.</span></span>:<><BlurText text="One thumb." delay={40} className="headline-line" trigger="load" stepDuration={.23} distance={12}/><BlurText text="A different kind" delay={50} className="headline-line middle" trigger="load" stepDuration={.23} distance={12}/><BlurText text="of duel." delay={60} className="headline-line accent" trigger="load" stepDuration={.23} distance={12}/></>}</h1>
       <p className="hero-description" data-intro>Swipe to vault. Redirect in midair. Kick off a wall. Focus and release. Test the movement and shooting foundations of an original, one-handed noir FPS.</p>
       <div className="hero-actions" data-intro><a className="button primary" href="#lab">Enter gesture lab <ArrowDown size={18}/></a><a className="button secondary" href="#foundation">View build <ChevronRight size={18}/></a></div>
       <div className="hero-stats" data-intro><div><strong>16</strong><span>Days implemented</span></div><div><strong>60 <small>Hz</small></strong><span>Native physics tick</span></div><div><strong>01</strong><span>Active pointer</span></div></div>
     </div>
     <div className="hero-art" aria-hidden="true"><div className="art-photo"/><div className="art-noise"/><div className="art-label"><span><i/> INDUSTRIAL QUARTER</span><span>ENVIRONMENT STUDY / 01</span></div></div>
   </section>
   <section id="lab" className="section">
      <div className="section-head"><div><p className="eyebrow"><span className="rule"/> INTERACTIVE BUILD</p><h2>Gesture lab</h2><p>Use your thumb or mouse to vault, redirect twice per flight and kick off designated walls. Hold to focus and release one practice shot. No damage system yet.</p></div><div className="hand-control" role="group" aria-label="Preferred hand"><Hand size={18}/><button onClick={()=>{machine.current.hand='left';setHand('left');}} aria-pressed={hand==='left'}>Left</button><button onClick={()=>{machine.current.hand='right';setHand('right');}} aria-pressed={hand==='right'}>Right</button></div></div>
      <div className="lab-grid">
        <div className="arena-panel">
          <div className="panel-header"><div className="panel-title"><span className="live-dot"/> <span>ARENA / INPUT VIEW</span></div><StatusBadge state={state}/></div>
          <div className={'gesture-stage '+hand} ref={arena} onPointerDown={start} onPointerMove={move} onPointerUp={end} onPointerCancel={interrupted} onLostPointerCapture={interrupted} onContextMenu={e=>e.preventDefault()} data-testid="arena" role="region" aria-label="Swipe movement arena. Swipe to vault; swipe again midair to redirect; pause after a swipe to aim; release to fire a practice ray; drag to lower zone to cancel.">
            <Arena yaw={yaw} pitch={pitch} position={motion} aiming={state==="AIM"} reduced={reduced} profile={FOCUS_PROFILES[profileIndex]} impact={impact}/>
            <div className="stage-shade"/>
            <div className="stage-top"><span>THE FOUNDRY</span><span><MousePointer2 size={13}/> {motion.grounded?"GROUND":"AIR"}</span></div>
            {state==="AIM"&&FOCUS_PROFILES[profileIndex].mask&&<div className="scope-mask" data-testid="scope-mask"/>}
            <div className={state==="AIM"?"crosshair focused":"crosshair"}><span/><span/><i/></div>
            {state!=='AIM'&&<div className={'thumb-guide '+hand} aria-hidden="true"><MoveUpRight size={30}/><span>SWIPE</span></div>}
            {visibleTrace.length>0&&state!=="AIM"&&<svg className="trace-overlay" viewBox={'0 0 540 '+viewHeight} preserveAspectRatio="none" aria-hidden="true">{visibleTrace.length>1&&<><polyline points={trace} fill="none" stroke={TRACE.dark} strokeWidth={TRACE.outer} strokeLinecap="round" strokeLinejoin="round" vectorEffect="non-scaling-stroke"/><polyline points={trace} fill="none" stroke={TRACE.light} strokeWidth={TRACE.inner} strokeLinecap="round" strokeLinejoin="round" vectorEffect="non-scaling-stroke"/><circle cx={visibleTrace[0].x} cy={visibleTrace[0].y} r={TRACE.startRadius} fill={TRACE.light} stroke={TRACE.dark} strokeWidth="1.5" vectorEffect="non-scaling-stroke"/></>}<circle cx={visibleTrace.at(-1).x} cy={visibleTrace.at(-1).y} r={TRACE.endRadius} fill={TRACE.light} stroke={TRACE.dark} strokeWidth="1.5" vectorEffect="non-scaling-stroke"/></svg>}
            {state==="AIM"?<div className="cancel-zone" data-testid="cancel-zone">SLIDE DOWN TO CANCEL</div>:<div className="stage-message"><Crosshair size={18}/><span>{INSTRUCTIONS[state]}</span></div>}
          </div>
          <div className="control-row"><div className="control-prompt"><span>TRY A GESTURE</span><small>Runs the same state machine.</small></div><div className="simulation-buttons"><button disabled={active||simulating} onClick={()=>simulate('quick')}>Quick swipe</button><button disabled={active||simulating} onClick={()=>simulate('aim')}>Hold & aim</button><button disabled={active||simulating} onClick={()=>simulate('cancel')}>Cancel test</button><button className="drill-button" disabled={active||simulating} onClick={()=>runDrill('redirect')}>Redirect drill</button><button className="drill-button" disabled={active||simulating} onClick={()=>runDrill('kick')}>Wall kick drill</button><button className="drill-button" disabled={active||simulating} onClick={()=>runRayDrill("clear")}>Clear ray</button><button className="drill-button" disabled={active||simulating} onClick={()=>runRayDrill("blocked")}>Blocked ray</button></div></div>
          {error&&<p className="error" role="alert">{error}</p>}
        </div>
        <aside className="diagnostics">
          <div className="panel movement-panel">
            <div className="panel-header"><div className="panel-title"><span className="live-dot"/> MOVEMENT</div><span className={'move-status '+(motion.grounded?'':'air')}>{motion.grounded?'GROUNDED':'AIRBORNE'}</span></div>
            <div className="charge-row"><div><span>Air redirects</span><div className="charge-pips" aria-label={motion.charges+' redirects remaining'}>{Array.from({length:motion.maxCharges},(_,i)=><i key={i} className={i<motion.charges?'filled':''}/>)}</div><strong data-testid="charges">{motion.charges}/{motion.maxCharges}</strong></div><div><span>Wall kick</span><div className="charge-pips"><i className={motion.kickRemaining?'filled':''}/></div><strong data-testid="kick-charge">{motion.kickRemaining}/1</strong></div></div>
            <div className="metrics"><div><span>Horizontal speed</span><strong data-testid="speed">{motion.speed.toFixed(1)}<small> m/s</small></strong></div><div><span>Altitude</span><strong>{Math.max(0,motion.y-.86).toFixed(2)}<small> m</small></strong></div><div><span>Redirects total</span><strong data-testid="redirects-total">{fmt(motion.redirects)}</strong></div><div><span>Wall kicks total</span><strong data-testid="kicks-total">{fmt(motion.kicks)}</strong></div></div>
            <div className="move-meta"><span>Travel remaining</span><strong>{motion.budget.toFixed(2)} m</strong><span>Last movement</span><strong data-testid="last-movement">{motion.event.replaceAll('_',' ')}</strong><span>Rejected redirects</span><strong data-testid="rejected-redirects">{motion.rejections}</strong></div>
            <p className="movement-tip">Practice: swipe left into the brass wall. Reset restores the start position.</p>
          </div>
          <div className="panel telemetry"><div className="panel-header"><div className="panel-title">LIVE TELEMETRY</div><CommandButton className="reset-command" shortcut="r" onClick={reset}><RotateCcw size={15}/> Reset</CommandButton></div>
            <div className="metrics"><div><span>Displacement</span><strong data-testid="distance">{last?fmt(last.distance):'00'}<small> px</small></strong></div><div><span>Elapsed</span><strong>{fmt(elapsed)}<small> ms</small></strong></div><div><span>Gesture shots</span><strong data-testid="shots">{fmt(shotCount)}</strong></div><div><span>Pointer owner</span><strong>{active?String(activeId):'—'}</strong></div></div>
            <div className="move-meta"><span>Accepted shots</span><strong data-testid="accepted-shots">{shot.accepted}</strong><span>Shot command</span><strong data-testid="shot-status">{shot.status}</strong><span>Last shot ID</span><strong data-testid="shot-id">{shot.current?"#"+shot.current.id:"—"}</strong><span>Impact</span><strong data-testid="impact">{impact?impact.kind:"—"}</strong><span>Distance</span><strong>{impact?impact.distance.toFixed(1)+" m":"—"}</strong></div><div className="chart-wrap"><div className="chart-title">Distance over time <span>{samples.length} samples</span></div><TraceChart samples={samples}/>{!samples.length&&<span className="chart-empty">Swipe to record a trace</span>}</div>
          </div>
        </aside>
        <div className="lab-detail">
          <div className="panel flow-panel"><div className="panel-header"><div className="panel-title">GESTURE STATE</div><span className="text-muted">LIVE</span></div><div className="state-flow">{STEPS.map((step,i)=><div key={step} className={'flow-step '+(transitions.includes(step)?'visited ':'')+(state===step?'current':'')}><i>{transitions.includes(step)?<Check size={15}/>:i+1}</i><span>{step==='DASH'?'Dash':step[0]+step.slice(1).toLowerCase()}</span>{state===step?<span className="flow-indicator"/>:null}</div>)}{state==='CANCEL'&&<div className="cancel-notice">Canceled — no shot intent sent.</div>}</div>
          <div className="event-log" aria-live="polite"><span>LAST INTENT</span><strong data-testid="last-intent">{actions.at(-1)?.type.replaceAll('_',' ')||'Waiting for input'}</strong></div></div>
          <div className="panel thresholds"><div className="panel-header"><div className="panel-title">INPUT TUNING</div></div><label htmlFor="deadzone">Swipe dead zone <strong>{deadZone} px</strong></label><input id="deadzone" type="range" min="8" max="60" step="2" value={deadZone} disabled={active||simulating} onChange={e=>applyThreshold(+e.target.value,holdMs)}/><label htmlFor="hold">Aim hold <strong>{holdMs} ms</strong></label><input id="hold" type="range" min="100" max="500" step="25" value={holdMs} disabled={active||simulating} onChange={e=>applyThreshold(deadZone,+e.target.value)}/><label htmlFor="scope-sensitivity">Scoped sensitivity <strong>{scopeSensitivity.toFixed(4)}</strong></label><input id="scope-sensitivity" type="range" min=".0005" max=".006" step=".0001" value={scopeSensitivity} disabled={active||simulating} onChange={e=>{machine.current.scopedSensitivity=+e.target.value;setScopeSensitivity(+e.target.value);}}/>
            <label htmlFor="free-sensitivity">Free look sensitivity <strong>{freeSensitivity.toFixed(4)}</strong></label><input id="free-sensitivity" type="range" min=".0005" max=".008" step=".0001" value={freeSensitivity} disabled={active||simulating} onChange={e=>{machine.current.unscopedSensitivity=+e.target.value;setFreeSensitivity(+e.target.value);}}/>
            <details className="framing-readout"><summary>Camera framing diagnostics</summary><div className="move-meta"><span>Collision model</span><strong>Axis-aligned</strong><span>View yaw</span><strong>{(yaw*180/Math.PI).toFixed(1)}°</strong><span>View pitch</span><strong>{(pitch*180/Math.PI).toFixed(1)}°</strong></div></details><div className="focus-options"><label htmlFor="focus-profile">Sight profile</label><select id="focus-profile" disabled={active||simulating} value={profileIndex} onChange={e=>changeProfile(+e.target.value)}>{FOCUS_PROFILES.map((p,i)=><option value={i} key={p.id}>{p.label} · {p.fov}°</option>)}</select><button type="button" className="motion-toggle" aria-pressed={reduced} onClick={()=>setReduced(v=>!v)}>Reduced motion: {reduced?"On":"Off"}</button></div>
            <p>Defaults: 24 px / 200 ms. Inputs use a 540 px virtual width. I/J/K/L debug look. Sight profiles are presentation presets.</p></div>
        </div>
      </div>
   </section>
   <section id="foundation" className="section foundation">
      <div className="section-head"><div><p className="eyebrow"><span className="rule"/> DEVELOPMENT PROGRESS</p><h2>Foundation, days <span className="no-wrap">001–016</span></h2><p>Sixteen native checkpoints and a browser practice lab. Damage and multiplayer come later.</p></div><div className="verified"><ShieldCheck size={20}/> 16 checkpoints</div></div>
      <div className="days-grid">{DAYS.map(([n,title,desc])=><article className="day-card" key={n}><div className="day-number">DAY {n}<Check size={17}/></div><h3>{title}</h3><p>{desc}</p></article>)}</div>
      <div className="legacy-banner"><div><h3>Explore the earlier reels prototype</h3><p>Legacy browser experiment. Separate from the current Godot foundation.</p></div><a className="button secondary" href="/legacy-demo.html">Open demo <ArrowUpRight size={16}/></a></div>
   </section>
 </main>
 <footer><div><a className="brand footer-brand" href="#top"><img src="/mark.svg" width="30" height="30" alt=""/> OVERCOAT</a><span>Native movement / browser lab</span></div><span>v0.16.0 · Local development build</span></footer>
 </>;
}
export default App;
