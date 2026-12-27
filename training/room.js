'use strict';
/* THE PRACTICE ROOM: plain floor, a dummy to hit, slow motion and controls. None of this goes into the main game. */
const $=s=>document.querySelector(s);
const ROOM=1600,HOME=800;

/* The Captain's code asks for these. Here they are fixed or switched off: no levels, powers, armour or weapon traits. */
let save={weapon:0,armorItem:0,outfit:0,armor:0,level:1,gloves:0,muted:false,showArmor:false,bodyStyle:'classic',weaponUp:{},routePieces:{}};
const str=()=>1,defMul=()=>1,DIF=()=>({dmg:1}),persist=()=>{};
const none=()=>{},armorHit=()=>false,blessLift=()=>0,tsMinion=()=>1,availPowers=()=>[],castPose=()=>POSE.guard;
const bossHit=none,applyBurn=none,weaponContact=none,heavyTrait=none,shockEnemies=none,shockwave=none,sendBladeEcho=none,
 tickLightning=none,tickBlessCast=none,castPower=none,updatePowBtn=none,toast=none;
const sub=(t,d=3)=>{G.sub=t;G.subT=d};
const foes=()=>G.enemies;
CFG.enemies.dummy={reach:0,scale:1};

/* ---------- canvas ---------- */
const cv=$('#game'),ctx=cv.getContext('2d');
let W=640,H=360,SC=1,DPR=1;const GROUND=300;
function resize(){const vw=innerWidth,vh=innerHeight;W=Math.round(clamp(H*vw/vh,480,800));SC=Math.min(vw/W,vh/H);DPR=Math.min(2.5,devicePixelRatio||1);
 cv.style.width=Math.floor(W*SC)+'px';cv.style.height=Math.floor(H*SC)+'px';cv.width=Math.floor(W*SC*DPR);cv.height=Math.floor(H*SC*DPR)}
addEventListener('resize',()=>{resize();stickHome()});resize();

/* ---------- controls: same feel as the main game ---------- */
const pressed=new Set(),held={left:false,right:false,up:false,jumpH:false};
const stick={id:null,ox:0,oy:0,x:0,y:0,up:false};
const press=a=>pressed.add(a),take=a=>pressed.delete(a);
const KMAP={ArrowLeft:'left',KeyA:'left',ArrowRight:'right',KeyD:'right',ArrowUp:'up',KeyW:'up',Space:'up',KeyJ:'punch',KeyZ:'punch',KeyK:'kick',KeyX:'kick',KeyL:'dodge',KeyC:'dodge',ShiftLeft:'dodge',ShiftRight:'dodge'};
function wake(){initAudio();if(rainGain)rainGain.gain.value=0}
addEventListener('keydown',e=>{const a=KMAP[e.code];if(!a||e.target.tagName==='SELECT'||e.metaKey||e.ctrlKey)return;
 e.preventDefault();wake();if(e.repeat)return;
 if(a in held){held[a]=true;if(a==='up')press('jump')}else press(a)});
addEventListener('keyup',e=>{const a=KMAP[e.code];if(a in held)held[a]=false});
function letGo(){for(const k in held)held[k]=false;stick.id=null;stick.x=stick.y=0;stick.up=false;pressed.clear();stickHome()}
addEventListener('blur',letGo);
function inX(){let x=(held.right?1:0)-(held.left?1:0);if(stick.id!==null&&Math.abs(stick.x)>.18)x=stick.x;return clamp(x,-1,1)}
function jumpHeld(){return held.up||held.jumpH||stick.up}
const isTouch='ontouchstart' in window||matchMedia('(pointer:coarse)').matches;
const sz=$('#stickZone'),sb=$('#stickBase'),sk=$('#stickKnob');
function placeStick(x,y){sb.style.left=x+'px';sb.style.top=y+'px'}
function stickHome(){const r=sz.getBoundingClientRect();placeStick(Math.max(80,r.width*.32),r.height-90);sk.style.transform=''}
sz.addEventListener('pointerdown',e=>{wake();if(stick.id!==null)return;stick.id=e.pointerId;sz.setPointerCapture(e.pointerId);const r=sz.getBoundingClientRect();
 stick.ox=e.clientX-r.left;stick.oy=e.clientY-r.top;placeStick(stick.ox,stick.oy);stick.x=stick.y=0;e.preventDefault()});
sz.addEventListener('pointermove',e=>{if(e.pointerId!==stick.id)return;const r=sz.getBoundingClientRect(),L=48;
 let dx=e.clientX-r.left-stick.ox,dy=e.clientY-r.top-stick.oy;const m=Math.hypot(dx,dy);if(m>L){dx*=L/m;dy*=L/m}
 stick.x=dx/L;stick.y=dy/L;sk.style.transform=`translate(${dx}px,${dy}px)`;
 const up=stick.y<-.58;if(up&&!stick.up)press('jump');stick.up=up});
for(const t of['pointerup','pointercancel'])sz.addEventListener(t,e=>{if(e.pointerId!==stick.id)return;stick.id=null;stick.x=stick.y=0;stick.up=false;stickHome()});
for(const b of document.querySelectorAll('.tb')){
 const off=()=>{b.classList.remove('on');if(b.dataset.hold)held[b.dataset.hold]=false};
 b.addEventListener('pointerdown',e=>{wake();e.preventDefault();b.setPointerCapture(e.pointerId);b.classList.add('on');press(b.dataset.act);if(b.dataset.hold)held[b.dataset.hold]=true});
 for(const t of['pointerup','pointercancel','lostpointercapture'])b.addEventListener(t,off);
 b.addEventListener('contextmenu',e=>e.preventDefault());
}
$('#touch').hidden=!isTouch;$('#keys').hidden=isTouch;

/* ---------- room state ---------- */
let G,P,perfNow=0,speed=0,dummyOn=true;
const SPEEDS=[['normal',1],['half',.5],['slow',.2]];
function newDummy(){return{type:'dummy',kind:'minion',x:HOME,y:GROUND,vx:0,vy:0,face:-1,hp:1e9,maxHp:1e9,plate:0,state:'idle',st:0,at:0,ph:0,hitN:0,flash:0,onGround:true}}
function reset(){
 G={type:'training',t:0,camX:HOME-W*.65,enemies:dummyOn?[newDummy()]:[],parts:[],nums:[],rings:[],flares:[],fx:[],timeStop:0,slow:0,hitstop:0,shake:0,zoom:0,zoomAt:null,
  impact:0,impactAt:null,combo:0,comboT:0,bestCombo:0,kills:0,coinsEarned:0,dmgTaken:0,sub:null,subT:0,lock:null,trail:[],trailT:0};
 P=newPlayer(HOME-170);P.seen=0;
}
/* Movement and bare-hand combos come first. Set this to true to bring the weapon picker back. */
const SHOW_WEAPONS=false;
$('#weapon').hidden=!SHOW_WEAPONS;
const kinds=new Set();
WEAPONS.forEach((w,i)=>{if(kinds.has(w.kind))return;kinds.add(w.kind);$('#weapon').add(new Option(WEAPON_STYLES[w.kind]?.title||'Bare hands',i))});
$('#weapon').onchange=e=>{save.weapon=+e.target.value;e.target.blur();$('#bP').textContent=armedStyle()?'STRIKE':'PUNCH';reset()};
$('#speed').onclick=e=>{speed=(speed+1)%SPEEDS.length;e.target.textContent='Speed: '+SPEEDS[speed][0];e.target.blur()};
$('#dummy').onclick=e=>{dummyOn=!dummyOn;G.enemies=dummyOn?[newDummy()]:[];e.target.textContent='Dummy: '+(dummyOn?'on':'off');e.target.blur()};
$('#reset').onclick=e=>{reset();e.target.blur()};

/* ---------- dummy: takes hits, gets up, walks back to its spot ---------- */
function updDummy(e,dt){
 e.st+=dt;e.at+=dt;e.flash-=dt;e.vy+=CFG.gravity*dt;e.x=clamp(e.x+e.vx*dt,20,ROOM-20);e.y+=e.vy*dt;
 const go=s=>{e.state=s;e.st=0};
 if(e.y>=GROUND){
  e.y=GROUND;
  if(e.state==='air'&&e.vy>=0){
   dust(e.x,GROUND);
   if(e.vy>420&&!e.bounced){e.vy*=-.28;e.bounced=true;e.y=GROUND-1;return}
   e.bounced=false;go('down');
  }
  e.vy=0;
 }
 if(e.state==='hurt'){e.vx*=Math.exp(-7*dt);if(e.st>.34)go('idle')}
 else if(e.state==='down'){e.vx*=Math.exp(-6*dt);if(e.st>.7)go('getup')}
 else if(e.state==='getup'){e.vx=0;if(e.st>.35)go('idle')}
 else if(e.state==='idle'){
  const gap=HOME-e.x,walk=e.st>1.4&&Math.abs(gap)>6;
  e.vx=walk?Math.sign(gap)*90:0;e.face=walk?Math.sign(gap):Math.sign(P.x-e.x)||e.face;e.ph+=dt*Math.abs(e.vx)/12;
 }
}
function enemyPose(e){
 const A=(k,po,d,back)=>animTo(e,k,po,d,back),guard=POSE.eguard;
 if(e.state!=='air')e.tb=null;
 if(e.state==='hurt')return A('hurt'+e.hitN,lerpPose(e.hitN%2?POSE.hurt:POSE.hurtLo,guard,ease(clamp((e.st-.12)/.22,0,1))),.05,true);
 if(e.state==='air'){if(!e.tb||e.tbN!==e.hitN){tumble(e,e.vx);e.tbN=e.hitN}return A('air'+e.hitN,airPose(e,e.st),.05)}
 if(e.state==='down')return A('down',{...POSE.down,crot:e.fin||-PI/2},.09);
 if(e.state==='getup')return e.st<.17?A('rise1',POSE.landH,.17):A('rise2',guard,.15);
 if(Math.abs(e.vx)>15)return A('run',runPose(e.ph,.6,.2),.12);
 const g={...guard},s=Math.sin(e.at*3);g.sp+=.05*s;g.fA+=.06*s;return A('idle',g,.14);
}
const DUMMY='#8f94a6';
function drawDummy(e){
 groundShadow(e.x,e.y,1);
 const jx=G.hitstop>0&&e.flash>0?rr(-2.4,2.4):0;
 drawStick(ctx,e.x+jx,e.y,e.face,enemyPose(e),mono(e.flash>0?'#ffffff':DUMMY),{rim:false});
}

/* ---------- the moves you just did, written at the top ---------- */
const NAMES={jab:'Jab',cross:'Cross',hook:'Hook',backfist:'Backfist',uppercut:'Uppercut',front:'Front kick',heel:'Heel kick',round:'Roundhouse',bodyStraight:'Body straight',overhand:'Overhand',snapKick:'Snap kick',sideKick:'Side kick',axeKick:'Axe kick',sweep:'Sweep',flyingKnee:'Flying knee',palmStrike:'Palm strike',tornadoKick:'Tornado kick',comet:'Comet dive',meteor:'Meteor drop'};
function noteMoves(dt){
 const k=P.air||P.move||(P.dodgeT>0?P.dodgeKind:null);
 if(P.moveN!==P.seen){P.seen=P.moveN;if(k){if(G.trailT<=0)G.trail=[];G.trail.push(NAMES[k]||MOVES[k]?.label||(k==='dash'?'Dash':'Slip'));if(G.trail.length>6)G.trail.shift();G.trailT=1.6}}
 if(!k)G.trailT-=dt;
}

/* ---------- update ---------- */
function update(dt){
 G.t+=dt;updPlayer(dt);P.x=clamp(P.x,20,ROOM-20);
 for(const e of G.enemies)updDummy(e,dt);
 noteMoves(dt);
 if(G.comboT>0&&(G.comboT-=dt)<=0)G.combo=0;
 G.camX=clamp(lerp(G.camX,P.x-W/2,1-Math.exp(-6*dt)),0,ROOM-W);
 G.zoom=Math.max(0,G.zoom-dt*.28);G.flares=G.flares.filter(f=>(f.life-=dt)>0);
 for(const p of G.parts){p.x+=p.vx*dt;p.y+=p.vy*dt;p.vx*=.96;p.life-=dt}G.parts=G.parts.filter(p=>p.life>0);
 for(const n of G.nums){n.y-=40*dt;n.life-=dt}G.nums=G.nums.filter(n=>n.life>0);
 for(const r of G.rings){r.life-=dt;r.r=lerp(r.r,r.max,1-Math.exp(-8*dt))}G.rings=G.rings.filter(r=>r.life>0);
}

/* ---------- draw ---------- */
function drawRoom(){
 ctx.fillStyle='#4a4f5d';ctx.fillRect(0,0,W,H);
 ctx.save();ctx.translate(-G.camX,0);
 ctx.fillStyle='#3a3e4a';ctx.fillRect(0,GROUND,ROOM,H-GROUND);
 ctx.fillStyle='#5b6070';ctx.fillRect(0,GROUND,ROOM,1.5);
 for(let x=0;x<=ROOM;x+=100)ctx.fillRect(x-.5,GROUND,1,x%500?6:12);
 ctx.restore();
}
function render(){
 ctx.setTransform(SC*DPR,0,0,SC*DPR,0,0);
 if(G.impact>0&&G.impactAt){drawImpact();return}
 drawRoom();ctx.save();
 if(G.zoom>0&&G.zoomAt){const x=G.zoomAt.x-G.camX,y=G.zoomAt.y;ctx.translate(x,y);ctx.scale(1+G.zoom,1+G.zoom);ctx.translate(-x,-y)}
 ctx.translate(-G.camX+rr(-G.shake,G.shake),rr(-G.shake,G.shake)*.6);
 for(const e of G.enemies)drawDummy(e);
 drawPlayer(false);
 for(const f of G.flares)drawFlare(ctx,f);
 for(const p of G.parts){ctx.globalAlpha=Math.max(0,p.life/p.max);if(p.line){ctx.strokeStyle=p.c;ctx.lineWidth=p.s;ctx.beginPath();ctx.moveTo(p.x,p.y);ctx.lineTo(p.x-p.vx*.03,p.y-p.vy*.03);ctx.stroke()}else{ctx.fillStyle=p.c;ctx.fillRect(p.x-p.s/2,p.y-p.s/2,p.s,p.s)}}
 ctx.lineWidth=3;for(const r of G.rings){ctx.strokeStyle=r.c;ctx.globalAlpha=Math.max(0,Math.min(1,r.life*2));ctx.beginPath();ctx.ellipse(r.x,r.y,r.r,r.flat?r.r*.18:r.r,0,0,7);ctx.stroke()}
 ctx.font='700 13px system-ui,sans-serif';ctx.textAlign='center';for(const n of G.nums){ctx.globalAlpha=Math.min(1,n.life*2);ctx.fillStyle='#22242c';ctx.fillText(n.t,n.x+1,n.y+1);ctx.fillStyle=n.c;ctx.fillText(n.t,n.x,n.y)}
 ctx.restore();ctx.globalAlpha=1;
 ctx.textAlign='center';
 if(G.trail.length&&G.trailT>0){ctx.globalAlpha=Math.min(1,G.trailT*2);ctx.fillStyle='#fff';ctx.font='600 13px system-ui,sans-serif';ctx.fillText(G.trail.join('  ›  '),W/2,84);ctx.globalAlpha=1}
 if(G.combo>1){ctx.fillStyle='#fff';ctx.font='800 22px system-ui,sans-serif';ctx.fillText(G.combo+' hits',W/2,112)}
 ctx.textAlign='left';
}

/* ---------- loop ---------- */
let last=performance.now();
function frame(now){
 const rdt=clamp((now-last)/1000,0,1/30)*SPEEDS[speed][1];last=now;perfNow=now/1000;
 try{
  if(G.impact>0)G.impact-=rdt;
  if(G.hitstop>0)G.hitstop-=rdt;
  else{update(rdt);G.shake=Math.max(0,G.shake-rdt*30);pressed.clear()}
  render();
 }catch(err){console.error(err)}
 requestAnimationFrame(frame);
}
stickHome();reset();requestAnimationFrame(frame);
