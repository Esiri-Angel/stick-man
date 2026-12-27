'use strict';
/* THE CAPTAIN: movement, combos, poses, weapons and how they are drawn.
   Copied from ../index.html with the same names, so finished work can go back into the main game
   by replacing each piece with the one of the same name. Only edit the Captain here;
   the practice room itself is in room.js. */

/* ================= MOVEMENT NUMBERS ================= */
const CFG={gravity:1500,run:190,jumpV:560,dashV:440,enemies:{}};

/* ================= SMALL HELPERS ================= */
const clamp=(v,a,b)=>v<a?a:v>b?b:v, lerp=(a,b,t)=>a+(b-a)*t, ease=t=>t*t*(3-2*t);
const R=Math.random, rr=(a,b)=>a+R()*(b-a), PI=Math.PI;
function rng(seed){let s=seed>>>0||1;return()=>{s=s+0x6D2B79F5|0;let t=Math.imul(s^s>>>15,1|s);t=t+Math.imul(t^t>>>7,61|t)^t;return((t^t>>>14)>>>0)/4294967296}}
function approach(v,t,a){return v<t?Math.min(t,v+a):Math.max(t,v-a)}
function hash(a,b){let h=(a*374761393+b*668265263)|0;h=(h^(h>>>13))*1274126177|0;return((h^(h>>>16))>>>0)/4294967296}
const clone=o=>JSON.parse(JSON.stringify(o));

/* ================= WEAPONS AND LOOKS ================= */
const ROUTE_SETS=[
 {name:'Rainglass',weapon:'Rainglass Katana',enchant:'glass',kind:'katana',grade:'Rare',damage:1.25,reach:10,color:'#82e1f5',effect:'glint'},
 {name:'Copper Signal',weapon:'Copper Twins',enchant:'copper',kind:'dual',grade:'Rare',damage:1.21,reach:8,color:'#ffac69',effect:'spark'},
 {name:'Silver Thread',weapon:'Silkglass Dart',enchant:'silk',kind:'rope',grade:'Epic',damage:1.27,reach:20,color:'#e2caff',effect:'tether'},
 {name:'Furnace Iron',weapon:'Cinder Maul',enchant:'ember',kind:'staff',grade:'Epic',damage:1.35,reach:12,color:'#fa816c',effect:'break'},
 {name:'Quiet Chime',weapon:'Quiet Chime Katana',enchant:'chime',kind:'katana',grade:'Mythic',damage:1.42,reach:14,color:'#ffe6a1',effect:'echo'}
];
const WEAPONS=[
 {name:'Unarmed',kind:'none',grade:'Basic',cost:0,damage:1,reach:0,color:'#e6dcff'},
 {name:'Tinline Katana',enchant:'edge',kind:'katana',grade:'Common',cost:180,damage:1.08,reach:9,color:'#c0d7df'},
 {name:'Midnight Katana',enchant:'storm',kind:'katana',grade:'Rare',cost:550,damage:1.19,reach:12,color:'#91b9ff'},
 {name:'Harbor Twins',enchant:'cross',kind:'dual',grade:'Common',cost:320,damage:1.11,reach:5,color:'#e7d5ff'},
 {name:'Rope Dart',enchant:'weight',kind:'rope',grade:'Rare',cost:680,damage:1.13,reach:20,color:'#ade6c2'},
 {name:'Iron Staff',enchant:'brace',kind:'staff',grade:'Common',cost:380,damage:1.13,reach:13,color:'#f4cb93'},
 ...ROUTE_SETS.map(s=>({...s,name:s.weapon,cost:null})),
 // Saves store a weapon's position in this list, so new weapons always go at the end.
 {name:'Alley Nunchucks',enchant:'rhythm',kind:'nunchaku',grade:'Common',cost:350,damage:1.10,reach:9,color:'#d99a5b'},
 {name:'Rookery Sai',enchant:'opening',kind:'sai',grade:'Common',cost:300,damage:1.10,reach:8,color:'#d3dceb'},
 {name:'Storm Fans',enchant:'gale',kind:'fans',grade:'Rare',cost:520,damage:1.14,reach:9,color:'#c3a6f2'},
 {name:'Foundry Axes',enchant:'quake',kind:'axes',grade:'Rare',cost:640,damage:1.18,reach:9,color:'#c9d2e0'},
 {name:'Moon Chain Sickle',enchant:'crack',kind:'sickle',grade:'Rare',cost:720,damage:1.15,reach:16,color:'#a9b8d8'}
];
const ARMORS=[
 {name:'Plated Vest',grade:'Common',cost:0,color:'#717b9d',guard:.045},
 {name:'Light Runner Garb',grade:'Common',cost:220,color:'#46928b',guard:.035},
 {name:'Tempered Cuirass',grade:'Rare',cost:520,color:'#b76d59',guard:.060},
 ...ROUTE_SETS.map(s=>({...s,name:s.name+' Mantle',cost:null,guard:.065}))
];
const OUTFITS=[
 {name:'Captain',cost:0,color:'#e6dcff',wrap:'#ece4d5',scarf:true},
 {name:'Rail Phantom',cost:410,color:'#80dbff',wrap:'#bfe2ff'},
 {name:'Cinder Runner',cost:520,color:'#ffab82',wrap:'#fbb790'},
 {name:'Silver Watch',cost:680,color:'#dfcaff',wrap:'#dacbf5'}
];

function loadout(){return {weapon:WEAPONS[save.weapon]||WEAPONS[0],armor:ARMORS[save.armorItem]||ARMORS[0],outfit:OUTFITS[save.outfit]||OUTFITS[0]}}
function setActive(effect){
 const {weapon,armor}=loadout();
 return weapon.effect===effect&&armor.effect===effect&&save.routePieces[ROUTE_SETS.findIndex(s=>s.effect===effect)]?.includes('Crest');
}
function equippedStrike(move){
 const {weapon}=loadout();
 if(LIMB[move]!=='fh'&&LIMB[move]!=='bh')return {damage:1,reach:0};
 return {damage:weapon.damage*(1+.065*(save.weaponUp[save.weapon]||0)),reach:(WEAPON_MOVES[move]?Math.max(0,weapon.reach-7):weapon.reach)+(setActive('tether')?11:0)};
}

/* ================= AUDIO ================= */
let AC=null,master=null,rainGain=null;
function initAudio(){if(AC)return;try{AC=new(window.AudioContext||window.webkitAudioContext)();master=AC.createGain();master.gain.value=save.muted?0:.55;master.connect(AC.destination);
  const len=AC.sampleRate*2,buf=AC.createBuffer(1,len,AC.sampleRate),d=buf.getChannelData(0);for(let i=0;i<len;i++)d[i]=R()*2-1;
  AC._noise=buf;const src=AC.createBufferSource();src.buffer=buf;src.loop=true;const f=AC.createBiquadFilter();f.type='lowpass';f.frequency.value=1100;rainGain=AC.createGain();rainGain.gain.value=.05;src.connect(f);f.connect(rainGain);rainGain.connect(master);src.start();
}catch(e){AC=null}}
function setMute(m){save.muted=m;persist();if(master)master.gain.value=m?0:.55}
function tone(f,d,type='square',v=.15,slide=0,delay=0){if(!AC)return;const t=AC.currentTime+delay,o=AC.createOscillator(),g=AC.createGain();o.type=type;o.frequency.setValueAtTime(f,t);if(slide)o.frequency.exponentialRampToValueAtTime(Math.max(20,f+slide),t+d);g.gain.setValueAtTime(v,t);g.gain.exponentialRampToValueAtTime(.001,t+d);o.connect(g);g.connect(master);o.start(t);o.stop(t+d+.02)}
function noise(d,v,freq=2000,type='bandpass',delay=0){if(!AC)return;const t=AC.currentTime+delay,s=AC.createBufferSource();s.buffer=AC._noise;const f=AC.createBiquadFilter();f.type=type;f.frequency.value=freq;const g=AC.createGain();g.gain.setValueAtTime(v,t);g.gain.exponentialRampToValueAtTime(.001,t+d);s.connect(f);f.connect(g);g.connect(master);s.start(t,R()*1.5);s.stop(t+d+.02)}
const weaponHitSound={katana:'bladeHit',dual:'twinHit',rope:'dartHit',staff:'staffHit',nunchaku:'staffHit',sai:'twinHit',fans:'twinHit',axes:'staffHit',sickle:'dartHit'};
const SFX={
  bladeHit(){noise(.10,.25,4100,'highpass');tone(1350,.10,'triangle',.10,-620)},
  twinHit(){noise(.065,.27,4950,'bandpass');tone(1620,.062,'triangle',.11,-380)},
  dartHit(){noise(.095,.26,2550,'highpass');tone(670,.09,'triangle',.10,-430)},
  staffHit(){noise(.12,.36,870);tone(143,.14,'sine',.30,-72)},
  whoosh(){noise(.12,.18,900+R()*400)},
  hit(){noise(.07,.45,1600);tone(110,.1,'sine',.4,-50)},
  heavy(){noise(.16,.6,700);tone(70,.22,'sine',.6,-40);tone(200,.06,'square',.08)},
  hurt(){noise(.12,.4,500);tone(160,.18,'sawtooth',.12,-90)},
  jump(){tone(330,.09,'triangle',.08,180)},
  land(){noise(.06,.15,400,'lowpass')},
  perfect(){tone(880,.15,'triangle',.15,440);tone(1320,.25,'sine',.1,0,.06)},
  fire(){noise(.35,.35,500,'lowpass');tone(180,.3,'sawtooth',.12,-100)},
  time(){tone(600,.6,'sine',.15,-500);tone(1200,.5,'triangle',.06,-1000,.05)},
  repent(){tone(392,.6,'sine',.12);tone(494,.6,'sine',.1,0,.08);tone(587,.8,'sine',.1,0,.16)},
  clone(){tone(220,.3,'square',.06,220);noise(.3,.2,3000)},
  raise(){tone(130,.7,'sawtooth',.1,130);tone(196,.7,'sine',.1,196,.1)},
  wind(){noise(.32,.20,1550,'lowpass');tone(390,.27,'sine',.055,-280)},
  lightning(){noise(.19,.15,3800);tone(820,.22,'triangle',.09,-625)},
  void(){tone(310,.65,'sine',.19,-267);tone(720,.5,'triangle',.07,-650);noise(.7,.13,520,'lowpass')},
  coin(){tone(990,.06,'square',.05);tone(1320,.08,'square',.05,0,.05)},
  glass(){noise(.25,.35,5000,'highpass');tone(2400,.15,'sine',.06,-1200)},
  thunder(){noise(1.6,.35,180,'lowpass')},
  ui(){tone(520,.05,'triangle',.07)},
  stumble(){noise(.12,.3,300,'lowpass');tone(140,.1,'square',.06,-60)}
};
function sfx(n){try{SFX[n]&&SFX[n]()}catch(e){}}

/* ================= POSES & STICKMAN ================= */
/* Angles are absolute: 0 = down, + = forward, PI = up.
   lean/sp: torso lean and spine bend. g: 1 plants the lowest foot. lift: extra height.
   crot/oy: whole-body rotation around the middle (flips, falls) and vertical offset. yaw: turn on the spot.
   wA/wB: weapon angle in the front/back hand. two: back hand joins the grip, tw behind the front hand. cL: rope length. */
const BASE={hy:29,lean:.18,sp:.12,fT:.55,fS:-.05,bT:-.45,bS:-.75,fA:.75,fF:2.45,bA:.35,bF:2.6,rot:0,flip:0,head:0,g:1,lift:0,crot:0,oy:0,yaw:0,wA:2.2,wB:2.2,two:0,tw:5,cL:14};
const PZ=o=>Object.assign({},BASE,o);
/* Straight-backed poses with a fixed hip height, used by the powers and kneeling. */
const SZ=o=>PZ({hy:29,lean:.08,sp:0,g:0,fT:.18,fS:.02,bT:-.2,bS:-.12,fA:.7,fF:2.5,bA:.35,bF:2.7,...o,wA:o.fF??2.5,wB:o.bF??2.7});
const ST={guard:{fT:.55,fS:-.05,bT:-.45,bS:-.75},lunge:{fT:1.05,fS:-.1,bT:-.85,bS:-1.05},deep:{fT:1.32,fS:-.25,bT:-1.02,bS:-1.25},crouch:{fT:1.15,fS:-.75,bT:-.1,bS:-1.5},
  back:{fT:.65,fS:.25,bT:-.1,bS:-1.0},wide:{fT:.9,fS:.3,bT:-.8,bS:-.35},kneel:{fT:1.45,fS:-.05,bT:-.2,bS:-1.6},up:{fT:.15,fS:0,bT:-.15,bS:-.25},crane:{fT:1.65,fS:-.25,bT:-.05,bS:-.15},leap:{fT:1.35,fS:-.5,bT:-.3,bS:-1.4}};
/* Stance, lean, spine, front arm, back arm, weapon angles, extras. */
const Q=(st,lean,sp,f,b,wA,wB=2.2,x)=>PZ({...ST[st],lean,sp,fA:f[0],fF:f[1],bA:b[0],bF:b[1],wA,wB,...x});
const POSE={
  guard:PZ({}),
  eguard:PZ({lean:.2,sp:.15,fA:.45,fF:2.0,bA:.1,bF:1.9,wA:2.3}),
  jump:PZ({g:0,hy:30,lean:.12,sp:-.2,fT:1.35,fS:-.35,bT:-.35,bS:-.8,fA:2.5,fF:2.9,bA:-.9,bF:-.3}),
  fall:PZ({g:0,hy:30,lean:.1,sp:.1,fT:.85,fS:-.15,bT:-.3,bS:-1.1,fA:2.0,fF:2.5,bA:-1.7,bF:-2.1}),
  tuck:PZ({g:0,hy:30,lean:.55,sp:.9,fT:2.1,fS:-.45,bT:1.85,bS:-.7,fA:1.2,fF:.8,bA:1.0,bF:.7}),
  land:PZ({...ST.crouch,lean:.55,sp:.25,fA:.2,fF:.9,bA:-.7,bF:-.2}),
  landH:PZ({...ST.kneel,lean:.95,sp:.35,fA:.3,fF:.12,bA:-1.8,bF:-2.1}),
  skid:PZ({fT:.95,fS:.45,bT:-.1,bS:-1.05,lean:-.3,sp:-.1,fA:1.1,fF:1.7,bA:-.8,bF:-.2}),
  plant:PZ({fT:.98,fS:.62,bT:.35,bS:-1.05,lean:-.42,sp:-.12,fA:.9,fF:1.7,bA:-.5,bF:.6}),
  push:PZ({fT:.75,fS:-.8,bT:-.85,bS:-1.05,lean:.85,sp:.12,fA:-.7,fF:.5,bA:1.0,bF:2.3}),
  dash:PZ({lean:1.02,sp:.1,fT:1.3,fS:.05,bT:-1.05,bS:-1.4,fA:-.8,fF:-.5,bA:-1.2,bF:-.9}),
  slip:PZ({fT:1.0,fS:-.55,bT:-.15,bS:-1.15,lean:-.8,sp:-.45,fA:.5,fF:2.5,bA:.1,bF:2.5}),
  hurt:PZ({lean:-.5,sp:-.65,fT:.55,fS:.25,bT:-.35,bS:-.7,fA:1.2,fF:.7,bA:.5,bF:1.0,head:-2}),
  hurtLo:PZ({lean:.75,sp:.75,fT:.45,fS:.35,bT:-.1,bS:-.55,fA:1.1,fF:.5,bA:.9,bF:.4,head:1}),
  airB:PZ({g:0,lean:-.1,sp:-.7,fT:.75,fS:-.1,bT:.2,bS:-.8,fA:1.8,fF:1.3,bA:2.4,bF:2.7}),
  airF:PZ({g:0,lean:.15,sp:.8,fT:.5,fS:-.5,bT:.1,bS:-1.0,fA:1.5,fF:1.0,bA:1.1,bF:.6}),
  down:PZ({lean:0,sp:0,fT:.2,fS:-.15,bT:-.06,bS:-.1,fA:2.5,fF:2.9,bA:1.0,bF:.4,crot:-PI/2,oy:33}),
  slide:PZ({g:0,hy:9,lean:-1.0,sp:.35,fT:1.45,fS:1.55,bT:1.9,bS:.45,fA:-1.6,fF:-1.9,bA:1.0,bF:1.6}),
  vault1:PZ({g:0,hy:32,lean:.95,sp:.1,fT:.4,fS:-1.2,bT:-.7,bS:-1.5,fA:.35,fF:.1,bA:-.9,bF:-.4}),
  vault2:PZ({g:0,hy:33,lean:.1,sp:.4,fT:1.65,fS:1.1,bT:1.4,bS:.7,fA:-.35,fF:-.15,bA:1.9,bF:2.3}),
  climb1:PZ({g:0,hy:30,lean:.15,sp:-.2,fT:1.3,fS:-.4,bT:-.1,bS:-.3,fA:2.9,fF:3.0,bA:2.6,bF:2.9}),
  climb2:PZ({g:0,hy:24,lean:.9,sp:.3,fT:1.75,fS:-.3,bT:-.2,bS:-.7,fA:.7,fF:.2,bA:.5,bF:.1}),
  hang:PZ({g:0,hy:29,lean:0,sp:0,fT:.25,fS:.05,bT:-.1,bS:-.3,fA:3.1,fF:3.14,bA:3.0,bF:3.14}),
  comet:PZ({g:0,hy:30,lean:1.1,sp:-.15,fT:-.35,fS:-1.2,bT:-1.0,bS:-1.3,fA:1.3,fF:1.3,bA:-.9,bF:-1.2}),
  meteor:PZ({g:0,hy:32,lean:-.2,sp:.25,fT:.12,fS:.05,bT:1.7,bS:-.5,fA:2.3,fF:2.7,bA:-2.3,bF:-2.7}),
  ew:PZ({...ST.back,lean:-.25,sp:-.25,fA:-1.0,fF:.8,bA:1.0,bF:2.1,wA:-1.6}),
  es:PZ({...ST.lunge,lean:.55,sp:.2,fA:1.55,fF:1.58,bA:-.6,bF:.2,wA:1.5}),
  ewO:PZ({...ST.back,lean:-.3,sp:-.35,fA:2.9,fF:3.6,bA:.3,bF:2.2,wA:4.2}),
  esO:PZ({...ST.deep,lean:.75,sp:.35,fA:1.1,fF:.95,bA:-.6,bF:.2,wA:1.0}),
  esU:PZ({...ST.up,lift:10,lean:-.15,sp:-.4,fA:2.7,fF:3.0,bA:-.9,bF:-.4,wA:3.1}),
  jabW:PZ({...ST.back,lean:0,sp:-.1,fA:.1,fF:2.3}),
  jabH:PZ({...ST.lunge,fT:.85,lean:.42,sp:.15,fA:1.58,fF:1.6,bA:-.1,bF:2.3}),
  crossW:PZ({...ST.back,lean:-.1,sp:-.25,bA:-.8,bF:1.6,fA:1.0,fF:2.3}),
  crossH:PZ({...ST.deep,lean:.65,sp:.22,bA:1.55,bF:1.6,fA:-.3,fF:1.2}),
  hookW:PZ({...ST.guard,lean:.25,sp:-.3,fA:-1.0,fF:.5}),
  hookH:PZ({...ST.lunge,bS:-1.3,lean:.35,sp:.3,fA:1.75,fF:2.6,bA:.4,bF:2.5}),
  bfW:PZ({...ST.crouch,lean:.4,sp:.4,fA:.9,fF:2.7,bA:.6,bF:2.4}),
  bfH:PZ({...ST.wide,lean:-.05,sp:-.25,fA:1.65,fF:1.7,bA:-1.4,bF:-1.4}),
  upW:PZ({...ST.crouch,lean:.75,sp:.4,bA:-.6,bF:.8,fA:.8,fF:2.2}),
  upH:PZ({fT:1.2,fS:-.4,bT:-.05,bS:-.15,lift:9,lean:-.15,sp:-.4,bA:2.85,bF:3.1,fA:-.5,fF:.2}),
  frontW:PZ({fT:1.75,fS:-.35,bT:-.05,bS:-.25,lean:-.05,sp:.2}),
  frontH:PZ({fT:1.55,fS:1.6,bT:-.15,bS:-.2,lean:-.5,sp:-.1,fA:.6,fF:2.2,bA:-.9,bF:-.3}),
  heelW:PZ({bT:-.9,bS:-2.0,fT:.2,fS:-.2,lean:.35,sp:.2,fA:.9,fF:2.0}),
  heelH:PZ({bT:1.85,bS:1.95,fT:-.05,fS:-.18,lean:-.8,sp:.1,fA:-.6,fF:.5,bA:-1.1,bF:-.5}),
  roundW:PZ({fT:-.8,fS:-2.0,bT:.2,bS:-.35,lean:.35,sp:.35,fA:1.0,fF:2.0,bA:.6,bF:2.2}),
  roundH:PZ({fT:1.98,fS:2.08,bT:-.12,bS:0,lift:4,lean:-.95,sp:.15,fA:-.9,fF:-.4,bA:1.3,bF:1.7}),
  sweepW:PZ({fT:-.5,fS:-1.6,bT:1.1,bS:-1.25,lean:.5,sp:.3,fA:.6,fF:1.6}),
  sweepH:PZ({fT:1.18,fS:1.35,bT:1.05,bS:-1.3,lean:-.25,sp:.35,fA:1.4,fF:1.9,bA:-.75,bF:-.35}),
  kneel:SZ({hy:16,lean:.3,fT:1.5,fS:0,bT:-.05,bS:-1.57,fA:.55,fF:2.95,bA:.45,bF:2.85,head:1}),
  blessFold:SZ({hy:23,lean:.18,fT:1.42,fS:-.94,bT:1.04,bS:-1.30,fA:1.12,fF:2.72,bA:.90,bF:2.64,head:-1}),
  blessOpen:SZ({hy:27,lean:-.12,fT:.46,fS:.20,bT:-.30,bS:-.38,fA:1.53,fF:1.82,bA:-1.32,bF:-1.38}),
  cast:SZ({lean:.18,fA:1.57,fF:1.57,bA:1.4,bF:1.5,fT:.44,bT:-.42,hy:28}),
  swordGuard:Q('back',.12,.1,[.7,1.85],[.35,2.6],2.35,0,{two:1}),
  swordWind:Q('back',-.28,-.35,[2.8,3.5],[.35,2.6],4.2,0,{two:1}),
  swordStrike:Q('deep',.75,.35,[1.3,1.15],[.35,2.6],1.2,0,{two:1}),
  knifeWind:Q('crouch',.3,.2,[-.7,1.2],[.9,2.2],1.4),
  knifeStrike:Q('deep',.72,.12,[1.57,1.6],[-.8,.3],1.58),
  ropeWind:Q('back',-.25,-.2,[-.7,.5],[.6,2.0],-1.6,0,{cL:18}),
  ropeStrike:Q('lunge',.5,.15,[1.55,1.55],[-.3,1.6],1.5,0,{cL:34}),
  throwWind:Q('back',-.28,-.3,[2.7,3.8],[.9,1.9],3.9),
  throwStrike:Q('lunge',.55,.3,[1.5,1.3],[-.8,.1],1.4),
  mageWind:Q('guard',-.08,-.15,[1.0,2.75],[.95,2.65],2.7),
  mageStrike:Q('lunge',.35,.1,[1.55,1.6],[1.4,1.55],1.6),
  /* Where each strike goes after it lands: the limb comes back or carries on through. */
  jabF:PZ({...ST.guard,fT:.75,lean:.28,sp:-.05,fA:.45,fF:2.35,bA:-.1,bF:2.2}),
  crossF:PZ({...ST.lunge,fT:1.1,lean:.45,sp:.3,bA:.85,bF:2.3,fA:-.35,fF:1.5}),
  hookF:PZ({...ST.lunge,fT:.9,lean:.25,sp:.42,fA:1.15,fF:3.0,bA:-.15,bF:2.0}),
  bodyF:PZ({...ST.lunge,lean:.5,sp:.3,bA:.45,bF:2.0,fA:.7,fF:2.5}),
  bfF:PZ({...ST.wide,fT:.7,lean:.12,sp:-.05,fA:.55,fF:1.3,bA:-.8,bF:-.1}),
  upF:PZ({fT:.6,fS:-.3,bT:-.2,bS:-.45,lift:4,lean:-.1,sp:-.3,bA:2.3,bF:2.75,fA:-.1,fF:1.3}),
  overF:PZ({...ST.deep,lean:.98,sp:.5,bA:.55,bF:.15,fA:-.5,fF:.7}),
  frontF:PZ({fT:1.4,fS:-.25,bT:-.2,bS:-.35,lean:0,sp:.1,fA:.55,fF:2.3,bA:-.2,bF:1.4}),
  heelF:PZ({bT:1.0,bS:.2,fT:-.15,fS:-.4,lean:-.1,sp:.05,fA:.2,fF:1.7,bA:-.3,bF:.9}),
  snapF:PZ({fT:1.6,fS:-.3,bT:-.1,bS:-.25,lean:-.1,sp:.15,fA:.5,fF:2.2,bA:-.3,bF:1.1}),
  sideF:PZ({bT:1.45,bS:-.5,fT:.1,fS:-.25,lean:-.45,sp:.2,fA:.6,fF:2.1,bA:-.6,bF:.3}),
  roundF:PZ({fT:1.0,fS:.55,bT:-.25,bS:-.35,lean:.05,sp:.15,fA:-.3,fF:.8,bA:.8,bF:2.0}),
  axeF:PZ({...ST.crouch,fT:1.05,fS:-.3,bT:-.5,bS:-1.4,lean:.6,sp:.35,fA:-.5,fF:.3,bA:-.8,bF:-.2}),
  sweepF:PZ({fT:.8,fS:.1,bT:.7,bS:-1.3,lean:.15,sp:.3,fA:.8,fF:1.9,bA:-.3,bF:.6}),
  kneeF:PZ({bT:1.15,bS:-.5,fT:-.1,fS:-.6,lift:4,lean:.05,sp:0,fA:.2,fF:1.9,bA:0,bF:1.7}),
  palmF:PZ({...ST.lunge,lean:.45,sp:.15,fA:1.2,fF:1.95,bA:1.0,bF:1.9}),
  tornadoF:PZ({fT:1.05,fS:.2,bT:-.1,bS:-.7,lift:4,lean:-.05,sp:.15,fA:-.3,fF:.8,bA:.8,bF:2.0}),
  bodyW:PZ({...ST.crouch,lean:.35,sp:-.1,bA:-.9,bF:1.0,fA:.8,fF:2.5}),
  bodyH:PZ({...ST.deep,lean:.85,sp:.25,bA:1.3,bF:1.35,fA:.1,fF:2.2}),
  overW:PZ({...ST.back,lift:4,lean:-.3,sp:-.35,bA:2.8,bF:3.8,fA:.9,fF:2.3}),
  overH:PZ({...ST.deep,lean:.85,sp:.45,bA:1.7,bF:1.05,fA:-.5,fF:.8}),
  snapW:PZ({fT:1.95,fS:-.45,bT:-.05,bS:-.2,lean:-.05,sp:.25,fA:.6,fF:2.3}),
  snapH:PZ({fT:2.12,fS:2.35,bT:-.05,bS:-.1,lift:2,lean:-.55,sp:-.1,fA:.2,fF:1.8,bA:-1.1,bF:-.4}),
  sideW:PZ({bT:1.7,bS:-.9,fT:.2,fS:-.2,lean:-.2,sp:.35,fA:.7,fF:2.1,bA:-.3,bF:.9}),
  sideH:PZ({bT:1.6,bS:1.6,fT:.12,fS:-.15,lean:-1.0,sp:.1,fA:.5,fF:1.9,bA:-1.4,bF:-1.1}),
  axeW:PZ({fT:2.75,fS:2.85,bT:-.12,bS:-.05,lift:3,lean:-.35,sp:.2,fA:-.5,fF:.6,bA:.9,bF:1.7}),
  axeH:PZ({...ST.lunge,fT:1.15,fS:.55,lean:.45,sp:.35,fA:-.9,fF:-.2,bA:-1.2,bF:-.6}),
  kneeW:PZ({...ST.crouch,lean:.5,sp:.2,fA:1.65,fF:1.75,bA:1.45,bF:1.65}),
  kneeH:PZ({bT:1.85,bS:-.35,fT:-.35,fS:-1.0,lift:8,lean:-.15,sp:-.25,fA:-.3,fF:1.3,bA:-.6,bF:.9}),
  palmW:PZ({...ST.crouch,lean:.1,sp:-.2,fA:-.7,fF:1.5,bA:-.9,bF:1.4}),
  palmH:PZ({...ST.deep,lean:.7,sp:.12,fA:1.55,fF:1.6,bA:1.4,bF:1.5}),
  tornadoW:PZ({fT:-.5,fS:-1.8,bT:.6,bS:-.6,lift:7,lean:.25,sp:.35,fA:1.2,fF:2.0,bA:.9,bF:1.9}),
  tornadoH:PZ({fT:2.0,fS:2.1,bT:.3,bS:-1.1,lift:14,lean:-.85,sp:.1,fA:-.9,fF:-.3,bA:1.3,bF:1.9})
};
function lerpPose(a,b,t){const o={};for(const k in BASE)o[k]=lerp(a[k],b[k],t);return o}
function lerpPath(K,u){const n=K.length-1,x=clamp(u,0,1)*n,i=Math.min(n-1,Math.floor(x));return lerpPose(K[i],K[i+1],x-i)}
/* Run cycle. A planted foot moves back exactly as fast as the ground goes by, so it never slides.
   The other foot kicks up behind, folds under the hips and reaches for the next step.
   ph: one full turn is two steps. stride: distance covered in those two steps. */
const STRIDE=v=>lerp(72,118,gait(v/CFG.run)),gait=k=>clamp((k-.45)/.55,0,1);
function legTo(hy,x,y){const d=Math.min(29.9,Math.hypot(x,hy-y)),a=Math.atan2(x,hy-y),b=Math.acos(d/30);return[a+b,a-b]}
function footPath(u,ground,stride,q){
  const plant=ground/stride,fr=ground*.41,bk=ground-fr;
  if(u<plant){const t=u/plant;return[fr-ground*t,5*q*ease(clamp((t-.5)*2,0,1))]}
  const h=lerp(.45,1,q),K=[[0,-bk,5*q],[.18,-bk-4*q,13*h],[.45,-6,17*h],[.68,10*h,13*h],[.87,fr+3,5*h],[1,fr,0]],t=(u-plant)/(1-plant);
  let i=0;while(i<4&&t>K[i+1][0])i++;
  const a=K[i],b=K[i+1],w=b[0]-a[0],z=(t-a[0])/w,o=K[i-1]||a,e=K[i+2]||b;
  return[1,2].map(n=>{const m0=(b[n]-o[n])/(b[0]-o[0])*w,m1=(e[n]-a[n])/(e[0]-a[0])*w;
    return Math.max(n===2?0:-99,(2*z**3-3*z*z+1)*a[n]+(z**3-2*z*z+z)*m0+(3*z*z-2*z**3)*b[n]+(z**3-z*z)*m1)})}
function runPose(ph,k=1,lean=.36,stride=PI*24){
  const q=gait(k),u=((ph/(PI*2))%1+1)%1,ground=lerp(20,34,q),hy=lerp(27.4,26,q)+lerp(.7,1.7,q)*Math.cos(PI*4*(u-.4));
  const[fT,fS]=legTo(hy,...footPath(u,ground,stride,q)),[bT,bS]=legTo(hy,...footPath((u+.5)%1,ground,stride,q));
  const s=Math.cos(ph-.35),A=lerp(.6,1.1,q)*s;
  return PZ({g:0,hy,lean:lean*k+.06,sp:.16+.05*Math.cos(ph*2),fT,fS,bT,bS,fA:.05-A,fF:1.6-A*.65,bA:.05+A,bF:1.6+A*.65,wA:2.0-.15*s})}
/* Turns a pose into points. */
function twist(a,b){return a+Math.round((b-a)/(PI*2))*PI*2}
function ik(sh,tx,ty,side){const L=12;let dx=tx-sh[0],dy=ty-sh[1],d=Math.hypot(dx,dy)||.01;const m=Math.min(d,23.4);dx*=m/d;dy*=m/d;const h=Math.sqrt(Math.max(0,L*L-m*m/4)),nx=-dy/m,ny=dx/m;
  return[[sh[0]+dx/2+nx*h*side,sh[1]+dy/2+ny*h*side],[sh[0]+dx,sh[1]+dy]]}
function joints(po){
  const dn=(T,S)=>Math.max(Math.cos(T)*15,Math.cos(T)*15+Math.cos(S)*15),auto=Math.max(dn(po.fT,po.fS),dn(po.bT,po.bS));
  const hy=lerp(po.hy,auto,po.g)+po.lift,a1=po.lean-po.sp*.5,a2=po.lean+po.sp*.5,sx=Math.sin(a2),cy=Math.cos(a2);
  const hip=[0,-hy],mid=[Math.sin(a1)*11,-hy-Math.cos(a1)*11],sh=[mid[0]+sx*8,mid[1]-cy*8],neck=[mid[0]+sx*11,mid[1]-cy*11],head=[neck[0]+sx*8.4+po.head,neck[1]-cy*8.4];
  const limb=(o,L,A,B)=>{const k=[o[0]+Math.sin(A)*L,o[1]+Math.cos(A)*L];return[k,[k[0]+Math.sin(B)*L,k[1]+Math.cos(B)*L]]};
  const[bk,bf]=limb(hip,15,po.bT,po.bS),[fk,ff]=limb(hip,15,po.fT,po.fS),[fe,fh]=limb(sh,12,po.fA,po.fF);let[be,bh]=limb(sh,12,po.bA,po.bF);
  if(po.two>.05){const w=Math.min(1,po.two),r=ik(sh,fh[0]-Math.sin(po.wA)*po.tw,fh[1]-Math.cos(po.wA)*po.tw,1),mix=(a,b)=>[lerp(a[0],b[0],w),lerp(a[1],b[1],w)];be=mix(be,r[0]);bh=mix(bh,r[1])}
  return{hip,mid,sh,neck,head,bk,bf,fk,ff,be,bh,fe,fh,hy,a2,sx,cy,pf:[cy,sx],po}}
/* Body space to figure space: flips, falls and swings. */
function bodyXf(p,J){const po=J.po;let[a,b]=p;if(po.crot){const m=-J.hy-8,c=Math.cos(po.crot),n=Math.sin(po.crot),dy=b-m;[a,b]=[a*c-dy*n,m+a*n+dy*c]}b+=po.oy;
  if(po.rot){const c=Math.cos(po.rot),n=Math.sin(po.rot),dy=b+4;[a,b]=[a*c-dy*n,-4+a*n+dy*c]}return[a,b]}
function applyBodyXf(c,J){const po=J.po;if(po.rot){c.translate(0,-4);c.rotate(po.rot);c.translate(0,4)}
  if(po.oy)c.translate(0,po.oy);if(po.crot){const m=-J.hy-8;c.translate(0,m);c.rotate(po.crot);c.translate(0,-m)}}
function yawX(po){const k=Math.cos(po.yaw);return Math.abs(k)<.28?(k<0?-.28:.28):k}
const along=(p,a,d)=>[p[0]+Math.sin(a)*d,p[1]+Math.cos(a)*d];
const PALS={
  captain:{skin:'#0b0b12',shirt:'#b9a3e3',shirtD:'#8a74b8',pants:'#34343e',pantsD:'#24242b',shoe:'#ecebf3',shoeD:'#c4c3cf',sole:'#8b899c'},
  clone:{skin:'#1a0d33',shirt:'#5e3e98',shirtD:'#47307a',pants:'#20153a',pantsD:'#180f2c',shoe:'#8d6fd1',shoeD:'#6b52a3'},
  grunt:{skin:'#0b0b12',shirt:'#6b717d',shirtD:'#4e535d',pants:'#2a2e36',pantsD:'#1f2228',shoe:'#7d8088',shoeD:'#5d6068'},
  knife:{skin:'#0b0b12',shirt:'#9c3f3d',shirtD:'#78302f',pants:'#2b2a2e',pantsD:'#1f1e22',shoe:'#6d6d70',shoeD:'#505053'},
  pipe:{skin:'#0b0b12',shirt:'#6b763b',shirtD:'#525b2c',pants:'#2f2c24',pantsD:'#23211b',shoe:'#77716a',shoeD:'#58534d'},
  brute:{skin:'#0b0b12',shirt:'#3c4a63',shirtD:'#2e394d',pants:'#25262c',pantsD:'#1a1b20',shoe:'#5a5d66',shoeD:'#44464d'},
  swordsman:{skin:'#10101a',shirt:'#bd814e',shirtD:'#754a3f',pants:'#38334a',pantsD:'#252137',shoe:'#b6a18c',shoeD:'#7f6b64'},
  ninja:{skin:'#0a0b15',shirt:'#555589',shirtD:'#33334f',pants:'#292942',pantsD:'#1d1d30',shoe:'#8485b7',shoeD:'#505080'},
  emberMage:{skin:'#19111e',shirt:'#a44540',shirtD:'#67303e',pants:'#39263c',pantsD:'#251c2c',shoe:'#b78679',shoeD:'#80545c'},
  frostMage:{skin:'#111820',shirt:'#4b9fac',shirtD:'#2d5369',pants:'#2f435f',pantsD:'#202a42',shoe:'#9ac4d0',shoeD:'#53778d'},
  mirror:{skin:'#5a8fa0',shirt:'#9fd8e6',shirtD:'#78b3c2',pants:'#46707e',pantsD:'#355864',shoe:'#d8f6ff',shoeD:'#a9d6e2'},
  glass:{skin:'#a6dcea',shirt:'#ecfcff',shirtD:'#c3e8f1',pants:'#6aa3b6',pantsD:'#4f8597',shoe:'#ffffff',shoeD:'#d8f2f8'},
  raised:{skin:'#2a2412',shirt:'#c9a54a',shirtD:'#a0823a',pants:'#3a3322',pantsD:'#2c2619',shoe:'#e6d79e',shoeD:'#b8a978'},
  ink:{skin:'#000',shirt:'#000',shirtD:'#000',pants:'#000',pantsD:'#000',shoe:'#000',shoeD:'#000',sole:'#000'},
  son:{skin:'#0b0b12',shirt:'#9ad1a0',shirtD:'#78ad7e',pants:'#34343e',pantsD:'#24242b',shoe:'#ecebf3',shoeD:'#b9b8c4'}
};
const RIMS={captain:'#e6dcff',clone:'#c3a8ff',raised:'#fff0b8',mirror:'#f2fdff',glass:'#ffffff'};
const monoCache={};function mono(col){return monoCache[col]||(monoCache[col]={skin:col,shirt:col,shirtD:col,pants:col,pantsD:col,shoe:col,shoeD:col,sole:col})}
function seg(c,a,b,w1,w2,col){const dx=b[0]-a[0],dy=b[1]-a[1],L=Math.hypot(dx,dy)||1,nx=-dy/L,ny=dx/L;c.fillStyle=col;c.beginPath();
  c.moveTo(a[0]+nx*w1/2,a[1]+ny*w1/2);c.lineTo(b[0]+nx*w2/2,b[1]+ny*w2/2);c.lineTo(b[0]-nx*w2/2,b[1]-ny*w2/2);c.lineTo(a[0]-nx*w1/2,a[1]-ny*w1/2);c.closePath();c.fill();
  c.beginPath();c.arc(a[0],a[1],w1/2,0,PI*2);c.fill();c.beginPath();c.arc(b[0],b[1],w2/2,0,PI*2);c.fill()}
function dot(c,p,r,col){c.fillStyle=col;c.beginPath();c.arc(p[0],p[1],r,0,7);c.fill()}
function drawStick(c,x,y,face,po,pal,o={}){
  const s=o.scale||1,sq=o.sq||0,bulk=o.bulk||1,fsx=face*yawX(po)*s*(1+sq*.55),fsy=s*(1-sq);
  const J=joints(po),{hip,mid,sh,neck,head,bk,bf,fk,ff,be,bh,fe,fh,sx,cy,pf,a2}=J;
  c.save();c.translate(x,y);c.scale(fsx,fsy);
  applyBodyXf(c,J);
  if(o.alpha!=null)c.globalAlpha*=o.alpha;
  const t=typeof perfNow==='number'?perfNow:0,flut=Math.sin(t*11+x*.05);
  const drawArm=(P,e,h,shirt)=>{const m=[lerp(sh[0],e[0],o.longSleeve?.97:.58),lerp(sh[1],e[1],o.longSleeve?.97:.58)];seg(c,m,e,4,3.6,P.skin);seg(c,e,h,3.6,3,o.longSleeve?shirt:P.skin);if(o.sleeveless)dot(c,sh,3.4*bulk,P.skin);else seg(c,sh,m,7*bulk,o.longSleeve?4.4:5.8*bulk,shirt);dot(c,h,o.bigFists?3.9:3.3,o.gloves||P.skin)};
  const drawLeg=(P,k,f,S,pc,shc)=>{seg(c,hip,k,7.6*bulk,5.6*Math.sqrt(bulk),pc);seg(c,k,f,5.4,4,pc);
    const fx=Math.cos(S),fy=-Math.sin(S),dn=[Math.sin(S),Math.cos(S)],heel=[f[0]-fx*2.4,f[1]-fy*2.4],toe=[f[0]+fx*6.6,f[1]+fy*6.6];
    seg(c,[heel[0]-dn[0]*.4,heel[1]-dn[1]*.4],[toe[0]-dn[0]*.2,toe[1]-dn[1]*.2],5.4,4,shc);
    seg(c,[heel[0]+dn[0]*2,heel[1]+dn[1]*2],[toe[0]+dn[0]*1.6,toe[1]+dn[1]*1.6],1.7,1.4,P.sole||P.pantsD)};
  const CL=(o.style||save.bodyStyle)==='classic';
  const L2=(a,b,w,col)=>{c.strokeStyle=col;c.lineWidth=w;c.lineCap='round';c.beginPath();c.moveTo(a[0],a[1]);c.lineTo(b[0],b[1]);c.stroke()};
  const drawScarf=(P,mono_,backPass)=>{if(!o.scarf||mono_)return;
    const sc=o.scarf,scd=o.scarfD||sc,vel=o.velX||0;
    const wind=-Math.min(18,Math.abs(vel)*.035)-4;
    const w1=Math.sin(t*13+x*.04)*2.8,w2=Math.cos(t*10+x*.05)*3.4;
    if(backPass){
      c.strokeStyle=scd;c.lineWidth=3.6;c.lineCap='round';c.beginPath();
      c.moveTo(neck[0]-pf[0]*2,neck[1]+1);
      c.quadraticCurveTo(neck[0]+wind*.6-4,neck[1]+4+w1,neck[0]+wind*1.3-11,neck[1]+9+w2);
      c.stroke();
      c.strokeStyle=sc;c.lineWidth=3.1;c.beginPath();
      c.moveTo(neck[0]-pf[0]*1.5,neck[1]+.5);
      c.quadraticCurveTo(neck[0]+wind*.5-3,neck[1]+1-w1*.8,neck[0]+wind*1.15-9,neck[1]+4-w2*.8);
      c.stroke();
    }else{
      seg(c,[neck[0]-pf[0]*4.5,neck[1]+.5],[neck[0]+pf[0]*4.5,neck[1]+1.5],4.4,4.2,sc);
      seg(c,[neck[0]-pf[0]*3.8,neck[1]+2.2],[neck[0]+pf[0]*3.6,neck[1]+2.8],2.4,2.2,scd);
    }};
  const drawEye=(P,mono_)=>{if(mono_)return;
    const ex=head[0]+3.1,ey=head[1]-.4;
    c.save();c.translate(ex,ey);c.rotate(a2*.45);
    c.fillStyle=o.eyeCol||'#f4f7ff';
    c.beginPath();c.moveTo(-2.6,-1.3);c.lineTo(2.7,-.2);c.lineTo(1.8,1.5);c.lineTo(-2.1,1.0);c.closePath();c.fill();
    c.restore()};
  const drawWraps=(P,mono_)=>{if(!o.wraps||mono_)return;
    const wc=o.wrapCol||'#e4dccf';
    const wrapLimb=(e,h)=>{const p1=[lerp(e[0],h[0],.55),lerp(e[1],h[1],.55)],p2=[lerp(e[0],h[0],.88),lerp(e[1],h[1],.88)];
      seg(c,p1,p2,3.9,3.5,wc)};
    wrapLimb(be,bh);wrapLimb(fe,fh)};
  const figClassic=(P,mono_)=>{if(o.back)o.back(c,J,P,mono_);const w=3.1;
    drawScarf(P,mono_,true);
    const arm=(e,h,shirt)=>{const m=[lerp(sh[0],e[0],o.sleeveless?.05:.6),lerp(sh[1],e[1],o.sleeveless?.05:.6)];L2(m,e,w,P.skin);L2(e,h,w,o.longSleeve?shirt:P.skin);L2(sh,m,w+.3,shirt);dot(c,h,o.bigFists?3.2:2.5,o.gloves||P.skin)};
    const legC=(k,f,S,pc,shc)=>{L2(hip,k,w+.2,pc);L2(k,f,w+.2,pc);const fx=Math.cos(S),fy=-Math.sin(S);L2([f[0]-fx*1,f[1]-fy*1],[f[0]+fx*4.6,f[1]+fy*4.6],w+.3,shc)};
    if(o.acc==='coat'){c.fillStyle=P.shirtD;c.beginPath();c.moveTo(sh[0]-pf[0]*2,sh[1]);c.lineTo(hip[0]-pf[0]*2,hip[1]);c.quadraticCurveTo(hip[0]-8-flut*2,hip[1]+12,hip[0]-11-flut*4,hip[1]+22);c.lineTo(hip[0]-2,hip[1]+14);c.closePath();c.fill()}
    arm(be,bh,P.shirtD);legC(bk,bf,po.bS,P.pantsD,P.shoeD);
    c.strokeStyle=P.shirt;c.lineWidth=(w+.6)*bulk;c.lineCap='round';c.beginPath();c.moveTo(...hip);c.quadraticCurveTo(2*mid[0]-(hip[0]+neck[0])/2,2*mid[1]-(hip[1]+neck[1])/2,...neck);c.stroke();
    legC(fk,ff,po.fS,P.pants,P.shoe);
    dot(c,head,6.6,P.skin);
    drawEye(P,mono_);
    drawScarf(P,mono_,false);
    if(o.acc==='hood'){c.fillStyle=P.shirtD;c.beginPath();c.ellipse(head[0]-1.2,head[1]-.6,7.8,8.4,a2,PI*.62,PI*2.08);c.fill()}
    if(o.acc==='beanie'){c.fillStyle=P.shirtD;c.beginPath();c.ellipse(head[0]-.4,head[1]-2.2,6.9,6.4,a2,PI,PI*2);c.fill();seg(c,[head[0]-7,head[1]-2],[head[0]+6.6,head[1]-2.4],2.2,2.2,P.shirt)}
    if(o.acc==='cap'){c.fillStyle=P.shirtD;c.beginPath();c.ellipse(head[0],head[1]-2.6,6.7,5.6,a2,PI,PI*2);c.fill();seg(c,[head[0]+3,head[1]-3.4],[head[0]+10.5,head[1]-2.2],2.2,1.5,P.shirtD)}
    if(o.mid)o.mid(c,J,P,mono_);arm(fe,fh,P.shirt);drawWraps(P,mono_);if(o.front)o.front(c,J,P,mono_)};
  const fig=(P,mono_)=>{if(CL)return figClassic(P,mono_);
    if(o.back)o.back(c,J,P,mono_);
    drawScarf(P,mono_,true);
    if(o.acc==='coat'){c.fillStyle=P.shirtD;c.beginPath();c.moveTo(sh[0]-pf[0]*4,sh[1]-pf[1]*4);c.lineTo(hip[0]-pf[0]*5,hip[1]-pf[1]*5);
      c.quadraticCurveTo(hip[0]-10-flut*2,hip[1]+12,hip[0]-14-flut*4,hip[1]+22);c.lineTo(hip[0]-3,hip[1]+16);c.lineTo(hip[0]+pf[0]*3,hip[1]+pf[1]*3);c.closePath();c.fill()}
    drawArm(P,be,bh,P.shirtD);
    drawLeg(P,bk,bf,po.bS,P.pantsD,P.shoeD);
    seg(c,hip,mid,9.4*bulk,11*bulk,P.shirtD);seg(c,mid,sh,11*bulk,12.6*bulk,P.shirtD);
    if(!mono_)seg(c,[hip[0]+pf[0]*1.3,hip[1]+pf[1]*1.3],[sh[0]+pf[0]*1.5,sh[1]+pf[1]*1.5],6.4*bulk,9.4*bulk,P.shirt);
    seg(c,[hip[0]-pf[0]*4.2*bulk,hip[1]-pf[1]*4.2*bulk],[hip[0]+pf[0]*4.2*bulk,hip[1]+pf[1]*4.2*bulk],3.8,3.8,P.pants);
    drawLeg(P,fk,ff,po.fS,P.pants,P.shoe);
    seg(c,[sh[0]+sx*1,sh[1]-cy*1],head,3.8,3.2,P.skin);
    c.fillStyle=P.skin;c.beginPath();c.ellipse(head[0],head[1],6.3,7.2,a2,0,7);c.fill();
    drawEye(P,mono_);
    drawScarf(P,mono_,false);
    if(o.acc==='hood'){c.fillStyle=P.shirtD;c.beginPath();c.ellipse(head[0]-1.2,head[1]-.6,7.8,8.4,a2,PI*.62,PI*2.08);c.fill()}
    if(o.acc==='beanie'){c.fillStyle=P.shirtD;c.beginPath();c.ellipse(head[0]-.4,head[1]-2.2,6.9,6.4,a2,PI,PI*2);c.fill();seg(c,[head[0]-7,head[1]-2],[head[0]+6.6,head[1]-2.4],2.4,2.4,P.shirt)}
    if(o.acc==='cap'){c.fillStyle=P.shirtD;c.beginPath();c.ellipse(head[0],head[1]-2.6,6.7,5.6,a2,PI,PI*2);c.fill();seg(c,[head[0]+3,head[1]-3.4],[head[0]+10.5,head[1]-2.2],2.4,1.6,P.shirtD)}
    if(o.mid)o.mid(c,J,P,mono_);
    drawArm(P,fe,fh,P.shirt);drawWraps(P,mono_);if(o.front)o.front(c,J,P,mono_)};
  if(o.rim!==false){const rc=o.rimC||RIMS[o.rimKey]||'rgba(170,185,235,.9)';c.save();c.translate(-1.15,-1.05);c.globalAlpha*=.55;fig(mono(rc),true);c.restore()}
  if(o.glow){c.shadowColor=o.glow;c.shadowBlur=9}
  fig(pal,false);c.shadowBlur=0;
  if(o.acc==='band'){const a=[head[0]-6.4,head[1]-1.8],b=[head[0]+6.4,head[1]-1.8];seg(c,a,b,2.6,2.6,'#d9443f');
    const tw=Math.sin(t*14+x*.1)*2;seg(c,a,[a[0]-6,a[1]+2+tw],2,1.2,'#d9443f');seg(c,a,[a[0]-9,a[1]+5-tw],1.6,.8,'#b83632')}
  if(o.facets){c.strokeStyle='rgba(255,255,255,.7)';c.lineWidth=.9;c.beginPath();c.moveTo(hip[0]+pf[0]*2,hip[1]-3);c.lineTo(sh[0]-pf[0]*2,sh[1]+4);c.moveTo(sh[0]+pf[0]*3,sh[1]+2);c.lineTo(lerp(hip[0],sh[0],.5),lerp(hip[1],sh[1],.5));
    c.moveTo(head[0]-3,head[1]-4);c.lineTo(head[0]+2,head[1]+3);c.stroke()}
  if(o.armor){c.fillStyle=o.armor;c.beginPath();c.ellipse(sh[0]-pf[0]*.5,sh[1]+.5,6.8,4.6,a2,PI*.95,PI*2.15);c.fill();
    c.strokeStyle='rgba(255,255,255,.45)';c.lineWidth=1;c.beginPath();c.ellipse(sh[0]-pf[0]*.5,sh[1]+.5,5.2,3.2,a2,PI*1.1,PI*1.8);c.stroke();
    seg(c,[hip[0]+pf[0]*2,hip[1]-2],[sh[0]+pf[0]*3,sh[1]+3],1.8,1.8,o.armor);drawArm(pal,fe,fh,pal.shirt)}
  if(o.glow){c.shadowColor=o.glow;c.shadowBlur=12}
  if(o.weapon){const dx=Math.sin(po.wA),dy=Math.cos(po.wA);const L={pipe:28,knife:10,sword:38,glass:36}[o.weapon]||20;
    if(o.weapon==='pipe'){seg(c,[fh[0]-dx*3,fh[1]-dy*3],[fh[0]+dx*L,fh[1]+dy*L],3.6,3.2,'#8d939c');seg(c,[fh[0]-dx*2+.6,fh[1]-dy*2],[fh[0]+dx*L*.9,fh[1]+dy*L*.9],1,1,'rgba(255,255,255,.35)')}
    else if(o.weapon==='sword'){
     seg(c,[fh[0]-dx*5,fh[1]-dy*5],[fh[0]+dx*5,fh[1]+dy*5],3,3,'#58404a');
     seg(c,[fh[0]+dx*5-dy*4,fh[1]+dy*5+dx*4],[fh[0]+dx*5+dy*4,fh[1]+dy*5-dx*4],2,2,'#d5ac72');
     seg(c,[fh[0]+dx*6,fh[1]+dy*6],[fh[0]+dx*L,fh[1]+dy*L],4,1,'#f0e7d7');
    }
    else if(o.weapon==='knife'){seg(c,[fh[0]-dx*2,fh[1]-dy*2],[fh[0]+dx*3,fh[1]+dy*3],2.6,2.6,'#3a2a22');c.fillStyle='#eef3f8';c.beginPath();c.moveTo(fh[0]+dx*3-dy*1.6,fh[1]+dy*3+dx*1.6);c.lineTo(fh[0]+dx*12,fh[1]+dy*12);c.lineTo(fh[0]+dx*3+dy*1.2,fh[1]+dy*3-dx*1.2);c.fill()}
    else{c.globalAlpha*=.45;seg(c,fh,[fh[0]+dx*L,fh[1]+dy*L],5.5,2,'#7fe7ff');c.globalAlpha/=.45;c.fillStyle='#e8fdff';c.beginPath();c.moveTo(fh[0]-dy*1.8,fh[1]+dx*1.8);c.lineTo(fh[0]+dx*L,fh[1]+dy*L);c.lineTo(fh[0]+dy*1.2,fh[1]-dx*1.2);c.fill()}}
  c.shadowBlur=0;
  if(o.halo){c.strokeStyle=o.halo;c.lineWidth=1.6;c.beginPath();c.ellipse(head[0],head[1]-11,6,2,0,0,7);c.stroke()}
  if(o.out){const W2=p=>{const r=bodyXf(p,J);return[x+r[0]*fsx,y+r[1]*fsy]};for(const k of['fh','bh','ff','bf','bk','head'])o.out[k]=W2(J[k])}
  c.restore()}
/* ================= MOVES ================= */
const MOVES={
  jab:{dur:.20,a:[.055,.115],dmg:8,kb:90,reach:38,w:'jabW',h:'jabH',f:'jabF',lunge:68},
  cross:{dur:.25,a:[.075,.145],dmg:11,kb:125,reach:40,w:'crossW',h:'crossH',f:'crossF',lunge:88},
  hook:{dur:.28,a:[.09,.17],dmg:13,kb:155,reach:37,w:'hookW',h:'hookH',f:'hookF',lunge:68},
  backfist:{dur:.38,a:[.13,.21],dmg:19,kb:315,reach:44,w:'bfW',h:'bfH',f:'bfF',spin:true,lunge:98,heavy:true},
  uppercut:{dur:.42,a:[.11,.21],dmg:16,kb:55,up:550,reach:36,w:'upW',h:'upH',f:'upF',lunge:46,heavy:true,launch:true},
  front:{dur:.28,a:[.085,.16],dmg:10,kb:165,reach:48,w:'frontW',h:'frontH',f:'frontF',lunge:36},
  heel:{dur:.33,a:[.105,.19],dmg:13,kb:185,reach:50,w:'heelW',h:'heelH',f:'heelF',lunge:46},
  round:{dur:.46,a:[.15,.26],dmg:22,kb:410,reach:56,w:'roundW',h:'roundH',f:'roundF',spin:true,lunge:68,heavy:true},
  bodyStraight:{dur:.25,a:[.07,.14],dmg:12,kb:95,reach:44,w:'bodyW',h:'bodyH',f:'bodyF',lunge:90},
  overhand:{dur:.39,a:[.135,.22],dmg:19,kb:265,reach:45,airReach:106,w:'overW',h:'overH',f:'overF',lunge:80,heavy:true},
  snapKick:{dur:.26,a:[.07,.145],dmg:13,kb:100,reach:45,w:'snapW',h:'snapH',f:'snapF',lunge:56},
  sideKick:{dur:.33,a:[.11,.195],dmg:17,kb:135,reach:57,w:'sideW',h:'sideH',f:'sideF',lunge:76},
  axeKick:{dur:.45,a:[.165,.27],dmg:20,kb:175,reach:45,w:'axeW',h:'axeH',f:'axeF',lunge:40,knock:true,groundedHit:true,heavy:true},
  sweep:{dur:.42,a:[.115,.23],dmg:13,kb:75,knock:true,reach:54,w:'sweepW',h:'sweepH',f:'sweepF',lunge:26,heavy:true},
  flyingKnee:{dur:.38,a:[.10,.20],dmg:17,kb:130,up:460,reach:44,w:'kneeW',h:'kneeH',f:'kneeF',lunge:115,heavy:true,launch:true},
  palmStrike:{dur:.42,a:[.12,.22],dmg:21,kb:380,reach:50,w:'palmW',h:'palmH',f:'palmF',lunge:95,heavy:true,blast:true},
  tornadoKick:{dur:.48,a:[.15,.26],dmg:24,kb:360,up:260,reach:58,w:'tornadoW',h:'tornadoH',f:'tornadoF',spin:true,lunge:88,heavy:true}
};
const CHAINS={
  p:{quick:['jab','cross','hook','bodyStraight','backfist'],delayed:['jab','cross','uppercut','overhand']},
  k:{quick:['front','heel','snapKick','sideKick','round'],delayed:['front','heel','sweep','axeKick']},
  pk:{quick:['jab','front','flyingKnee','palmStrike','tornadoKick'],delayed:['jab','front','flyingKnee','palmStrike']}
};
const WEAPON_STYLES={
 katana:{
  title:'Katana',quick:['drawCut','returnCut','risingCut','crescentCut'],
  delayed:['drawCut','returnCut','cleave','crescentCut'],
  mixed:['drawCut','front','risingCut','crescentCut'],dash:'passCut',counter:'flashDraw',air:'fallingEdge',
  tip:'Draw Cut → Return Cut → Rising Cut → Crescent Cut. Pause after two strikes for a heavy Cleave. Strike out of a dodge for Passing Cut, or after a perfect dodge for Flash Draw.'
 },
 dual:{
  title:'Twin blades',quick:['twinJab','twinFlurry','twinCross','twinSpiral'],
  delayed:['twinJab','twinFlurry','twinRake','twinSpiral'],
  mixed:['twinJab','front','twinCross','twinSpiral'],dash:'twinRush',counter:'twinReversal',air:'twinDive',
  tip:'Close the gap. Flurry and Spiral hit twice. Pause after two strikes for a low Rake, or dash into Twin Rush to land both blades.'
 },
 rope:{
  title:'Rope dart',quick:['dartCast','dartReel','dartHook','dartWhirl'],
  delayed:['dartCast','dartReel','dartSnare','dartWhirl'],
  mixed:['dartCast','front','dartHook','dartWhirl'],dash:'dartSkip',counter:'dartSnap',air:'dartDive',
  tip:'Hit with the far end of the line for a tip bonus. The second strike reels ordinary enemies toward you. Pause after two strikes for a low Snare.'
 },
 staff:{
  title:'Staff and maul',quick:['staffThrust','staffBack','staffLift','staffWheel'],
  delayed:['staffThrust','staffBack','staffCrush','staffWheel'],
  mixed:['staffThrust','front','staffLift','staffWheel'],dash:'staffVault',counter:'staffReversal',air:'staffFall',
  tip:'Back Sweep and Wheel hit on both sides. Pause after two strikes for Skullbreaker, a heavy armor-breaking blow.'
 },
 nunchaku:{
  title:'Nunchucks',quick:['chainWhip','chainReturn','chainFlurry','chainBreaker'],
  delayed:['chainWhip','chainReturn','chainLift','chainBreaker'],
  mixed:['chainWhip','front','chainLift','chainBreaker'],dash:'chainRush',counter:'chainSnap',air:'chainFall',
  tip:'Never stop spinning. Figure Eight hits twice. Pause after two strikes for a rising launcher.'
 },
 sai:{
  title:'Sai',quick:['saiThrust','saiCross','saiRake','saiLance'],
  delayed:['saiThrust','saiCross','saiToss','saiLance'],
  mixed:['saiThrust','front','saiToss','saiLance'],dash:'saiSlip',counter:'saiCatch',air:'saiStoop',
  tip:'Fast, exact thrusts. Pause after two strikes to hook a foe and throw it overhead.'
 },
 fans:{
  title:'War fans',quick:['fanCut','fanSweep','fanDance','fanBloom'],
  delayed:['fanCut','fanSweep','fanGust','fanBloom'],
  mixed:['fanCut','front','fanDance','fanBloom'],dash:'fanGlide',counter:'fanFold',air:'fanFall',
  tip:'Fan Dance spins and hits both sides twice. Pause after two strikes for a wide gust.'
 },
 axes:{
  title:'Double axes',quick:['axeChop','axeCross','axeWheel','axeQuake'],
  delayed:['axeChop','axeCross','axeHeave','axeQuake'],
  mixed:['axeChop','front','axeHeave','axeQuake'],dash:'axeCharge',counter:'axeHook',air:'axeDrop',
  tip:'Slow and brutal. Axe Wheel hits both sides twice. Pause after two strikes to heave a foe into the air.'
 },
 sickle:{
  title:'Chain sickle',quick:['ballCast','ballArc','ballReel','ballOrbit'],
  delayed:['ballCast','ballArc','sickleRise','ballOrbit'],
  mixed:['ballCast','front','ballReel','ballOrbit'],dash:'sickleRush',counter:'sickleHook',air:'ballDrop',
  tip:'Strike from far out with the iron ball, then reel ordinary foes into the sickle. Pause after two strikes for a rising cut.'
 }
};
const WEAPON_MOVES={
 drawCut:       {label:'Draw Cut',          kind:'katana',dur:.25,a:[.072,.145],dmg:10,kb:105,reach:53,lunge:85},
 returnCut:     {label:'Return Cut',        kind:'katana',dur:.27,a:[.083,.155],dmg:13,kb:130,reach:55,lunge:78},
 risingCut:     {label:'Rising Cut',        kind:'katana',dur:.36,a:[.106,.20],dmg:16,kb:85,reach:52,lunge:65,up:420,launch:true},
 crescentCut:   {label:'Crescent Cut',      kind:'katana',dur:.43,a:[.143,.25],dmg:23,kb:320,reach:67,lunge:99,spin:true,heavy:true},
 cleave:        {label:'Cleave',            kind:'katana',dur:.48,a:[.19,.29],dmg:26,kb:190,reach:60,lunge:61,heavy:true,groundedHit:true},
 passCut:       {label:'Passing Cut',       kind:'katana',dur:.31,a:[.083,.19],dmg:16,kb:230,reach:68,lunge:215},
 flashDraw:     {label:'Flash Draw',        kind:'katana',dur:.36,a:[.095,.20],dmg:19,kb:300,reach:74,lunge:163,heavy:true},
 fallingEdge:   {label:'Falling Edge',      kind:'katana',dur:.30,a:[.07,.24],dmg:20,kb:245,reach:59,lunge:260,heavy:true,air:true},
 twinJab:       {label:'Split Jab',         kind:'dual',dur:.20,a:[.056,.114],dmg:8,kb:80,reach:41,lunge:120},
 twinFlurry:    {label:'Twin Flurry',       kind:'dual',dur:.31,a:[.071,.125],second:[.162,.232],dmg:8,kb:62,reach:47,lunge:118},
 twinCross:     {label:'Cross Cut',         kind:'dual',dur:.28,a:[.096,.174],dmg:15,kb:145,reach:50,lunge:118},
 twinSpiral:    {label:'Blade Spiral',      kind:'dual',dur:.41,a:[.115,.17],second:[.218,.30],dmg:12,kb:125,reach:51,lunge:122,spin:true,lastHeavy:true},
 twinRake:      {label:'Low Rake',          kind:'dual',dur:.38,a:[.122,.205],dmg:19,kb:140,reach:58,lunge:105,groundedHit:true,knock:true},
 twinRush:      {label:'Twin Rush',         kind:'dual',dur:.35,a:[.060,.115],second:[.145,.22],dmg:9,kb:85,reach:49,lunge:205},
 twinReversal:  {label:'Twin Reversal',     kind:'dual',dur:.35,a:[.071,.13],second:[.17,.24],dmg:10,kb:110,reach:55,lunge:169,lastHeavy:true},
 twinDive:      {label:'Twin Dive',         kind:'dual',dur:.30,a:[.052,.11],second:[.133,.245],dmg:11,kb:115,reach:44,lunge:340,air:true,lastHeavy:true},
 dartCast:      {label:'Dart Cast',         kind:'rope',dur:.33,a:[.12,.205],dmg:11,kb:83,reach:93,lunge:25,tip:true},
 dartReel:      {label:'Reel In',           kind:'rope',dur:.32,a:[.096,.184],dmg:12,kb:220,reach:97,lunge:22,pull:true},
 dartHook:      {label:'Hook Lift',         kind:'rope',dur:.36,a:[.13,.223],dmg:14,kb:79,reach:82,lunge:30,up:360,tip:true},
 dartWhirl:     {label:'Orbit Lash',        kind:'rope',dur:.45,a:[.159,.27],dmg:20,kb:270,reach:98,rear:45,lunge:20,spin:true,heavy:true,tip:true},
 dartSnare:     {label:'Low Snare',         kind:'rope',dur:.42,a:[.151,.24],dmg:18,kb:195,reach:104,lunge:20,pull:true,knock:true,groundedHit:true},
 dartSkip:      {label:'Skipping Lash',     kind:'rope',dur:.32,a:[.093,.184],dmg:14,kb:100,reach:94,lunge:132,tip:true},
 dartSnap:      {label:'Snapback',          kind:'rope',dur:.37,a:[.109,.22],dmg:17,kb:250,reach:104,lunge:62,pull:true,heavy:true},
 dartDive:      {label:'Diving Lash',       kind:'rope',dur:.34,a:[.08,.26],dmg:17,kb:230,reach:89,lunge:140,heavy:true,tip:true,air:true},
 staffThrust:   {label:'Staff Thrust',      kind:'staff',dur:.27,a:[.088,.166],dmg:12,kb:115,reach:68,lunge:66},
 staffBack:     {label:'Back Sweep',        kind:'staff',dur:.33,a:[.117,.209],dmg:13,kb:180,reach:61,rear:55,lunge:50},
 staffLift:     {label:'Vaulting Lift',     kind:'staff',dur:.39,a:[.13,.23],dmg:16,kb:95,reach:61,lunge:88,up:440,launch:true},
 staffWheel:    {label:'Staff Wheel',       kind:'staff',dur:.46,a:[.169,.28],dmg:22,kb:275,reach:80,rear:76,lunge:52,spin:true,heavy:true},
 staffCrush:    {label:'Skullbreaker',      kind:'staff',dur:.49,a:[.19,.30],dmg:26,kb:240,reach:69,lunge:38,heavy:true,plateDamage:1.5,groundedHit:true},
 staffVault:    {label:'Vault Strike',      kind:'staff',dur:.37,a:[.099,.2],dmg:18,kb:120,reach:64,lunge:165,up:290,launch:true},
 staffReversal: {label:'Staff Reversal',    kind:'staff',dur:.39,a:[.113,.215],dmg:21,kb:275,reach:69,rear:56,lunge:79,heavy:true,plateDamage:1.25},
 staffFall:     {label:'Falling Staff',     kind:'staff',dur:.31,a:[.065,.24],dmg:20,kb:220,reach:58,rear:42,lunge:145,heavy:true,plateDamage:1.25,air:true},
 chainWhip:     {label:'Chain Whip',        kind:'nunchaku',dur:.24,a:[.064,.125],dmg:9,kb:90,reach:49,lunge:85},
 chainReturn:   {label:'Return Whip',       kind:'nunchaku',dur:.25,a:[.07,.135],dmg:10,kb:100,reach:50,lunge:75},
 chainFlurry:   {label:'Figure Eight',      kind:'nunchaku',dur:.36,a:[.075,.135],second:[.18,.25],dmg:9,kb:70,reach:50,lunge:95},
 chainLift:     {label:'Rising Chain',      kind:'nunchaku',dur:.38,a:[.11,.20],dmg:16,kb:80,reach:49,lunge:60,up:420,launch:true},
 chainBreaker:  {label:'Chain Breaker',     kind:'nunchaku',dur:.44,a:[.15,.25],dmg:22,kb:300,reach:56,lunge:105,heavy:true},
 chainRush:     {label:'Rolling Rush',      kind:'nunchaku',dur:.34,a:[.06,.12],second:[.15,.225],dmg:9,kb:95,reach:52,lunge:195},
 chainSnap:     {label:'Snap Counter',      kind:'nunchaku',dur:.36,a:[.09,.19],dmg:19,kb:280,reach:60,lunge:150,heavy:true},
 chainFall:     {label:'Falling Chain',     kind:'nunchaku',dur:.30,a:[.07,.24],dmg:18,kb:230,reach:50,lunge:240,heavy:true,air:true},
 saiThrust:     {label:'Prong Thrust',      kind:'sai',dur:.21,a:[.056,.112],dmg:9,kb:80,reach:45,lunge:110},
 saiCross:      {label:'Reverse Thrust',    kind:'sai',sw:'b',dur:.23,a:[.063,.122],dmg:10,kb:105,reach:49,lunge:125},
 saiRake:       {label:'Double Rake',       kind:'sai',dur:.32,a:[.072,.128],second:[.165,.235],dmg:9,kb:80,reach:47,lunge:110},
 saiToss:       {label:'Hook and Throw',    kind:'sai',dur:.40,a:[.115,.205],dmg:17,kb:-40,reach:45,lunge:60,up:460,launch:true},
 saiLance:      {label:'Twin Lance',        kind:'sai',dur:.42,a:[.135,.23],dmg:22,kb:320,reach:58,lunge:190,spin:true,heavy:true},
 saiSlip:       {label:'Slipping Thrust',   kind:'sai',dur:.32,a:[.066,.155],dmg:16,kb:190,reach:56,lunge:220},
 saiCatch:      {label:'Catch and Drive',   kind:'sai',dur:.36,a:[.07,.13],second:[.17,.245],dmg:11,kb:140,reach:52,lunge:150,lastHeavy:true},
 saiStoop:      {label:'Stooping Prongs',   kind:'sai',dur:.29,a:[.06,.24],dmg:19,kb:200,reach:47,lunge:300,heavy:true,air:true},
 fanCut:        {label:'Open Fan',          kind:'fans',dur:.22,a:[.06,.118],dmg:9,kb:80,reach:45,lunge:100},
 fanSweep:      {label:'Fan Sweep',         kind:'fans',sw:'b',dur:.24,a:[.066,.126],dmg:10,kb:95,reach:46,lunge:95},
 fanDance:      {label:'Fan Dance',         kind:'fans',dur:.44,a:[.10,.165],second:[.23,.31],dmg:10,kb:110,reach:51,rear:42,lunge:105,whirl:true},
 fanGust:       {label:'Folding Gust',      kind:'fans',dur:.47,a:[.165,.265],dmg:15,kb:330,reach:88,lunge:20,heavy:true},
 fanBloom:      {label:'Night Bloom',       kind:'fans',dur:.44,a:[.14,.235],dmg:21,kb:240,up:240,reach:52,lunge:115,heavy:true},
 fanGlide:      {label:'Gliding Cut',       kind:'fans',dur:.34,a:[.062,.12],second:[.15,.225],dmg:9,kb:85,reach:50,lunge:200},
 fanFold:       {label:'Folding Counter',   kind:'fans',dur:.37,a:[.095,.20],dmg:18,kb:290,reach:57,rear:40,lunge:120,whirl:true,heavy:true},
 fanFall:       {label:'Falling Petal',     kind:'fans',dur:.31,a:[.055,.115],second:[.14,.25],dmg:11,kb:115,reach:47,lunge:250,air:true,lastHeavy:true},
 axeChop:       {label:'Chop',              kind:'axes',dur:.33,a:[.115,.195],dmg:15,kb:150,reach:48,lunge:95},
 axeCross:      {label:'Cross Chop',        kind:'axes',sw:'b',dur:.34,a:[.118,.20],dmg:16,kb:165,reach:49,lunge:100},
 axeWheel:      {label:'Axe Wheel',         kind:'axes',dur:.52,a:[.14,.205],second:[.27,.355],dmg:14,kb:170,reach:55,rear:46,lunge:75,whirl:true,lastHeavy:true},
 axeHeave:      {label:'Heave',             kind:'axes',dur:.48,a:[.155,.25],dmg:22,kb:85,reach:48,lunge:55,up:460,launch:true,heavy:true},
 axeQuake:      {label:'Roofbreaker',       kind:'axes',dur:.58,a:[.215,.325],dmg:31,kb:260,reach:58,lunge:120,heavy:true,plateDamage:1.3,groundedHit:true},
 axeCharge:     {label:'Bull Rush',         kind:'axes',dur:.40,a:[.10,.21],dmg:20,kb:300,reach:52,lunge:230,heavy:true},
 axeHook:       {label:'Hooking Counter',   kind:'axes',dur:.42,a:[.12,.225],dmg:23,kb:290,reach:58,lunge:120,heavy:true,plateDamage:1.25},
 axeDrop:       {label:'Double Drop',       kind:'axes',dur:.33,a:[.08,.26],dmg:23,kb:230,reach:50,lunge:150,heavy:true,plateDamage:1.25,air:true},
 ballCast:      {label:'Ball Cast',         kind:'sickle',dur:.34,a:[.12,.205],dmg:11,kb:85,reach:88,lunge:28,tip:true},
 ballArc:       {label:'Falling Moon',      kind:'sickle',dur:.36,a:[.13,.215],dmg:13,kb:110,reach:84,lunge:30,tip:true,groundedHit:true},
 ballReel:      {label:'Reel and Reap',     kind:'sickle',dur:.38,a:[.10,.17],second:[.215,.295],dmg:9,kb:200,reach:90,lunge:26,pull:true},
 sickleRise:    {label:'Rising Sickle',     kind:'sickle',sw:'b',dur:.40,a:[.125,.215],dmg:17,kb:75,reach:50,lunge:90,up:420,launch:true},
 ballOrbit:     {label:'Iron Orbit',        kind:'sickle',dur:.48,a:[.165,.285],dmg:21,kb:270,reach:92,rear:60,lunge:20,whirl:true,heavy:true,tip:true},
 sickleRush:    {label:'Reaping Rush',      kind:'sickle',sw:'b',dur:.34,a:[.085,.185],dmg:16,kb:190,reach:55,lunge:225},
 sickleHook:    {label:'Hook Counter',      kind:'sickle',dur:.38,a:[.115,.225],dmg:18,kb:250,reach:96,lunge:50,pull:true,heavy:true},
 ballDrop:      {label:'Meteor Chain',      kind:'sickle',dur:.33,a:[.08,.25],dmg:18,kb:220,reach:80,lunge:140,heavy:true,tip:true,air:true}
};
const TAU=PI*2;
/* Key poses each weapon strike passes through (first = wind-up). whirl: a full turn during the strike. */
const N2=[.35,2.6],T2={two:1,tw:5},S2={two:1,tw:12};
const WEAPON_PATHS={
 drawCut:[Q('back',-.15,-.25,[2.6,3.3],N2,4.1,0,T2),Q('lunge',.55,.3,[1.25,1.15],N2,1.12,0,T2)],
 returnCut:[Q('crouch',.5,.3,[.1,-.35],N2,-1.4,0,T2),Q('wide',0,-.25,[1.95,2.05],N2,2.55,0,T2)],
 risingCut:[Q('crouch',.75,.4,[-.3,-.5],N2,-1.6,0,T2),Q('up',-.15,-.4,[2.75,3.0],N2,3.2,0,{...T2,lift:6})],
 crescentCut:[Q('crouch',.35,.3,[-.7,.2],N2,1.4),Q('wide',.2,.1,[1.6,1.6],[-1.3,-1.2],1.65)],
 cleave:[Q('leap',-.3,-.5,[3.0,3.6],N2,4.6,0,{...T2,lift:12}),Q('deep',.95,.45,[1.25,1.1],N2,1.3,0,T2)],
 passCut:[Q('crouch',.65,.35,[-.5,-.2],N2,-1.2,0,T2),Q('deep',.85,.1,[1.6,1.6],N2,1.75,0,T2)],
 flashDraw:[Q('kneel',.5,.4,[.2,-.3],[.3,-.2],-1.3),Q('deep',.3,-.1,[2.1,2.2],[-1.2,-1.4],2.4)],
 fallingEdge:[Q('leap',-.3,-.4,[2.9,3.6],N2,4.5,0,{...T2,g:0}),Q('leap',1.0,.4,[1.2,1.0],N2,.95,0,{...T2,g:0})],
 twinJab:[Q('guard',.15,-.1,[-.4,1.7],[.6,2.2],1.8,1.4),Q('lunge',.5,.15,[1.55,1.55],[-.3,1.6],1.5,1.2)],
 twinFlurry:[Q('guard',.3,.1,[2.4,3.1],[-1.0,.5],3.6,-1.2),Q('lunge',.5,.2,[1.3,1.2],[-.7,1.0],1.0,.6),Q('lunge',.6,.1,[-.5,1.2],[1.5,1.7],.6,2.1)],
 twinCross:[Q('up',-.2,-.35,[2.7,3.3],[2.5,3.1],3.8,3.5,{lift:5}),Q('lunge',.65,.35,[1.25,1.05],[1.0,.85],.95,.75)],
 twinSpiral:[Q('crouch',.25,.2,[1.2,1.6],[-1.0,-1.2],1.6,-1.5),Q('wide',.1,0,[1.6,1.6],[-1.55,-1.6],1.6,-1.6),Q('deep',.6,.2,[1.5,1.5],[1.2,1.35],1.35,1.7)],
 twinRake:[Q('crouch',.55,.35,[2.6,3.0],[2.4,2.8],3.3,3.0),Q('kneel',.85,.35,[.7,.6],[.35,.2],.75,.4)],
 twinRush:[Q('crouch',.6,.3,[-.6,1.0],[.9,2.2],1.2,1.6),Q('deep',.9,.1,[1.55,1.55],[-.9,.2],1.55,.4),Q('deep',.8,.15,[-.7,.4],[1.55,1.6],.4,1.6)],
 twinReversal:[Q('crouch',.35,.4,[.5,-.4],[.7,2.4],-1.0,2.6),Q('wide',.05,-.2,[1.9,2.1],[-.4,1.3],2.5,1.2),Q('deep',.7,.2,[-.8,-.4],[1.5,1.5],-.8,1.35)],
 twinDive:[Q('leap',.2,-.2,[2.6,3.2],[2.3,2.9],3.7,3.4,{g:0}),Q('leap',.9,.2,[1.35,1.3],[.2,1.4],1.2,1.3,{g:0}),Q('leap',1.1,.2,[-.4,.6],[1.35,1.3],.4,1.15,{g:0})],
 dartCast:[Q('back',-.25,-.2,[-.7,.5],[.6,2.0],-1.6,0,{cL:16}),Q('lunge',.5,.15,[1.55,1.55],[-.3,1.6],1.52,0,{cL:64})],
 dartReel:[Q('guard',.3,.1,[1.0,1.8],[.6,2.0],1.0,0,{cL:28}),Q('lunge',.5,.1,[1.55,1.55],[.9,1.5],1.5,0,{cL:68}),Q('back',-.1,-.1,[-.7,.8],[1.3,1.9],1.25,0,{cL:18})],
 dartHook:[Q('crouch',.6,.35,[-.4,-.3],[.6,1.9],-.9,0,{cL:26}),Q('up',-.15,-.35,[2.3,2.4],[-.5,.3],1.95,0,{cL:56,lift:4})],
 dartWhirl:[Q('crouch',.2,.1,[1.4,2.0],[.3,1.9],1.6,0,{cL:34}),Q('wide',.05,-.1,[1.7,1.75],[-.9,-.2],1.6,0,{cL:68})],
 dartSnare:[Q('crouch',.1,-.1,[2.7,3.2],[.6,2.0],4.1,0,{cL:30}),Q('kneel',.7,.25,[1.1,1.15],[.7,1.4],1.36,0,{cL:76}),Q('back',-.15,-.1,[-.8,.6],[1.2,1.8],.9,0,{cL:18})],
 dartSkip:[Q('leap',-.1,-.2,[2.6,3.2],[.6,2.0],4.2,0,{cL:30,lift:8}),Q('deep',.65,.25,[1.45,1.4],[-.6,1.2],1.42,0,{cL:62})],
 dartSnap:[Q('back',-.2,-.2,[2.7,3.3],[.6,2.0],4.3,0,{cL:26}),Q('deep',.6,.15,[1.55,1.55],[.9,1.4],1.5,0,{cL:74}),Q('back',-.25,-.25,[-1.0,.3],[1.1,1.9],1.2,0,{cL:16})],
 dartDive:[Q('leap',-.1,-.2,[2.8,3.4],[.6,2.0],4.0,0,{g:0,cL:20}),Q('leap',.9,.2,[1.2,1.1],[-.8,-.2],1.02,0,{g:0,cL:58})],
 staffThrust:[Q('back',-.2,-.1,[-.6,1.2],N2,1.55,0,S2),Q('lunge',.45,.1,[1.55,1.55],N2,1.55,0,S2)],
 staffBack:[Q('guard',.2,.15,[1.0,1.9],N2,1.5,0,S2),Q('wide',.1,0,[1.4,1.8],N2,-1.8),Q('lunge',.25,.1,[1.4,1.6],N2,-4.75,0,S2)],
 staffLift:[Q('crouch',.65,.4,[.2,.2],N2,-1.35,0,S2),Q('wide',-.2,-.35,[2.2,2.5],N2,2.75,0,{...S2,lift:5})],
 staffWheel:[Q('crouch',.3,.3,[-.5,0],N2,1.5),Q('wide',.3,.15,[1.5,1.55],[-1.0,-.5],1.5)],
 staffCrush:[Q('leap',-.3,-.45,[2.8,3.2],N2,4.3,0,{...S2,lift:12}),Q('deep',.85,.45,[1.3,1.2],N2,1.35,0,S2)],
 staffVault:[Q('crouch',.7,.3,[1.1,.9],N2,.35,0,S2),Q('leap',-.1,-.3,[2.1,2.3],N2,2.45,0,{...S2,lift:12})],
 staffReversal:[Q('back',.1,.3,[.4,1.0],N2,-1.2,0,S2),Q('wide',.1,0,[1.5,1.8],N2,2.2),Q('deep',.5,.1,[1.55,1.5],N2,1.45+PI*2,0,S2)],
 staffFall:[Q('leap',-.25,-.35,[2.8,3.2],N2,4.2,0,{...S2,g:0}),Q('leap',.95,.35,[1.3,1.2],N2,1.0,0,{...S2,g:0})],
 chainWhip:[Q('back',-.1,-.2,[2.6,3.3],N2,3.6,4.5),Q('lunge',.45,.2,[1.45,1.4],[-.2,1.8],1.4,1.15)],
 chainReturn:[Q('guard',.35,.25,[.2,-.2],N2,-.4,-1.8),Q('wide',.05,-.15,[1.8,2.0],[-.4,1.4],2.0,2.6)],
 chainFlurry:[Q('guard',.2,.1,[2.2,2.9],N2,3.0,4.0),Q('lunge',.4,.15,[1.2,1.2],[-.3,1.6],1.0,-.4),Q('lunge',.45,.05,[1.6,1.7],[-.5,1.3],1.6,-4.7)],
 chainLift:[Q('crouch',.7,.4,[-.5,-.8],N2,-1.2,-2.4),Q('up',-.2,-.35,[2.7,3.0],[-.8,-.2],3.0,3.2,{lift:5})],
 chainBreaker:[Q('leap',-.25,-.4,[2.9,3.5],N2,4.0,5.6,{lift:10}),Q('deep',.85,.4,[1.2,1.0],[-1.2,-1.4],1.1,.9)],
 chainRush:[Q('crouch',.5,.25,[2.4,3.1],N2,3.5,4.6),Q('deep',.7,.2,[1.5,1.5],[-.8,.8],1.5,1.5),Q('deep',.85,.2,[1.3,1.5],[-1.0,.2],1.4,1.5+TAU)],
 chainSnap:[Q('back',-.1,.2,[.5,-.3],[.4,2.4],-.8,-2.6),Q('deep',.45,-.05,[1.7,1.75],[-1.2,-1.0],1.75,1.8)],
 chainFall:[Q('leap',-.2,-.3,[2.8,3.4],N2,3.9,5.3,{g:0}),Q('leap',.95,.3,[1.25,1.1],[-1,-.6],1.05,.85,{g:0})],
 saiThrust:[Q('back',0,-.1,[-.3,1.9],[.5,2.4],1.9,2.5),Q('lunge',.45,.12,[1.57,1.57],[-.1,2.2],1.57,2.4)],
 saiCross:[Q('back',-.1,-.2,[.9,2.4],[-.9,1.5],2.6,1.6),Q('deep',.65,.12,[-.3,1.9],[1.57,1.57],2.2,1.57)],
 saiRake:[Q('up',-.2,-.35,[2.7,3.3],[2.2,2.9],3.8,3.3,{lift:4}),Q('lunge',.55,.3,[1.25,1.05],[2.1,2.6],.95,2.9),Q('deep',.7,.35,[.2,.5],[1.3,1.1],.9,1.0)],
 saiToss:[Q('crouch',.6,.35,[.9,.7],[.7,.5],.8,.5),Q('up',-.3,-.45,[2.8,3.1],[2.5,2.9],3.3,3.0,{lift:5})],
 saiLance:[Q('crouch',.3,.35,[.2,2.6],[0,2.5],2.4,2.2),Q('deep',.7,.05,[1.57,1.57],[1.35,1.5],1.57,1.5)],
 saiSlip:[Q('crouch',.5,.3,[.2,2.4],[.8,2.3],2.2,2.4),Q('deep',1.0,.05,[1.55,1.57],[1.0,2.2],1.57,2.2)],
 saiCatch:[Q('back',-.25,-.2,[1.6,2.7],[1.4,2.6],3.0,2.9),Q('crouch',.5,.3,[1.0,.8],[.8,.7],.7,.6),Q('deep',.8,.1,[1.55,1.57],[1.4,1.5],1.57,1.5)],
 saiStoop:[Q('leap',.2,.1,[2.4,3.0],[2.2,2.9],3.2,3.0,{g:0}),Q('leap',1.05,.1,[1.2,1.15],[1.0,1.0],1.1,1.0,{g:0})],
 fanCut:[Q('back',.1,.1,[1.0,3.3],[-.6,-1.2],3.9,-1.6),Q('wide',.3,0,[1.6,1.45],[-1.1,-1.7],1.0,-1.9)],
 fanSweep:[Q('guard',.2,.1,[-.3,-1.0],[.2,-.4],-1.2,-1.0),Q('lunge',.3,-.1,[-1.0,-1.7],[1.65,1.9],-1.9,2.5)],
 fanDance:[Q('up',.05,0,[1.4,1.7],[-1.4,-1.7],1.6,-1.6,{lift:3}),Q('crane',-.05,-.2,[1.7,1.8],[-1.7,-1.8],1.7,-1.7,{lift:5}),Q('wide',.2,-.1,[1.6,1.5],[-1.5,-1.7],1.4,-1.8)],
 fanGust:[Q('back',-.3,-.3,[-.9,.2],[-1.2,-.2],-1.0,-1.3),Q('deep',.6,.2,[1.6,1.6],[1.35,1.45],1.7,1.4)],
 fanBloom:[Q('crouch',.6,.4,[-.3,-.7],[-.8,-1.2],-1.2,-1.7),Q('leap',-.1,-.35,[2.4,2.6],[1.7,1.9],2.9,2.2,{lift:11})],
 fanGlide:[Q('crouch',.5,.3,[2.2,3.0],[-.9,-1.4],3.5,-1.6),Q('lunge',.5,.1,[1.4,1.3],[-1.2,-1.6],1.0,-1.8,{lift:7}),Q('lunge',.35,0,[-.9,-1.4],[1.6,1.8],-1.6,2.3)],
 fanFold:[Q('crouch',.4,.5,[1.2,2.8],[1.0,2.7],3.0,2.8),Q('wide',.1,-.2,[1.65,1.7],[-1.65,-1.7],1.6,-1.6)],
 fanFall:[Q('leap',-.1,-.3,[2.6,3.0],[-2.0,-2.4],3.6,-2.6,{g:0}),Q('leap',.7,.1,[1.3,1.2],[-1.4,-1.8],1.0,-2.0,{g:0}),Q('leap',.9,.1,[-.6,-1.0],[1.4,1.3],-1.2,1.1,{g:0})],
 axeChop:[Q('back',-.25,-.3,[2.8,3.5],[.3,1.3],4.2,2.0),Q('lunge',.65,.35,[1.25,1.1],[-.6,.2],1.15,1.5)],
 axeCross:[Q('guard',.1,-.2,[-.2,.8],[2.8,3.5],1.4,4.2),Q('deep',.7,.35,[-.9,-.7],[1.3,1.2],-1.3,1.2)],
 axeWheel:[Q('crouch',.3,.2,[1.2,1.6],[-1.0,-1.2],1.6,-1.5),Q('wide',.1,0,[1.6,1.6],[-1.55,-1.6],1.6,-1.6),Q('deep',.45,.2,[1.5,1.5],[-1.3,-1.5],1.45,-1.6)],
 axeHeave:[Q('crouch',.6,.3,[.8,1.3],[.6,1.1],1.2,.95),Q('up',-.25,-.45,[2.7,3.0],[2.4,2.7],3.2,2.9,{lift:5})],
 axeQuake:[Q('leap',-.4,-.6,[3.1,3.8],[2.9,3.6],4.6,4.4,{lift:18}),Q('deep',1.05,.5,[1.35,1.2],[1.2,1.05],1.38,1.2)],
 axeCharge:[Q('crouch',.6,.35,[2.5,3.2],[2.2,2.9],3.9,3.6),Q('deep',.75,.1,[1.5,1.5],[1.3,1.4],1.7,1.5)],
 axeHook:[Q('back',.1,.4,[.3,.2],[.8,2.3],-.8,2.4),Q('deep',.35,-.05,[1.9,2.0],[-1.2,-1.0],2.2,-1.4)],
 axeDrop:[Q('leap',-.35,-.5,[2.9,3.6],[2.7,3.4],4.4,4.2,{g:0}),Q('leap',.95,.45,[1.25,1.0],[1.05,.85],.95,.75,{g:0})],
 ballCast:[Q('back',-.25,-.2,[2.4,3.0],[.6,2.0],3.9,1.9,{cL:20}),Q('lunge',.5,.15,[1.55,1.55],[-.3,1.6],1.5,1.6,{cL:58})],
 ballArc:[Q('guard',-.2,-.3,[2.7,3.2],[.4,2.0],4.3,1.9,{cL:40}),Q('lunge',.55,.3,[1.35,1.3],[-.5,1.4],1.2,1.6,{cL:58})],
 ballReel:[Q('back',-.1,-.1,[2.4,3.0],[.5,2.0],3.9,1.9,{cL:26}),Q('lunge',.5,.1,[1.55,1.55],[-1.0,-.2],1.5,-1.2,{cL:64}),Q('deep',.45,.25,[-.7,.8],[1.45,1.5],1.2,1.35,{cL:16})],
 sickleRise:[Q('crouch',.7,.4,[.6,1.6],[-.5,-.6],.6,-1.1,{cL:10}),Q('up',-.15,-.4,[-.5,0],[2.7,3.0],-.4,3.1,{cL:14,lift:5})],
 ballOrbit:[Q('crouch',.2,.1,[1.4,2.0],[.3,1.9],1.6,1.9,{cL:34}),Q('wide',.05,-.1,[1.7,1.75],[-.9,-.2],1.6,-.6,{cL:64})],
 sickleRush:[Q('crouch',.6,.3,[.8,2.0],[2.6,3.2],1.2,4.0,{cL:9}),Q('deep',.85,.2,[-1.1,-.7],[1.35,1.2],-1.1,1.1,{cL:9})],
 sickleHook:[Q('back',-.2,-.2,[2.7,3.3],[.6,2.0],4.3,1.9,{cL:26}),Q('deep',.6,.15,[1.55,1.55],[.9,1.8],1.5,1.8,{cL:70}),Q('back',.1,.2,[-1.0,.3],[1.4,1.5],1.2,1.4,{cL:16})],
 ballDrop:[Q('leap',-.1,-.2,[2.8,3.4],[.6,2.0],4.0,1.9,{g:0,cL:20}),Q('leap',.85,.2,[1.2,1.1],[2.2,2.8],1.05,3.0,{g:0,cL:50})]
};
/* Kinds with something in the back hand too. */
const PAIRED=new Set(['dual','sai','fans','axes','sickle']);
const WHIRLS=['crescentCut','twinSpiral','dartWhirl','staffWheel'];
for(const [key,move] of Object.entries(WEAPON_MOVES)){
 move.K=WEAPON_PATHS[key];move.whirl||=WHIRLS.includes(key);
 move.sw||=PAIRED.has(move.kind)&&move.kind!=='sickle'&&!['twinJab','saiThrust','saiSlip','fanCut','axeChop','axeHook'].includes(key)?'ab':move.kind==='sickle'&&move.second?'ab':'a';
 MOVES[key]=move;
}
/* How each weapon is held at rest and on the run. */
const GRIPS={
 katana:{guard:Q('back',.1,.05,[.7,1.85],N2,2.35,0,T2),run:{fA:-.5,fF:-.9,wA:-1.75}},
 dual:{guard:Q('crouch',.38,.22,[.75,2.1],[.3,1.9],.9,1.1),run:{fA:-.9,fF:-.7,bA:-1.1,bF:-.8,wA:-1.3,wB:-1.5}},
 staff:{guard:Q('back',.05,0,[.6,1.5],N2,2.55,0,S2),run:{fA:-.4,fF:-.6,wA:-1.2}},
 rope:{guard:Q('back',.08,.05,[1.2,2.2],[.2,2.0],0,0,{cL:15}),spin:11,spins:'wA',run:{fA:-.4,fF:.3,bA:.4,bF:1.8,wA:-1.2,cL:9}},
 nunchaku:{guard:Q('guard',.12,.1,[.7,2.1],[.3,2.4],2.5,0),spin:13,spins:'wB',run:{fA:-.3,fF:.4,wA:.9}},
 sai:{guard:Q('back',.08,.05,[.9,2.4],[.3,2.5],2.7,2.6),run:{fA:-.8,fF:-.5,bA:-1.0,bF:-.7,wA:-1.2,wB:-1.4}},
 fans:{guard:Q('crane',.02,-.1,[1.3,2.2],[-1.0,-1.9],2.2,-2.2),run:{fA:-.8,fF:-1.1,bA:-1.2,bF:-1.6,wA:-1.4,wB:-1.8}},
 axes:{guard:Q('wide',.2,.15,[.5,1.4],[.1,1.2],2.2,2.4),run:{fA:-.5,fF:-.3,bA:-.8,bF:-.6,wA:-1.4,wB:-1.7}},
 sickle:{guard:Q('back',.08,.05,[1.2,2.2],[.2,2.0],0,1.9,{cL:15}),spin:11,spins:'wA',run:{fA:-.4,fF:.3,bA:.4,bF:1.8,wA:-1.2,wB:1.9,cL:9}}
};
function armedKind(){const kind=loadout().weapon.kind;return G?.type==='chase'||!GRIPS[kind]?null:kind}
function armedStyle(){return WEAPON_STYLES[loadout().weapon.kind]}
function comboMoves(chain,route,style){
 if(!style||chain==='k')return CHAINS[chain][route];
 return chain==='pk'?style.mixed:style[route];
}

/* ================= ANIMATION LAYER =================
   Every body keeps the pose it last showed (disp). A new state blends out of that pose instead of popping. */
const outC=u=>1-Math.pow(1-clamp(u,0,1),3),outB=u=>{u=clamp(u,0,1)-1;return 1+2.4*u*u*u+1.4*u*u};
const TURNING=['fA','fF','bA','bF','wA','wB','crot','yaw'];
function near(a,b){const o={...a};for(const k of TURNING)o[k]=twist(o[k],b[k]);return o}
function animTo(e,key,target,dur,back){
 const A=e.an||(e.an={}),clock=e.at||0;
 if(A.key!==key){A.key=key;A.t0=clock;A.from=e.disp||target}
 const u=dur>0?(clock-A.t0)/dur:1;
 return e.disp=u<1?lerpPose(near(A.from,target),target,back?outB(u):outC(u)):target;
}
function restPose(kind,clock){
 const grip=GRIPS[kind],b={...(grip?grip.guard:POSE.guard)},s=Math.sin(clock*3.4);
 b.sp+=.05*s;b.lean+=.03*s;b.fT+=.05*s;b.fS-=.05*s;b.fA+=.06*s;b.bA+=.07*Math.sin(clock*3.4+1);
 if(grip?.spin)b[grip.spins]=clock*grip.spin;
 return b;
}
function runFor(kind,ph,k){
 const r=runPose(ph,k,.36,STRIDE(k*CFG.run)),grip=GRIPS[kind],s=Math.sin(ph)*.14;
 if(grip)for(const q in grip.run)r[q]=grip.run[q]+(q==='cL'?0:s);
 return r;
}
const moveKeys=M=>M.K||(M.K=[POSE[M.w],POSE[M.h]]);
/* When the limb or blade is travelling, in seconds from the start of the move. */
function strikeSpan(M){return[M.a[0]*.62,M.second?M.second[0]:M.whirl||moveKeys(M).length>2?M.a[1]:M.a[0]+.004]}
/* t is 0..1 through the move. link holds the finish so a queued strike flows straight out of it. */
const linkAt=M=>M.kind?M.dur:M.a[1]+(M.heavy?.05:.02);   // earliest moment the next strike may take over
function movePose(key,t,entry=POSE.guard,link=false){
 const M=MOVES[key],K=moveKeys(M),n=K.length,[ws,se]=strikeSpan(M),age=t*M.dur;let p;
 if(age<ws)p=lerpPose(near(entry,K[0]),K[0],outC(age/ws));
 else if(age<se){
  const u=(age-ws)/(se-ws);
  if(M.second)p=age<M.a[0]?lerpPose(K[0],K[1],Math.pow((age-ws)/(M.a[0]-ws),1.5)):lerpPose(K[1],K[2],Math.pow((age-M.a[0])/(se-M.a[0]),1.6));
  else{const x=Math.pow(u,1.5)*(n-1),i=Math.min(n-2,Math.floor(x));p=lerpPose(K[i],K[i+1],x-i)}
 }else{
  const s=age-se,settle=se+(M.dur-se)*.45;
  if(M.f){
   const hold=M.heavy?.075:.035,hit=lerpPose(K[0],K[1],1+.07*Math.exp(-s*22)*Math.cos(s*30));
   p=lerpPose(near(hit,POSE[M.f]),POSE[M.f],ease(clamp((s-hold)/(M.heavy?.2:.12),0,1)));
   if(M.spin)p.yaw=0;
   return p;
  }
  p=lerpPose(K[n-2],K[n-1],1+.05*Math.exp(-s*26)*Math.cos(s*34));
  if(age>settle&&!link){const rest=restPose(M.kind||armedKind(),P?.at||0);p=lerpPose(near(p,rest),rest,ease(clamp((age-settle)/(M.dur-settle),0,1)))}
 }
 if(M.whirl){if(age>ws&&age<se)p.yaw=TAU*(age-ws)/(se-ws)}
 else if(M.spin&&age<se)p.yaw=TAU*ease(age/se);
 return p;
}
/* Inner and outer point of whatever is cutting the air. */
const BLADE={katana:36,dual:20,staff:34,sai:18,fans:18,axes:24,sickle:15};
const CHAINED=['rope','sickle'];
function edgeOf(J,kind,sw){
 const po=J.po;
 if(kind==='nunchaku'){const b=along(J.fh,po.wA,10);return[along(J.fh,po.wA,5),along(b,po.wB,17)]}
 if(kind&&sw==='a'){const roped=CHAINED.includes(kind),L=roped?po.cL+(kind==='rope'?8:4):BLADE[kind];return[along(J.fh,po.wA,L*(roped?.72:.3)),along(J.fh,po.wA,L)]}
 if(kind&&sw==='b')return[along(J.bh,po.wB,BLADE[kind]*.3),along(J.bh,po.wB,BLADE[kind])];
 const[a,b]={fh:[J.fe,J.fh],bh:[J.be,J.bh],ff:[J.fk,J.ff],bf:[J.bk,J.bf],bk:[J.hip,J.bk]}[sw]||[J.fe,J.fh];
 return[[lerp(a[0],b[0],.45),lerp(a[1],b[1],.45)],[lerp(a[0],b[0],1.35),lerp(a[1],b[1],1.35)]];
}
function edgeAt(key,age,entry,sw){
 const M=MOVES[key],po=movePose(key,age/M.dur,entry,true),J=joints(po),k=yawX(po);
 return edgeOf(J,M.kind,sw).map(q=>{const r=bodyXf(q,J);return[r[0]*k,r[1]]});
}
/* A crescent that follows the real path of the strike, then thins out. */
function drawSwoosh(c,x,y,face,key,age,entry,col){
 const M=MOVES[key],[ws,se]=strikeSpan(M),fade=.15;
 if(age<ws||age>se+fade)return;
 const t1=Math.min(age,se),t0=Math.max(ws,t1-(M.second||M.whirl?.10:se-ws)),f=age>se?1-(age-se)/fade:1,n=30;
 for(const sw of M.kind?[...M.sw]:[LIMB[key]]){
  const pts=[];for(let i=0;i<=n;i++)pts.push(edgeAt(key,lerp(t0,t1,i/n),entry,sw));
  c.save();c.translate(x,y);c.scale(face,1);c.beginPath();c.rect(-300,-300,600,301+Math.max(0,GROUND-y));c.clip();c.fillStyle=col;
  for(let i=1;i<=n;i++){
   const a=pts[i-1],b=pts[i],ka=1-(i-1)/n*.95*f,kb=1-i/n*.95*f;
   if(Math.hypot(a[1][0]-b[1][0],a[1][1]-b[1][1])>70)continue;
   c.globalAlpha=(.12+.5*i/n)*f;c.beginPath();c.moveTo(lerp(a[0][0],a[1][0],ka),lerp(a[0][1],a[1][1],ka));c.lineTo(...a[1]);c.lineTo(...b[1]);
   c.lineTo(lerp(b[0][0],b[1][0],kb),lerp(b[0][1],b[1][1],kb));c.closePath();c.fill();
  }
  c.globalAlpha=.85*f;c.strokeStyle='#fff';c.lineWidth=1.3*f;c.lineCap='round';c.beginPath();
  for(let i=n>>1;i<=n;i++)i===n>>1?c.moveTo(...pts[i][1]):c.lineTo(...pts[i][1]);
  c.stroke();c.restore();
 }
}
/* Whole-body afterimage, drawn as one path so the joints don't double up. */
function drawGhost(c,g){
 const J=joints(g.po),k=yawX(g.po),X=q=>{const r=bodyXf(q,J);return[g.x+r[0]*k*g.face,g.y+r[1]]};
 c.save();c.globalAlpha*=g.alpha*g.life/g.max;c.strokeStyle=c.fillStyle=g.col;c.lineWidth=4;c.lineCap=c.lineJoin='round';c.beginPath();
 const L=(...q)=>q.forEach((v,i)=>i?c.lineTo(...X(v)):c.moveTo(...X(v)));
 L(J.fh,J.fe,J.sh,J.be,J.bh);L(J.neck,J.mid,J.hip);L(J.ff,J.fk,J.hip,J.bk,J.bf);
 if(g.kind){L(...edgeOf(J,g.kind,'a'));if(PAIRED.has(g.kind))L(...edgeOf(J,g.kind,'b'))}
 c.stroke();c.beginPath();c.arc(...X(J.head),6.6,0,7);c.fill();c.restore();
}
/* Needle-thin hit flares, speed streaks and four-point glints. */
function flare(x,y,a,len,w,c,life=.24,star=false){G.flares.push({x,y,a,len,w,c,life,max:life,star})}
function drawFlare(c,f){
 const k=f.life/f.max,L=f.len*(1.25-.25*k)*.5,w=f.w*k*k*.5;
 const needle=(L,w)=>{c.beginPath();c.moveTo(-L,0);c.lineTo(0,-w);c.lineTo(L,0);c.lineTo(0,w);c.closePath();c.fill()};
 c.save();c.translate(f.x,f.y);c.rotate(f.a);c.fillStyle=f.c;c.globalAlpha=Math.min(1,k*2);needle(L,w);
 if(f.star){c.rotate(PI/2);needle(L*.6,w);c.fillStyle='#fff';needle(L*.3,w*.5)}else{c.fillStyle='#fff';needle(L*.7,w*.4)}
 c.restore();
}
/* The flare lies along the direction the fist or blade was travelling. */
function hitFlare(key,age,entry,e,face,heavy,col){
 const M=MOVES[key],sw=M.kind?M.sw[0]:LIMB[key],t=Math.min(age,strikeSpan(M)[1]);
 const a=edgeAt(key,t-.022,entry,sw)[1],b=edgeAt(key,t,entry,sw)[1];
 if(G.flareAt===G.t){flare(e.x-face*5,e.y-rr(30,46),rr(-.5,.5),46,5,col,.18);return}
 G.flareAt=G.t;
 flare(e.x-face*5,e.y-rr(30,46),Math.atan2(b[1]-a[1],(b[0]-a[0])*face)+rr(-.18,.18),heavy?150:M.second?70:100,heavy?16:M.second?7:11,col,heavy?.32:.24);
 if(heavy)flare(e.x-face*5,e.y-38,.2,58,9,'#ffffff',.3,true);
}
/* Knock-back flight: rotate so the body is flat exactly when it lands. */
function tumble(e,kb){
 const v=Math.max(0,-e.vy),h=Math.max(0,GROUND-e.y),g=CFG.gravity,T=Math.max(.16,(v+Math.sqrt(v*v+2*g*h))/g),dir=Math.sign(kb||-e.face)===e.face?1:-1;
 const c0=e.disp?twist(e.disp.crot,0):0;let c1=dir*PI/2;
 while((c1-c0)*dir<.25)c1+=dir*TAU;
 if(v>400)c1+=dir*TAU;
 e.tb={T,c0,c1,dir};e.fin=dir*PI/2;
}
function airPose(e,st){
 const t=e.tb,u=clamp(st/t.T,0,1),p={...(t.dir<0?POSE.airB:POSE.airF)},w=Math.sin(st*17)*.35;
 p.crot=lerp(t.c0,t.c1,u);p.fA+=w;p.bA-=w;p.fS-=w*.6;p.bS+=w*.6;
 return lerpPose(p,{...POSE.down,crot:p.crot},ease(clamp((u-.55)/.45,0,1)));
}

/* ================= PLAYER STATE ================= */
function newPlayer(x){const mh=100+(save.level-1)*4;return{x,y:GROUND,vx:0,vy:0,face:1,onGround:true,hp:mh,maxHp:mh,state:'idle',move:null,moveT:0,moveEntry:null,airEntry:null,airAnimT:0,hitSet:new Set(),chain:null,route:'quick',idx:-1,lastEnd:-9,queued:null,
  air:null,airUsed:false,airHit:new Set(),airCombo:0,dodgeT:0,dodgeKind:null,dodgeCd:0,at:0,castV:0,castKey:null,moveN:0,flipT:0,skidT:0,turn:0,landHard:false,perfectUsed:false,inv:0,counter:0,hurtT:0,ph:0,coyote:0,jbuf:0,cds:{},sel:0,lightningT:0,blessT:0,blessStars:0,chillT:0,nextShock:0,chargedStrike:false,castT:0,landT:0,
  slideT:0,slideQ:0,climb:null,swing:null,stumbleT:0,vault:false,deadT:0,delayRing:0,afterimages:[],parryT:0,parryCd:0,flow:0,flowT:0}}

/* ================= PLAYER (BRAWL) ================= */
function addAfterimage(p,col='#5eead4',alpha=.38,life=.16){
  p.afterimages.push({x:p.x,y:p.y-blessLift(),face:p.face,po:playerPose(),kind:armedKind(),col,alpha,life,max:life});
  if(p.afterimages.length>14)p.afterimages.shift();
}
function pressAttack(c){const p=P;if(p.hurtT>0||p.state==='dead')return;
  if(!p.onGround){if(!p.airUsed&&!p.air){startAir(c)}return}
  if(p.dodgeT>0){
    if(p.dodgeT<.20){const entry=playerPose();p.dodgeT=0;p.vx=p.face*140;startNext(c,0,entry,true);return}
    return;
  }
  if(p.move){const M=MOVES[p.move];if(!M.kind||p.moveT>M.a[0]*.8)p.queued=c;return}
  startNext(c,G.t-p.lastEnd)}
function startNext(c,gap,entry=playerPose(),fromDodge=false){
 const p=P,style=armedStyle();
 let idx=0,route='quick',chainKey=c,special=null;
 if(style&&c==='p'&&(p.counter>0||fromDodge)){
  special=p.counter>0?style.counter:style.dash;
  idx=-1;
 }else if(fromDodge){
  chainKey='pk';idx=2;
  sub('DASH CANCEL · FLYING KNEE',1.1);
 }else if(p.chain==='pk'&&p.idx>=0&&gap<.75){
  chainKey='pk';idx=p.idx+1;route=p.route;
 }else if(p.chain&&p.chain!==c&&p.idx===0&&gap<.65&&(!style||p.chain==='p')){
  chainKey='pk';idx=1;
  sub('CROSSOVER COMBO',1.0);
 }else if(p.chain===c&&p.idx>=0&&gap<.75){
  idx=p.idx+1;route=p.route;
  if(idx===2&&gap>.16){
   route='delayed';
   const delayed=comboMoves(chainKey,route,style)[idx];
   sub(style&&c==='p'?WEAPON_MOVES[delayed].label:c==='p'?'Delayed route: UPPERCUT → OVERHAND':'Delayed route: SWEEP → AXE KICK',1.2);
  }
 }
 let moves=comboMoves(chainKey,route,style);
 if(idx>=moves.length){idx=0;route='quick';chainKey=c;moves=comboMoves(chainKey,route,style)}
 const m=special||(fromDodge&&c==='k'?'flyingKnee':moves[idx]),M=MOVES[m],before=p.face;
 p.route=route;p.chain=chainKey;p.idx=idx;p.move=m;p.moveT=0;p.moveN++;p.flipT=0;p.hitSet=new Set();p.queued=null;
 p.delayRing=0;p.chargedStrike=false;p.strikePhase=-1;p.equipProc=false;p.signatureUsed=false;
 const ix=inX();
 if(Math.abs(ix)>.3)p.face=Math.sign(ix);
 else{const target=nearestFoe(p.x,M.kind?M.reach+85:145);if(target)p.face=Math.sign(target.x-p.x)||p.face}
 p.moveEntry=p.face===before?entry:POSE.guard;
 p.mark=M.kind?null:nearestFoe(p.x+p.face*50,72);
 if(p.mark&&(p.mark.x-p.x)*p.face<4)p.mark=null;
 if(special&&M.label)sub(M.label,1);
 if(M.heavy||M.spin||fromDodge)addAfterimage(p,M.kind?loadout().weapon.color:'#46e6d1',.42,.18);
 sfx('whoosh');
}
/* How far in front of the hips a strike lands, so the Captain steps to the right distance instead of into the target. */
function strikeDist(M,key){
 if(M.dist)return M.dist;
 const at=joints(POSE[M.h])[LIMB[key]][0];
 return M.dist=clamp(at+(LIMB[key][1]==='h'?3:6),31,44);
}
function nearestFoe(x,maxD){let b=null,bd=maxD;for(const e of foes()){if(e.hidden)continue;const d=Math.abs(e.x-x);if(d<bd){bd=d;b=e}}return b}
function startAir(c){
 const p=P,style=armedStyle();
 p.airEntry=playerPose();p.airAnimT=0;p.airUsed=true;p.moveN++;p.flipT=0;p.air=c==='k'?'meteor':style?.air||'comet';
 if(style){p.move=null;p.queued=null;p.lastEnd=G.t}
 p.airHit=new Set();p.strikePhase=-1;p.chargedStrike=false;p.equipProc=false;p.signatureUsed=false;
 const weaponMove=WEAPON_MOVES[p.air];
 if(weaponMove){
  p.vx=p.face*weaponMove.lunge;p.vy=Math.max(p.vy,['rope','sickle'].includes(weaponMove.kind)?165:275);
  sub(weaponMove.label,.85);
 }else if(p.air==='comet'){p.vx=p.face*430;p.vy=Math.max(p.vy,390)}
 else{p.vx=p.face*75;p.vy=800}
 addAfterimage(p,weaponMove?loadout().weapon.color:'#5eead4',.45,.20);sfx('whoosh');
 if(!weaponMove&&p.lightningT>0)shockwave();
}
function startDodge(){const p=P;const ix=inX();p.perfectUsed=false;p.move=null;p.queued=null;p.moveN++;p.flipT=0;
  if(Math.abs(ix)>.3){p.dodgeKind='dash';p.dodgeT=.27;p.face=Math.sign(ix);p.vx=p.face*CFG.dashV;addAfterimage(p,'#46e6d1',.5,.22);
    for(let i=0;i<4;i++)flare(p.x+p.face*rr(10,60),p.y-rr(6,52),0,rr(90,170),rr(2,4),'#a9f3e8',rr(.2,.34))}
  else{p.dodgeKind='slip';p.dodgeT=.34;p.vx=-p.face*65;p.parryT=.24;addAfterimage(p,'#c084fc',.45,.20)}
  p.inv=Math.max(p.inv,p.dodgeT);p.dodgeCd=p.dodgeT+.20;sfx('whoosh')}
function perfectDodge(src){const p=P;if(p.perfectUsed)return;p.perfectUsed=true;p.counter=1.8;p.flow=Math.min(100,p.flow+35);p.flowT=4.5;G.slow=.55;
  sub('SHADOW DEFLECT · COUNTER READY',1.5);sfx('perfect');
  addAfterimage(p,'#ffcf6b',.65,.26);
  G.rings.push({x:p.x,y:p.y-30,r:8,max:82,life:.42,c:'#46e6d1'});
  G.rings.push({x:p.x,y:p.y-30,r:4,max:54,life:.32,c:'#ffcf6b'});
  spark(p.x+p.face*10,p.y-34,'#ffcf6b',14);
  if(src&&src.hp>0&&src.kind!=='boss'&&Math.abs(src.x-p.x)<85){
    src.state='hurt';src.st=0;src.vx=Math.sign(src.x-p.x||p.face)*130;src.token=false;
  }}
function hitPlayer(dmg,src,kb=160,up=0){const p=P;if(p.state==='dead'||G.cleared)return false;
  if(p.inv>0||p.climb||p.swing){if(p.dodgeT>0)perfectDodge(src);return false}
  const d=Math.round(dmg*DIF().dmg*defMul());p.hp-=d;G.dmgTaken+=d;p.hurtT=.32;p.inv=.55;p.moveN++;p.flipT=0;p.move=null;p.queued=null;p.air=null;p.flow=Math.max(0,p.flow-25);
  const dir=src?Math.sign(p.x-src.x)||1:-p.face;p.vx=dir*kb;if(up){p.vy=-up;p.onGround=false}
  G.shake=Math.max(G.shake,5);sfx('hurt');addNum(p.x,p.y-66,'-'+d,'#ff7a86');spark(p.x,p.y-38,'#ff7a86',8);
  if(p.hp<=0){p.hp=0;p.state='dead';p.deadT=0;p.vy=-260;p.vx=dir*180;tumble(p,p.vx);sub('',0)}return true}
function damageFoe(e,dmg,kbx,up,opts={}){if(e.hp<=0||e.state==='dead'||e.state==='kneel'||e.hidden)return;
  let crit=false;if(opts.byPlayer&&P.counter>0){dmg*=setActive('glint')?2.65:2.3;kbx*=1.65;crit=true;P.counter=0;sub('SHADOW COUNTER!',1.1)}
  const flowBonus=opts.byPlayer?(1+P.flow*.0025):1;
  dmg=Math.round(dmg*flowBonus);
  if(opts.byPlayer){
    G.combo++;G.comboT=1.45;G.bestCombo=Math.max(G.bestCombo,G.combo);
    P.flow=Math.min(100,P.flow+(opts.heavy?14:8));P.flowT=4.2;
  }
  if(armorHit(e,dmg,opts,crit))return;
  e.hp-=dmg;e.flash=.12;e.hitN++;
  if(opts.burnDamage)applyBurn(e,opts.burnDamage,opts.burnTicks);
  addNum(e.x,e.y-70*(e.scale||1),String(dmg),crit?'#ffcf6b':opts.heavy?'#7ef9e5':'#ffffff');
  if(e.kind==='boss'){bossHit(e,dmg,kbx,opts);return}
  const armored=CFG.enemies[e.type].armor&&e.state==='windup'&&!crit&&!opts.heavy;
  if(e.token){e.token=false}
  const killed=e.hp<=0;
  if(killed){e.state='air';e.st=0;e.vx=kbx*1.25+Math.sign(kbx||1)*135;e.vy=-Math.max(up,280);e.onGround=false;e.dying=true}
  else if(armored){e.vx=kbx*.15}
  else if(up||opts.knock||e.state==='air'||Math.abs(kbx)>=300||crit){e.state='air';e.st=0;e.vx=kbx;e.vy=-(up||(e.state==='air'?235:210));if(opts.knock&&!up)e.vy=-145;e.onGround=false}
  else{e.state='hurt';e.st=0;e.vx=kbx}
  if(G.timeStop>0&&tsMinion()===0){e.frozenKb=true}
  if(killed&&!e.ally){G.kills++;const c=3+(e.type==='brute'?6:0);G.coinsEarned+=c;addNum(e.x,e.y-88,'+'+c+'¢','#ffcf6b')}
  if(opts.byPlayer){
    const heavy=opts.heavy||crit||killed;
    G.hitstop=heavy?.115:.052;
    G.shake=Math.max(G.shake,heavy?7.5:3.2);
    sfx(weaponHitSound[opts.weapon]||(heavy?'heavy':'hit'));
    if(heavy){
      G.impact=.075;G.impactAt={x:e.x,y:e.y-36,e,tint:opts.tint};
      G.zoom=.05;G.zoomAt={x:e.x,y:e.y-36};
      G.rings.push({x:e.x,y:e.y-34,r:5,max:48,life:.24,c:crit?'#ffcf6b':'#46e6d1'});
    }
  }
  else if(!opts.quiet)sfx('hit');
  const hx=e.x-Math.sign(kbx||1)*6,hy=e.y-40;
  spark(hx,hy,crit?'#ffcf6b':opts.tint||(opts.heavy?'#46e6d1':'#e9e4ff'),crit?18:opts.heavy?13:9);
  if(opts.byPlayer){
    for(let i=0;i<(opts.heavy?4:2);i++){
      G.parts.push({x:hx,y:hy,vx:Math.sign(kbx||1)*rr(160,340),vy:rr(-90,90),life:.16,max:.16,c:crit?'#ffcf6b':'#7ef9e5',s:2.2,line:1});
    }
  }}
function activeStrikePhase(move,age){
 if(age>=move.a[0]&&age<=move.a[1])return 0;
 return move.second&&age>=move.second[0]&&age<=move.second[1]?1:-1;
}
function strikeWindow(key,age,hits){
 const p=P,M=MOVES[key],phase=activeStrikePhase(M,age);
 if(phase<0)return;
 const {weapon}=loadout(),gear=equippedStrike(key);
 const heavy=Boolean(M.heavy||(M.lastHeavy&&phase===1));
 const isKick=['ff','bf','bk'].includes(LIMB[key]);
 const color=p.counter>0?'#ffcf6b':M.kind?weapon.color:M.blast?'#7ef9e5':isKick?'#c084fc':'#46e6d1';
 if(p.strikePhase!==phase){
  p.firstBladeHits=phase===1?new Set(hits):null;
  p.strikePhase=phase;hits.clear();
 }
 for(const e of foes()){
  if(hits.has(e)||e.hidden||e.hp<=0||e.state==='kneel'||(e.state==='down'&&!M.groundedHit)||e.state==='getup')continue;
  const dx=e.x-p.x,forward=dx*p.face;
  const reach=M.reach+gear.reach+(weapon.enchant==='edge'&&key==='passCut'?13:0);
  if(forward<-(M.rear||10)||forward>reach+10*(CFG.enemies[e.type].scale||1))continue;
  if(Math.abs(e.y-p.y)>(M.airReach??(M.air?64:M.up?70:46)))continue;
  hits.add(e);
  const tip=M.tip&&forward>=reach*.67;
  const pull=M.pull&&forward>47&&e.kind==='minion'&&e.plate<=0;
  const dir=Math.abs(dx)>8?Math.sign(dx):p.face;
  const kickback=M.kb*(pull?-dir:dir)*(tip?1.30:1);
  const enchant=M.kind&&weapon.enchant;
  const paired=enchant==='cross'&&p.firstBladeHits?.has(e);
  const armorBonus=enchant==='brace'&&heavy?1.3:enchant==='glass'&&p.counter>0||enchant==='crack'&&tip?1.5:1;
  const opening=enchant==='opening'&&['windup','slashW','shardW','ready'].includes(e.state);
  const traitBonus=opening?1.5:enchant==='rhythm'&&G.combo>=8?1.2:1;
  const burnDamage=enchant==='ember'?((save.weaponUp[save.weapon]||0)>=4?3:2):0;
  const hp=e.hp,plate=e.plate;
  hitFlare(key,age,(M.air?p.airEntry:p.moveEntry)||POSE.guard,e,p.face,heavy,p.counter>0?'#ffcf6b':'#ffefb0');
  damageFoe(e,M.dmg*str()*gear.damage*(tip?1.30:1)*(paired?1.36:1)*traitBonus,kickback,M.air?150:M.up||0,
   {byPlayer:true,knock:M.knock,heavy,weapon:M.kind,plateDamage:(M.plateDamage||1)*armorBonus,tint:M.kind?color:null,burnDamage,burnTicks:4});
  if(enchant)weaponContact(weapon,key,e,tip,pull,hp,plate);
  if(opening&&(e.hp<hp||e.plate<plate))addNum(e.x,e.y-86,'CAUGHT',color);
  if(paired&&e.hp<hp)addNum(e.x,e.y-86,'TWIN BITE',color);
  if(pull&&e.hp>0&&e.state==='hurt'){
   const edge=G.lock||{l:G.camX,r:G.camX+W};
   e.x=clamp(e.x-dir*Math.min(27,(forward-35)*.42),edge.l+10,edge.r-10);
  }
  if(tip||pull){
   addNum(e.x,e.y-84,tip?'TIP HIT':'REELED IN',color);
   spark(e.x,e.y-38,color,7);
  }
 }
 if(heavy&&M.kind)heavyTrait(weapon,hits);
 if(heavy&&!isKick&&!p.equipProc){
  p.equipProc=true;
  if(setActive('spark'))shockEnemies(68,7*str(),115);
  if(setActive('echo')&&!p.signatureUsed)sendBladeEcho(9*str());
 }
 if(p.lightningT>0&&!p.chargedStrike){p.chargedStrike=true;shockwave()}
}
function checkMoveHits(){strikeWindow(P.move,P.moveT,P.hitSet)}

function tickMotion(p,dt){p.at+=dt;p.castV-=dt;p.flipT-=dt;p.skidT-=dt;p.turn=Math.max(0,p.turn-dt*11)}
/* Quick to start, a short brake to stop, and a plant-and-push to turn at speed. */
function runControl(p,dt){
  const ix=inX(),target=ix*CFG.run*(p.chillT>0?.65:1),f=Math.sign(ix),go=Math.abs(ix)>.2,v=Math.abs(p.vx);
  p.push=Math.max(0,(p.push||0)-dt*5);
  if(!p.onGround){p.vx=approach(p.vx,target,900*dt);if(go&&!p.air&&f!==p.face){p.face=f;p.turn=1}return}
  if(go&&f!==p.face){
    if(p.vx*p.face>70){
      if(!p.pivot){p.pivot=true;kickDust(p.x+p.face*16,p.face,5)}
      p.vx=approach(p.vx,0,2900*dt);return;
    }
    p.face=f;
    if(p.pivot){p.disp=POSE.push;p.an=null;p.push=1;p.ph=PUSH_OFF;kickDust(p.x-f*14,-f,5)}else p.turn=1;
  }
  p.pivot=false;
  if(go){
    if(v<30&&!p.push){p.ph=PUSH_OFF;p.push=1;kickDust(p.x-f*10,-f,3)}
    p.skidT=0;p.vx=approach(p.vx,target,(v<CFG.run*.6?2300:1300)*dt);
  }else{
    if(v>120&&p.skidT<=0){p.skidT=.3;kickDust(p.x+p.face*14,p.face,4)}
    p.vx=approach(p.vx,0,1350*dt);
  }
}
const PUSH_OFF=PI*2*.72;   // back foot about to leave the ground, front knee driving
function kickDust(x,dir,n){for(let i=0;i<n;i++)G.parts.push({x:x+rr(-3,3),y:GROUND-1,vx:dir*rr(20,110),vy:-rr(10,60),life:rr(.2,.38),max:.38,c:'rgba(190,196,214,.5)',s:rr(1.5,3.2)})}
function updPlayer(dt){const p=P;tickMotion(p,dt);p.st+=dt;p.inv-=dt;p.counter-=dt;p.dodgeCd-=dt;p.landT-=dt;p.castT-=dt;p.parryT=Math.max(0,p.parryT-dt);p.chillT=Math.max(0,p.chillT-dt);
  if(p.flowT>0){p.flowT-=dt;if(p.flowT<=0)p.flow=Math.max(0,p.flow-20*dt)}else if(p.flow>0)p.flow=Math.max(0,p.flow-14*dt);
  for(const k in p.cds)p.cds[k]=Math.max(0,p.cds[k]-dt);
  tickLightning(dt);
  p.afterimages=(p.afterimages||[]).filter(a=>(a.life-=dt)>0);
  if(p.state==='dead'){p.deadT+=dt;physPlayer(dt,true);return}
  if(p.hurtT>0){p.hurtT-=dt;p.blessT=0;physPlayer(dt,true);return}
  if(p.blessT>0){tickBlessCast(dt);return}
  if(take('dodge')&&p.dodgeCd<=0&&p.dodgeT<=0&&!p.air&&(!p.move||p.moveT>MOVES[p.move].a[0]*.85))startDodge();
  if(take('punch'))pressAttack('p');if(take('kick'))pressAttack('k');
  if(take('power'))castPower();if(p.blessT>0)return;
  if(take('swap')){const l=availPowers();if(l.length>1){P.sel++;sfx('ui');updatePowBtn(true)}}
  if(take('jump'))p.jbuf=.13;else p.jbuf-=dt;
  if(p.dodgeT>0){p.dodgeT-=dt;if(Math.floor(p.dodgeT*40)%2===0)addAfterimage(p,'#46e6d1',.34,.14);if(p.dodgeKind==='dash')p.vx=p.face*CFG.dashV*(p.dodgeT>.08?1:.5);else p.vx*=.9}
  else if(p.move){const M=MOVES[p.move];p.moveT+=dt;const ac=p.moveT>=M.a[0]-.04&&p.moveT<(M.second||M.a)[1];p.vx=ac?p.face*M.lunge:p.vx*.8;
    if(p.mark&&p.mark.hp>0&&p.moveT<=M.a[1]){
      const gap=(p.mark.x-p.x)*p.face-strikeDist(M,p.move),left=Math.max(.03,M.a[0]-p.moveT);
      p.vx=p.face*clamp(gap/left,-130,460);
    }
    if(M.launch&&ac&&p.onGround){p.vy=-340;p.onGround=false}
    if((M.heavy||M.spin)&&ac&&Math.floor(p.moveT*50)%2===0)addAfterimage(p,p.counter>0?'#ffcf6b':'#46e6d1',.32,.13);
    checkMoveHits();
    const free=p.moveT>=linkAt(M),walk=!M.kind&&!p.queued&&p.onGround&&p.moveT>=linkAt(M)+.04&&Math.abs(inX())>.3;
    if(p.moveT>=M.dur||(free&&p.queued)||walk){
      const queued=p.queued,finish=!queued?null:M.kind?movePose(p.move,1,p.moveEntry||POSE.guard,true):playerPose();
      p.lastCompletedMove=p.move;p.move=null;p.arcDone=false;p.lastEnd=G.t+(walk?M.dur-p.moveT:0);if(p.idx===1)p.delayRing=.75;
      if(queued){p.queued=null;startNext(queued,0,finish)}
    }}
  else if(p.castT>0){p.vx*=.8}
  else runControl(p,dt);
  p.delayRing-=dt;
  if(p.onGround)p.coyote=.1;else p.coyote-=dt;
  if(p.jbuf>0&&p.coyote>0&&(!p.move||MOVES[p.move].launch)&&p.dodgeT<=0){
    p.move=null;p.arcDone=false;p.vy=-CFG.jumpV;p.onGround=false;p.coyote=0;p.jbuf=0;p.airUsed=false;
    if(Math.abs(p.vx)>120)p.flipT=.46;
    addAfterimage(p,'#9d7bff',.32,.15);sfx('jump')
  }
  if(!p.onGround&&p.vy<0&&!jumpHeld()&&!p.air)p.vy+=CFG.gravity*dt*.9;
  if(p.flipT>0&&Math.floor(p.flipT*30)%2===0)addAfterimage(p,'#9d7bff',.28,.14);
  if(p.air){p.airAnimT+=dt;if(Math.floor(p.airAnimT*45)%2===0)addAfterimage(p,'#5eead4',.35,.14);
    if(WEAPON_MOVES[p.air])strikeWindow(p.air,p.airAnimT,p.airHit);
    else for(const e of foes()){if(p.airHit.has(e)||e.hidden||e.state==='down')continue;if(Math.abs(e.x-p.x)<32&&Math.abs((e.y-30)-(p.y-20))<46){p.airHit.add(e);
      if(p.air==='comet'){damageFoe(e,17*str(),p.face*230,130,{byPlayer:true,heavy:true});flare(e.x,e.y-34,.25,120,13,'#a9f3e8',.28,true)}
      else{damageFoe(e,15*str(),p.face*85,330,{byPlayer:true,heavy:true});flare(e.x,e.y-34,PI/2,120,13,'#e0c8ff',.28,true)}}}}
  physPlayer(dt,false);
  if(p.onGround&&Math.abs(p.vx)>20){
    const step=Math.floor(p.ph/PI);p.ph+=dt*Math.abs(p.vx)*PI*2/STRIDE(Math.abs(p.vx));
    if(Math.floor(p.ph/PI)!==step&&!p.move&&Math.abs(p.vx)>150)kickDust(p.x+p.face*10,-p.face,2);
  }}
function physPlayer(dt,passive){const p=P;p.vy+=CFG.gravity*dt;p.x+=p.vx*dt;p.y+=p.vy*dt;
  if(passive&&p.onGround)p.vx*=Math.exp(-7*dt);
  if(p.y>=GROUND){const wasAir=!p.onGround;p.y=GROUND;if(wasAir){onLand()}p.vy=0;p.onGround=true}else p.onGround=false;
  const L=G.camX+10,Rb=G.lock?G.lock.r-10:G.camX+W-10;p.x=clamp(p.x,L,Rb)}
function onLand(){const p=P;p.landT=p.air?.22:.12;p.landHard=!!p.air;p.flipT=0;sfx('land');dust(p.x,GROUND);p.airUsed=false;
  if(p.air==='meteor'){G.shake=9;G.rings.push({x:p.x,y:GROUND-4,r:6,max:90,life:.38,c:'#46e6d1',flat:true});G.rings.push({x:p.x,y:GROUND-4,r:4,max:58,life:.28,c:'#c084fc',flat:true});sfx('heavy');
    for(const e of foes()){if(Math.abs(e.x-p.x)<84&&!e.hidden&&e.y>GROUND-40)damageFoe(e,24*str(),Math.sign(e.x-p.x||1)*175,320,{byPlayer:true,heavy:true})}}
  p.air=null}

/* ================= SPARKS AND DUST ================= */
function spark(x,y,c,n){for(let i=0;i<n;i++){const a=R()*PI*2,s=rr(80,300);G.parts.push({x,y,vx:Math.cos(a)*s,vy:Math.sin(a)*s,life:rr(.15,.35),max:.35,c,s:rr(1.5,3),line:1})}}
function dust(x,y){for(let i=0;i<6;i++)G.parts.push({x:x+rr(-8,8),y:y-2,vx:rr(-70,70),vy:rr(-50,-10),life:.4,max:.4,c:'rgba(180,190,220,.5)',s:rr(2,4)})}
function smoke(x,y){for(let i=0;i<14;i++){const a=R()*PI*2;G.parts.push({x,y,vx:Math.cos(a)*rr(30,110),vy:Math.sin(a)*rr(30,110),life:.6,max:.6,c:'rgba(140,110,200,.6)',s:rr(4,8)})}}
function addNum(x,y,t,c){G.nums.push({x,y,t,c,life:.8})}

/* ================= WHICH POSE TO SHOW ================= */
function playerPose(){
 const p=P,kind=armedKind(),A=(key,po,dur,back)=>animTo(p,key,po,dur,back);
 const flip=()=>{
  const u=clamp(1-p.flipT/.46,0,1),o=lerpPose(POSE.tuck,POSE.fall,ease(clamp((u-.72)/.28,0,1)));
  o.crot=TAU*(u*.6+.4*ease(u));if(kind){o.wA=GRIPS[kind].guard.wA;o.wB=GRIPS[kind].guard.wB;o.cL=8}
  return A('flip',o,.07);
 };
 const airborne=()=>p.flipT>0?flip():p.vy<0?A('jump',POSE.jump,.08):A('fall',POSE.fall,.16);
 if(G.type==='chase'){
  if(p.climb)return A('climb',lerpPath([POSE.climb1,POSE.climb1,POSE.climb2,POSE.land],p.climb.t/.3),.05);
  if(p.swing){const th=p.swing.th;return A('swing',{...POSE.hang,rot:-th,fT:.25+th*.7,fS:th*.5-.2,bT:-.1+th*.5,bS:th*.4-.5},.08)}
  if(p.slideT>0)return A('slide',POSE.slide,.09,true);
  if(p.stumbleT>.2)return A('stumble',lerpPose(POSE.hurtLo,runPose(p.ph),.35),.06);
  if(!p.onGround)return p.vault?A('vault',lerpPose(POSE.vault1,POSE.vault2,ease(clamp((p.vy+380)/560,0,1))),.06):airborne();
  return p.landT>0?A('land',lerpPose(POSE.land,runPose(p.ph),.45),.05):A('run',runPose(p.ph,1.06),.1);
 }
 if(p.state==='dead')return p.onGround&&p.deadT>.2?A('down',{...POSE.down,crot:p.fin||-PI/2},.1):A('dead',airPose(p,p.deadT),.05);
 if(p.hurtT>0)return A('hurt'+p.moveN,p.moveN%2?POSE.hurt:POSE.hurtLo,.06,true);
 if(p.blessT>0)return p.blessT>blessRecovery?A('blessFold',POSE.blessFold,blessWindup):A('blessOpen',lerpPose(POSE.blessOpen,restPose(kind,p.at),ease(clamp(1-p.blessT/blessRecovery,0,1))),.07,true);
 if(p.dodgeT>0)return A('dodge'+p.moveN,p.dodgeKind==='dash'?POSE.dash:POSE.slip,.06,true);
 if(p.air){
  if(WEAPON_MOVES[p.air])return A('air'+p.moveN,movePose(p.air,clamp(p.airAnimT/MOVES[p.air].dur,0,1),p.airEntry,true),0);
  if(p.air==='comet')return A('comet',POSE.comet,.09,true);
  return A('meteor',{...POSE.meteor,crot:TAU*ease(clamp(p.airAnimT/.2,0,1))},.06);
 }
 if(p.move)return A('move'+p.moveN,movePose(p.move,p.moveT/MOVES[p.move].dur,p.moveEntry||POSE.guard,Boolean(p.queued)),0);
 if(p.castV>0&&(p.castT>0||(p.onGround&&Math.abs(p.vx)<40)))return A('cast'+p.castKey,castPose(p),.05);
 if(!p.onGround)return airborne();
 const v=Math.abs(p.vx),running=()=>{const r=runFor(kind,p.ph,clamp(v/CFG.run,.45,1));r.lean+=.3*(p.push||0);return r};
 if(p.landT>0&&(p.landHard||v<90))return A('land',p.landHard?POSE.landH:POSE.land,.05);
 if(p.pivot)return A('plant',POSE.plant,.07);
 if(p.skidT>0)return A('skid',lerpPose(restPose(kind,p.at),POSE.skid,ease(clamp(v/110,0,1))),.07);
 if(p.landT>0)return A('run',lerpPose(running(),{...POSE.land,g:0,hy:20},.4*p.landT/.12),.06);
 if(v>25)return A('run',running(),.09);
 return A('rest',restPose(kind,p.at),.17);
}
function captainOpts(){
 const {weapon,armor,outfit}=loadout();
 return {armor:save.showArmor?(save.armorItem?armor.color:save.glassSet?'#9fe8f7':save.armor>0?armor.color:null):null,
 scarf:outfit.scarf?'#34d399':null,scarfD:'#0d9488',wraps:true,wrapCol:outfit.wrap,rimC:outfit.color,
 eyeCol:P&&P.counter>0?'#ffcf6b':'#f8fafc',velX:P?P.vx:0,
 back:!PAIRED.has(weapon.kind)||G?.type==='chase'?null:(c,J,p,m)=>drawGear(c,J,weapon,m,'back'),
 front:weapon.kind==='none'||G?.type==='chase'?null:(c,J,p,m)=>drawGear(c,J,weapon,m)};
}
const LIMB={...Object.fromEntries(Object.keys(WEAPON_MOVES).map(k=>[k,'fh'])),jab:'fh',cross:'bh',hook:'fh',backfist:'fh',uppercut:'bh',front:'ff',heel:'bf',round:'ff',sweep:'ff',bodyStraight:'bh',overhand:'bh',snapKick:'ff',sideKick:'bf',axeKick:'ff',flyingKnee:'bk',palmStrike:'fh',tornadoKick:'ff',comet:'fh',meteor:'ff'};
function groundShadow(x,y,sc,a=1){if(!G||G.type==='chase')return;const h=Math.max(0,GROUND-y),k=Math.max(.25,1-h/140);ctx.fillStyle=`rgba(0,0,0,${.38*k*a})`;ctx.beginPath();ctx.ellipse(x,GROUND+1.5,15*sc*k,3.2*k,0,0,7);ctx.fill()}
function drawPlayer(refl){const p=P,y=p.y-blessLift();let po=playerPose();if(p.turn>0&&!p.move)po={...po,yaw:po.yaw+PI*p.turn};const o=captainOpts();o.rimKey='captain';
  let sq=0;if(G.type!=='chase'||!p.swing){if(p.landT>0)sq=.13*Math.min(1,p.landT/.12);else if(!p.onGround&&p.vy<-250)sq=-.07}
  if(refl){drawStick(ctx,p.x,y,p.face,po,PALS.captain,Object.assign({rim:false,sq},o));return}
  groundShadow(p.x,y,1);
  for(const ghost of p.afterimages)drawGhost(ctx,ghost);
  if(p.counter>0){
    ctx.save();ctx.strokeStyle='#ffcf6b';ctx.shadowColor='#ffcf6b';ctx.shadowBlur=10;ctx.lineWidth=1.6;
    ctx.globalAlpha=.45+.25*Math.sin(perfNow*22);
    ctx.beginPath();ctx.ellipse(p.x,p.y-30,22,40,0,0,7);ctx.stroke();ctx.restore();
  }
  if(p.flow>=60){
    ctx.save();ctx.strokeStyle='#46e6d1';ctx.globalAlpha=.25+.15*Math.sin(perfNow*14);ctx.lineWidth=1.4;
    ctx.beginPath();ctx.ellipse(p.x,p.y-30,19,38,0,0,7);ctx.stroke();ctx.restore();
  }
  const moveKey=p.air||p.move,stamp=p.air?p.airAnimT:p.moveT,limb=p.air&&!WEAPON_MOVES[p.air]?LIMB[p.air]:null;
  if(moveKey&&!limb)drawSwoosh(ctx,p.x,y,p.face,moveKey,stamp,(p.air?p.airEntry:p.moveEntry)||POSE.guard,
   p.counter>0?'#ffcf6b':MOVES[moveKey].kind?loadout().weapon.color:LIMB[moveKey][1]==='h'?'#46e6d1':'#c084fc');
  if(!p.smear)p.smear=[];
  if(!limb||moveKey!==p.smearMove||stamp<p.smearStamp)p.smear.length=0;
  const sm=p.smear,kick=limb==='ff';
  if(sm.length>1){
   const ink=p.counter>0?'#ffcf6b':kick?'#c084fc':'#46e6d1';
   ctx.save();ctx.shadowColor=ink;ctx.shadowBlur=8;
   for(let i=1;i<sm.length;i++){
    const fade=i/sm.length;
    ctx.globalAlpha=.14+.58*fade;
    seg(ctx,sm[i-1],sm[i],1.4+3.6*fade,1.4+(kick?6:4)*fade,ink);
   }
   ctx.restore();
  }
  let a=1;if(p.inv>0&&p.hurtT<=0&&p.dodgeT<=0&&!G.cleared&&Math.floor(perfNow*20)%2)a=.5;
  const out=limb?{}:null;
  drawStick(ctx,p.x,y,p.face,po,PALS.captain,Object.assign({alpha:a,sq,out},o));
  if(out&&out[limb]&&(stamp!==p.smearStamp||moveKey!==p.smearMove)){
   sm.push(out[limb]);if(sm.length>7)sm.shift();
  }
  p.smearStamp=stamp;p.smearMove=moveKey;
  if(p.delayRing>0&&p.delayRing<.59&&!p.move){const k=1-(p.delayRing/.59);ctx.strokeStyle='rgba(255,207,107,.85)';ctx.lineWidth=2.2;ctx.beginPath();ctx.arc(p.x,p.y-82,6,-PI/2,-PI/2+PI*2*k);ctx.stroke()}}

/* ================= WEAPON DRAWING ================= */
/* Hand-held shapes, drawn along +y from the grip. */
function pairedShape(c,kind,color,flat,back){
 const tone=x=>flat?color:x;
 if(kind==='sai'){
  seg(c,[0,-5],[0,2],2.2,2.2,tone('#6a2f3a'));seg(c,[0,2],[0,18],2.4,.6,color);
  c.strokeStyle=color;c.lineWidth=1.4;c.lineCap='round';c.beginPath();c.moveTo(-4.6,8.5);c.quadraticCurveTo(-4.4,2.5,0,2.5);c.quadraticCurveTo(4.4,2.5,4.6,8.5);c.stroke();
 }else if(kind==='axes'){
  seg(c,[0,-6],[0,23],2.4,2.4,tone('#6b4a33'));c.fillStyle=color;
  c.beginPath();c.moveTo(0,13);c.quadraticCurveTo(5,12,10.5,9);c.quadraticCurveTo(13,16.5,10.5,24);c.quadraticCurveTo(5,21,0,20.5);c.closePath();c.fill();
  if(!flat){c.strokeStyle='#fff';c.lineWidth=1;c.beginPath();c.moveTo(10.5,9);c.quadraticCurveTo(13,16.5,10.5,24);c.stroke();c.fillStyle='#8c94a8';c.beginPath();c.moveTo(0,14);c.lineTo(-4,16.5);c.lineTo(0,19);c.fill()}
 }else if(kind==='fans'){
  const n=6,open=.78,rib=i=>-open+2*open*i/n;c.fillStyle=tone(back?'#8f73c4':color);c.beginPath();c.moveTo(0,0);
  for(let i=0;i<=n;i++){const a=rib(i),b=a+open/n;c.lineTo(Math.sin(a)*18,Math.cos(a)*18);if(i<n)c.lineTo(Math.sin(b)*16.2,Math.cos(b)*16.2)}
  c.closePath();c.fill();
  if(!flat){c.strokeStyle='#f3eeff';c.lineWidth=.8;c.beginPath();for(let i=0;i<=n;i++){c.moveTo(0,0);c.lineTo(Math.sin(rib(i))*18,Math.cos(rib(i))*18)}c.stroke();
   c.strokeStyle='#d8b45a';c.lineWidth=1.3;c.beginPath();c.arc(0,0,11.5,PI/2-open,PI/2+open);c.stroke()}
 }else{
  seg(c,[0,-6],[0,13],2.4,2.4,tone('#4a3550'));c.fillStyle=color;
  c.beginPath();c.moveTo(-1.5,12);c.quadraticCurveTo(9,12,15,3);c.quadraticCurveTo(12,17,-1.5,16);c.closePath();c.fill();
 }
}
function drawGear(c,J,weapon,monoColor,layer){
 const po=J.po;
 const color=monoColor?'#e0d7ec':weapon.color;
 const blade=(hand,angle,long)=>{
  const dx=Math.sin(angle),dy=Math.cos(angle),end=[hand[0]+dx*long-dy*2,hand[1]+dy*long+dx*2];
  seg(c,[hand[0]-dx*5,hand[1]-dy*5],hand,2.6,2.6,'#2c253c');
  const guard=[hand[0]+dx*4,hand[1]+dy*4];seg(c,hand,guard,2.8,2.8,'#2c253c');
  seg(c,[guard[0]-dy*3,guard[1]+dx*3],[guard[0]+dy*3,guard[1]-dx*3],2,2,color);
  seg(c,guard,end,3.5,.8,color);
 };
 if(weapon.kind==='katana'){
  blade(J.fh,po.wA,35);
  if(weapon.enchant==='storm'&&!monoColor){
   const [x,y]=J.fh,dx=Math.sin(po.wA),dy=Math.cos(po.wA),flutter=Math.sin(perfNow*22+x)*2;
   c.save();c.strokeStyle='#83d9ff';c.lineWidth=1.35;c.shadowColor='#4dbcff';c.shadowBlur=7;
   c.beginPath();c.moveTo(x+dx*8,y+dy*8);c.lineTo(x+dx*16-dy*4,y+dy*16+dx*4);
   c.lineTo(x+dx*22+dy*flutter,y+dy*22-dx*flutter);c.lineTo(x+dx*31-dy*2,y+dy*31+dx*2);c.stroke();c.restore();
  }
 }
 if(weapon.kind==='dual')layer==='back'?blade(J.bh,po.wB,19):blade(J.fh,po.wA,19);
 if(weapon.kind==='staff'){
  const dx=Math.sin(po.wA),dy=Math.cos(po.wA),hand=J.fh,tip=[hand[0]+dx*32,hand[1]+dy*32];
  seg(c,[hand[0]-dx*23,hand[1]-dy*23],tip,3.3,3.6,color);
  if(weapon.enchant==='ember'){
   seg(c,[tip[0]-dy*7,tip[1]+dx*7],[tip[0]+dy*7,tip[1]-dx*7],8,8,color);
   if(!monoColor){
    c.save();c.shadowColor='#ff592d';c.shadowBlur=10;
    for(let i=0;i<3;i++){
     const t=(perfNow*3+i*.32)%1;
     c.globalAlpha*=(i===0?.82:1);c.fillStyle=i%2?'#fff0a3':'#ff874a';
     c.beginPath();c.ellipse(tip[0]+Math.sin(i*2+t*4)*7,tip[1]-2-t*12,2.3,4*(1-t)+1,.3,0,PI*2);c.fill();
    }
    c.restore();
   }
  }
 }
 if(weapon.kind==='nunchaku'){
  const wood=monoColor?color:'#5a3b2c',a=along(J.fh,po.wA,-3),b=along(J.fh,po.wA,10),j=along(b,po.wB,4),t=along(j,po.wB,13);
  seg(c,a,b,3.2,3.2,wood);seg(c,b,j,1.3,1.3,monoColor?color:'#cfd6e2');seg(c,j,t,3.2,3.4,wood);
  if(!monoColor){dot(c,b,1.8,color);dot(c,j,1.8,color);dot(c,t,1.8,color)}
 }
 if(['sai','fans','axes'].includes(weapon.kind)||(weapon.kind==='sickle'&&layer==='back')){
  const back=layer==='back',hand=back?J.bh:J.fh;
  c.save();c.translate(...hand);c.rotate(-(back?po.wB:po.wA));pairedShape(c,weapon.kind,color,monoColor,back);c.restore();
 }
 if(weapon.kind==='sickle'&&layer!=='back'){
  const ball=along(J.fh,po.wA,po.cL),sag=Math.max(0,20-po.cL*.35);
  c.save();c.strokeStyle=color;c.lineWidth=1.5;c.setLineDash([2.4,1.3]);c.beginPath();c.moveTo(...J.bh);
  c.quadraticCurveTo((J.fh[0]+J.bh[0])/2,(J.fh[1]+J.bh[1])/2+9,...J.fh);
  c.quadraticCurveTo((J.fh[0]+ball[0])/2,(J.fh[1]+ball[1])/2+sag,...ball);c.stroke();c.restore();
  dot(c,ball,4.4,monoColor?color:'#4b5263');if(!monoColor)dot(c,[ball[0]-1.3,ball[1]-1.4],1.4,color);
 }
 if(weapon.kind==='rope'){
  const tip=along(J.fh,po.wA,po.cL),sag=Math.max(0,20-po.cL*.35);
  c.strokeStyle=color;c.lineWidth=1.35;c.lineCap='round';c.beginPath();c.moveTo(...J.bh);
  c.quadraticCurveTo((J.fh[0]+J.bh[0])/2,(J.fh[1]+J.bh[1])/2+9,...J.fh);
  c.quadraticCurveTo((J.fh[0]+tip[0])/2,(J.fh[1]+tip[1])/2+sag,...tip);c.stroke();
  seg(c,tip,along(tip,po.wA,9),4,.4,color);
 }
}

/* ================= IMPACT FRAME ================= */
function drawImpact(){const a=G.impactAt;const sxp=a.x-G.camX;ctx.fillStyle='#0c0e1a';ctx.fillRect(0,0,W,H);
  const r=rng(Math.floor(perfNow*60));
  ctx.strokeStyle=a.tint||'#46e6d1';ctx.lineWidth=2.2;ctx.beginPath();
  for(let i=0;i<36;i++){const an=r()*PI*2,r0=20+r()*26;ctx.moveTo(sxp+Math.cos(an)*r0,a.y+Math.sin(an)*r0);ctx.lineTo(sxp+Math.cos(an)*900,a.y+Math.sin(an)*900)}
  ctx.stroke();
  ctx.strokeStyle='#f8fafc';ctx.lineWidth=1.4;ctx.beginPath();
  for(let i=0;i<22;i++){const an=r()*PI*2,r0=32+r()*38;ctx.moveTo(sxp+Math.cos(an)*r0,a.y+Math.sin(an)*r0);ctx.lineTo(sxp+Math.cos(an)*900,a.y+Math.sin(an)*900)}
  ctx.stroke();
  ctx.save();ctx.translate(-G.camX,0);
  drawStick(ctx,P.x,P.y,P.face,playerPose(),mono('#f8fafc'),{...captainOpts(),rim:true,rimC:a.tint||'#46e6d1'});
  if(a.e){const D=CFG.enemies[a.e.type];drawStick(ctx,a.e.x,a.e.y,a.e.face,enemyPose(a.e),mono('#ff6b7a'),{rim:true,rimC:'#ffffff',scale:D.scale||1,weapon:D.wpn,acc:D.acc==='band'?null:D.acc,bulk:D.bulk})}
  ctx.restore()}
