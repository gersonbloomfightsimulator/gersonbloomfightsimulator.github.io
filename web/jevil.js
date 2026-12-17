'use strict';
// Chapter 1. All encounter coordinates use the 640 x 480 battle canvas.
const Jevil=(()=>{
const art=new Image(),rects={"gate":[0,0,349,185],"open":[351,0,79,181],"susFace":[432,0,76,81],"ralFace":[0,187,85,83],"walk":[87,187,53,150],"j0":[142,187,66,62],"j1":[210,187,66,61],"j2":[278,187,66,62],"j3":[346,187,65,59],"kris":[413,187,52,57],"susie":[0,339,75,54],"ral":[77,339,42,60],"castK":[121,339,58,46],"castS":[181,339,62,67],"castR":[245,339,64,46],"guard":[311,339,58,139],"duck":[371,339,41,41],"horse":[414,339,58,45],"blade":[0,480,74,106],"knife":[76,480,39,39],"red":[117,480,72,77],"spade":[191,480,27,26],"head0":[220,480,25,21],"head1":[247,480,25,21],"head2":[274,480,25,21],"shield0":[301,480,19,18],"shield1":[322,480,19,18],"shield2":[343,480,19,18]};
art.src='jevil.png';
function draw(id,x,y,scale=4/3,angle=0,flip=1){
 if(!art.naturalWidth)return;
 const [u,v,w,h]=rects[id];
 ctx.save();ctx.translate(round(x),round(y));ctx.rotate(angle);ctx.scale(flip,1);
 ctx.drawImage(art,u,v,w,h,-round(w*scale/2),-round(h*scale/2),round(w*scale),round(h*scale));ctx.restore();
}
let track,clips,loading,playing=false;
const voices=new Set();
function sync(){
 if(!playing||muted||paused){
  for(const src of voices)src.stop();
  voices.clear();
 }
 if(!track)return;
 if(!playing||muted||paused)track.pause();
 else if(track.paused)track.play().catch(()=>{});
}
function stop(){
 playing=false;sync();if(track)track.currentTime=0;
}
function voice(i){
 if(!clips||muted||!audio)return;
 const src=audio.createBufferSource(),gain=audio.createGain();
 src.buffer=clips;gain.gain.value=i===3?.47:.95;
 voices.add(src);src.onended=()=>voices.delete(src);
 src.connect(gain);gain.connect(audio.destination);src.start(0,i*2,i===3?.58:1.85);
}
const intro=[
 'UEE HEE HEE, THE KEY, THE KEY!','A MARVEL, A MARVEL!','WON\'T YOU LET ME OUT?',
 'Use Key','(You put the Door Key in front of the Door.)','(The Door Key created a door.)',
 'UEE HEE!\nVISITORS, VISITORS!\nNOW WE CAN PLAY, PLAY!',
 'THEN, AFTER YOU, I CAN PLAY WITH EVERYONE ELSE, TOO!',
 'So what are we playing, exactly...?','OH, IT\'S JUST A SIMPLE NUMBERS GAME.',
 'WHEN YOUR HP DROPS TO 0, YOU LOSE!',
 'So that\'s the kinda game you wanna play, huh...?','Then, I gotta warn you...',
 'You\'re dealing with a couple of sharks.',
 'UEE HEE HEE! SHARK-TO-SHARK! I WOULDN\'T HAVE IT ANY OTHER WAY!',
 'NOW, NOW!!\nLET THE GAMES BEGIN!!'
];
const outro=[
 'WHAT FUN!!!\nI\'M EXHAUSTED!!!\nYOU KIDS TIRED ME UP!!',
 'NOW I WILL SLEEP FOR THE OTHER 100 YEARS.',
 'UNFORTUNATELY, YOU KIDS CANNOT HAVE SUCH A PLEASANT DREAM.',
 'FROM NOW, A NIGHTMARE WILL AWAKEN IN YOUR HEARTS.',
 "IN THE SHADOW OF THE KNIGHT'S HAND...",'LIGHTNERS, CAN YOU STOP IT?',
 'UEE HEE HEE!!','EITHER WAY, A MISCHIEF-MISCHIEF, A CHAOS-CHAOS...',
 'LIGHTNERS!\nFROM INSIDE YOUR LITTLE CELL!!','(JEVILSTAIL was added to your ARMORs.)'
];
// The recorded pacifist run. Durations measure the visible green frame,
// except for the full-screen segment at 344.5–365.1 seconds.
const script=[
 ['volley',7.7,0,'CHAOS, CHAOS.\n\nCATCH ME\nIF YOU CAN!'],
 ['ring',8,0,'SHALL WE PLAY\nTHE RING-\nAROUND?'],
 ['hearts',8.2,3,'MY HEARTS GO\nOUT TO ALL\nYOU SINNERS!'],
 ['knives',8,2,"HA, HA, LET'S\nMAKE THE\nDEVILSKNIFE!"],
 ['carousel',7.6,1,"PIP PIP,\nLET'S RIDE THE\nCAROUSEL!"],
 ['clubs',9.8,3,'HEE HEE,\nHAVING FUN!?\nJOIN THE CLUB!'],
 ['diamonds',7.7,1,'HEARTS,\nDIAMONDS,\nI CAN DO\nANYTHING!'],
 ['ring',7.9,0,'WHO KEEPS\nSPINNING THE\nWORLD\nAROUND?'],
 ['ducks',7.6,0,'YOU KIDS ARE\nREALLY\nKEEPING UP!'],
 ['spades',8.9,3,'NU-HA!!\nI NEVER HAD\nSUCH FUN!!'],
 ['clover',7.2,2,'A BEAUTY IS\nJOYING IN\nMY HEART!'],
 ['redknife',7.9,0,'EVEN\nDEVILSKNIFE\nIS SMILING!'],
 ['warp',7.9,0,"IT'S SO\nEXCITING...\nI CAN'T\nTAKE IT!!"],
 ['bomb',10.5,3,'THIS IS IT,\nBOISENBERRY!'],
 ['diamonds',8.2,1,'ENOUGH!!\nYOU KIDS\nTIRED ME UP!'],
 ['final',20.6,3,"KIDDING!!\nHERE'S MY\nFINAL CHAOS!"],
 ['ring',7.8,0,'I CAN DO\nANYTHING!!'],
 ['bomb',10.8,3,'THIS BODY\nCANNOT BE\nKILLED!'],
 ['redknife',7.7,1,"PLEASE, IT'S\nJUST A\nSIMPLE\nCHAOS."],
 ['ducks',7.7,1,'THIS BODY\nCANNOT BE\nKILLED!'],
 ['volley',7.9,0,'I CAN DO\nANYTHING!!']
];
const inventory=['Manual','Dark Candy','Dark Candy','Top Cake','LancerCookie','ChocDiamond','ChocDiamond','ReviveMint','ChocDiamond','RouxlsRoux','RouxlsRoux','ChocDiamond'];
const descriptions={Manual:'Read outside', 'Dark Candy':'40 HP','Top Cake':'All HP',LancerCookie:'50 HP',ChocDiamond:'30-50 HP',ReviveMint:'Revive',RouxlsRoux:'50 HP'};
const ready=g=>g.tired>=20;
function start(g,retry){
 stop();
 if(typeof Audio!=='undefined'){
  if(!track){track=new Audio('revolving.mp3');track.volume=.77;track.loop=true}
  if(audio&&!loading)loading=fetch('chaos.mp3').then(r=>r.arrayBuffer()).then(b=>audio.decodeAudioData(b)).then(b=>clips=b).catch(()=>{loading=null});
 }
 g.bag=inventory.map(name=>({name}));g.page=0;g.decline=false;g.lastChoice=[0,0,0];
 if(retry)begin(g);else phase(g,'intro');
}
function begin(g){playing=true;sync();menu(g)}
function prepare(g){
 g.pattern=g.turn<21?g.turn:16+(g.turn-16)%5;
 [g.wave,g.duration,g.target,g.line]=script[g.pattern];
 g.sub=null;g.cursor=0;g.choice=g.lastChoice[g.team.indexOf(actor(g))];g.exposed=false;
}
function list(g){
 const id=actor(g).id;
 switch(g.sub){
  case 'enemy':return [['Jevil',0,'']];
  case 'allies':return g.team.map(p=>[p.name,0,p.hp+'/'+p.max]);
  case 'bag':return g.bag.filter(o=>!g.commands.some(c=>c.item===o)).map(o=>[o.name,0,descriptions[o.name],o]);
  case 'act':return [['Check',0,'Stats'],['Pirouette',20,'Spin'],['Hypnosis',50,'Induce tired']];
  case 'magic':return id==='ral'?[['Pacify',16,'Tired foe'],['Heal Prayer',32,'Heal ally']]:[['Rude Buster',50,'Damage']];
  default:return ['Fight',id==='kris'?'Act':'Magic','Item','Spare','Defend'].map(name=>[name,0,'']);
 }
}
function warn(g,msg){g.message=msg;tone(115,.12)}
function sub(g,s){g.sub=s;g.cursor=0;g.message='';tone(480)}
function commit(g){
 const c=g.pending;c.p=actor(g);c.choice=g.choice;
 g.commands.push(c);g.index++;g.lastChoice[g.team.indexOf(c.p)]=g.choice;
 g.message='';g.sub=null;tone(660);
 if(c.action!=='Hypnosis'&&actor(g)){g.choice=g.lastChoice[g.team.indexOf(actor(g))];return}
 g.tp=clamp(available(g),0,100);
 g.bars=g.commands.filter(c=>c.action==='Fight');
 g.bars.forEach((b,i)=>b.target=.95+i*.34+random()*.14);
 if(g.bars.length)phase(g,'strike');else resolve(g);
}
function accept(g){
 const [name,cost,,item]=list(g)[g.sub?g.cursor:g.choice];
 if(!g.sub){
  g.pending={action:name,cost:name==='Defend'?-16:0};
  if(name==='Defend')return commit(g);
  if(name==='Item'){
   if(g.bag.length<=g.commands.filter(c=>c.item).length)return warn(g,'No items left.');
   return sub(g,'bag');
  }
  return sub(g,name==='Magic'?'magic':'enemy');
 }
 if(g.sub==='enemy'){
  if(g.pending.action==='Act')return sub(g,'act');
  return commit(g);
 }
 if(g.sub==='allies'){
  g.pending.target=g.team[g.cursor];return commit(g);
 }
 if(cost>available(g))return warn(g,'Not enough TP!');
 if(name==='Hypnosis'&&g.active.length!==3)return warn(g,'All three must be up.');
 if(name==='Manual')return warn(g,'Read it outside battle.');
 if(name==='Pacify'&&!ready(g))return warn(g,'Jevil is not tired yet.');
 g.pending={action:name,cost,item};
 if(name==='Heal Prayer'||(item&&name!=='Top Cake'))return sub(g,'allies');
 if(g.sub==='magic')return sub(g,'enemy');
 commit(g);
}
function back(g){
 const c=g.pending;
 if(g.sub==='act'){sub(g,'enemy');return}
 if(g.sub==='allies'||(g.sub==='enemy'&&['Pacify','Rude Buster'].includes(c.action))){
  sub(g,c.item?'bag':'magic');g.cursor=max(0,list(g).findIndex(a=>c.item?a[3]===c.item:a[0]===c.action));return;
 }
 if(g.sub)sub(g,null);
 else if(g.index){g.index--;g.choice=g.commands.pop().choice;g.message='';tone(260)}
}
function input(g,k){
 const dx=+(k==='right')-+(k==='left'),dy=+(k==='down')-+(k==='up');
 if(g.phase==='intro'||g.phase==='outro'){
  const opening=g.phase==='intro',lines=opening?intro:outro;
  if(k==='x')return opening?begin(g):finish(g,true);
  if(opening&&g.page===3&&(dx||dy)){g.decline=!g.decline;tone(500)}
  if(k!=='z')return;
  if(opening&&g.page===3&&g.decline)return leave();
  if(g.t<lines[g.page].length/36&&!(opening&&g.page===3)){g.t=lines[g.page].length/36+.01;return}
  if(++g.page===lines.length)return opening?begin(g):finish(g,true);
  g.t=0;tone(490,.06);return;
 }
 if(g.phase==='strike'){if(k==='z')strike(g);return}
 if(g.phase==='result'&&k==='z'&&g.t>.36)return after(g);
 if(g.phase==='talk'&&k==='z'&&g.t>.35)return waveStart(g);
 if(g.phase!=='menu')return;
 if(k==='x')return back(g);
 if(k==='z')return accept(g);
 if(!dx&&!dy)return;
 g.message='';tone(520,.04);
 const n=list(g).length;
 if(!g.sub)g.choice=(g.choice+dx+dy+5)%5;
 else if(['act','bag'].includes(g.sub)){
  let i=g.cursor;
  if(dx)i=(i+dx+n)%n;
  else i=(i+2*dy+2*Math.ceil(n/2))%(2*Math.ceil(n/2));
  g.cursor=min(i,n-1);
 }else g.cursor=(g.cursor+dx+dy+n)%n;
}
function restore(p,n){
 const initial=p.hp;p.hp=min(p.max,p.hp+n);p.down=0;
 p.float=p.hp===p.max?'MAX':'+'+(p.hp-initial);p.flash=1.15;p.healed=true;
 tone(395,.35,.045,'triangle',940);
}
function spin(g){
 g.tired++;
 switch(g.turn%9){
  case 0:return 'What! Nothing happened!';
  case 1:g.defBreak=true;return "Jevil's defense dropped!";
  case 2:g.shorten=1.2;return 'The next attack is shorter!';
  case 3:g.boost=true;return 'A little more TP on grazing!';
  case 4:g.slow=.24;return 'The next attack weakened!';
  case 5:restore(g.team.slice().sort((a,b)=>a.hp/a.max-b.hp/b.max)[0],45);return 'The carousel heals an ally!';
  case 6:g.tp+=30;return 'The world spun! +30 TP!';
  case 7:g.exposed=true;return 'Everyone feels dizzy!';
  case 8:g.team.forEach(p=>restore(p,30));return 'Everyone regained HP!';
 }
}
function resolve(g){
 phase(g,'result');g.log=[];g.damage=0;g.slow=0;g.boost=false;g.shorten=0;g.hypno=false;g.spin=false;
 for(const c of g.commands){
  const {action:a,p,target:q,item}=c;let msg;
  if(item){
   g.bag.splice(g.bag.indexOf(item),1);
   if(a==='Top Cake')g.team.forEach(p=>restore(p,p.max));
   else restore(q,a==='Dark Candy'?40:a==='ChocDiamond'&&q.id!=='kris'?30:a==='ReviveMint'?q.max:50);
   msg=p.name+' used the '+a+'!';
  }else switch(a){
   case 'Fight':case 'Rude Buster':{
    const n=round((a==='Fight'?({kris:110,susie:134,ral:88}[p.id])*(.22+.78*c.quality):237)*(g.defBreak?1.15:1));
    if(a==='Fight')g.tp+=round(c.quality*5);
    g.damage+=n;msg=p.name+' hit Jevil for '+n+'!';break;
   }
   case 'Defend':p.guard=true;break;
   case 'Check':msg='JEVIL - AT 10 DF 5. '+g.hp+' HP.';break;
   case 'Spare':msg=ready(g)?'Try Pacify!':'Jevil is still playing!';break;
   case 'Heal Prayer':restore(q,55);msg='Ralsei cast HEAL PRAYER!';break;
   case 'Pirouette':g.spin=true;msg=spin(g);break;
   case 'Hypnosis':
    g.hypno=true;g.tired+=2;g.slow=.22;
    g.log=[[ 'Kris gazed strangely!', 'Susie spun something around!', 'Ralsei chanted something!' ][g.turn%3],
     "JEVIL's next attack weakened!",ready(g)?'JEVIL looks exhausted!':'JEVIL became more TIRED!'];
    tone(720,.85,.065,'sine',122);break;
   case 'Pacify':g.pacified=true;msg='Ralsei cast PACIFY!';tone(560,1,.07,'sine',1300);break;
  }
  if(msg)g.log.push(msg);
 }
 g.tp=min(100,g.tp);g.hp=max(0,g.hp-g.damage);
 if(g.damage){g.hurt=.47;g.shake=.18;tone(225,.2,.06,'sawtooth',60)}
 if(!g.log.length)after(g);
}
function after(g){
 if(g.pacified){stop();g.page=0;phase(g,'outro');return}
 if(!g.hp){
  if(g.turn>=16)return finish(g,true);
  g.hp=1;g.finishing=true;g.turn=15;prepare(g);
 }
 if(g.target!==3&&g.team[g.target].hp<=0)g.target=g.team.indexOf(g.active[0]);
 phase(g,'talk');
 if(['knives','redknife','final'].includes(g.wave))voice(1);
 else if(g.pattern===0)voice(0);
 else if([4,6,16,20].includes(g.pattern))voice(2);
}
function damage(g){
 if(g.shield>0)return;
 const alive=g.team.filter(p=>p.hp>0),p=g.team[g.target];
 const targets=g.target===3?alive:[p.hp?p:alive[floor(random()*alive.length)]];
 for(const q of targets){
  const base=g.target===3?19:30;
  let amount=round((base+floor(random()*5)-2)*(q.guard?.55:1)*(1-g.slow)*(g.exposed?1.18:1));
  q.hp=max(0,q.hp-amount);q.flash=.83;q.healed=false;q.float=amount;
  if(!q.hp)q.down=0;
 }
 g.hits++;g.shield=1.47;g.shake=.17;tone(173,.19,.08,'sawtooth',39);
 if(!g.team.some(p=>p.hp>0))finish(g,false);
}

// Projectile patterns. Clock time controls the cues. Each moving object
// keeps its own age so Hypnosis can weaken a wave without desyncing cues.
// Seconds from the start of Final Chaos and the illuminated columns.
// Adjacent sweeps overlap during the warning, never during the hit.
const beams=[
 [2.1,60],[2.7,580],[3.5,140,500],[3.94,230],[4.46,140,500],
 [4.85,320],[5.22,410],[5.59,230],[5.9,140,500],[6.25,50,590],
 [6.5,230],[6.7,320],[6.93,140,500],[7.23,320],[7.48,410],
 [7.7,320],[7.98,410],[8.3,140,500],[8.54,320],[8.8,500],
 [9.05,320],[9.3,410],[9.52,320],[9.73,410],[9.94,140,500],
 [10.22,320],[10.5,140,500],[10.72,410],[10.93,230],
 [11.14,140,500],[11.46,50,590],[12.5,50,590],[12.71,140,500],
 [12.92,230,410],[13.32,320],[13.7,230,410],[13.96,140,500],[14.43,50,320,590]
];
function wave(g){
 g.area={x:320,y:171,w:146,h:146};g.soul={x:320,y:171};
 g.duration-=g.shorten||0;g.jx=520;g.jy=180;
 g.final=g.wave==='final';
 if(g.final){g.soul.y=428;g.area={x:320,y:240,w:640,h:480}}
}
function emit(g){
 const {t,wave:id,duration:end}=g;
 const run=(step,fn,from=.16,until=end-.84)=>every(g,'main',from,until,step,fn);
 const point=(angle,r)=>[320+r*cos(angle),171+r*sin(angle)];
 function seal(k,suit){
  const right=k%2===1,x=right?585-(k*23%66):57+k*37%68,y=45+(100*k+floor(k/3)*71)%252;
  const a=aim(g,x,y);
  bullet(g,'seal',x,y,0,0,0,{suit,life:1.13,safe:true});
  if(suit==='♥'){
   for(let j=-3;j<=3;j++){
    const d=a+j*.228;
    for(let m=0;m<2;m++)bullet(g,suit,x,y,cos(d)*(188+m*42),sin(d)*(188+m*42),7,{delay:.52+m*.19});
   }
  }else if(suit==='♣'){
   for(let j=-1;j<=1;j++){
    let d=a+j*.38;
    for(let m=0;m<3;m++)fan(g,suit,x,y,d,179+m*6,1,0,10,{delay:.46+m*.23,spin:j*2+3});
   }
  }else if(suit==='♠'){
   for(let j=0;j<12;j++){
    let d=a+j*tau/12;
    bullet(g,'spade',x,y,0,0,10,{delay:.38,angle:d,launch:d,ox:x,oy:y});
   }
  }else{
   for(let m=0;m<8;m++)fan(g,'♦',x,y,a+sin(m*1.4)*.09,245,1,0,7,{delay:.41+.084*m});
  }
 }
 switch(id){
  case 'volley':case 'warp':{
   const warp=id==='warp',period=warp?.51:.69;
   run(period,k=>{
    const a=k*2.32+.22;
    g.jx=320+(k%2?-1:1)*(175+cos(a)*35);g.jy=165+sin(a)*103;
    if(!warp&&g.turn===0){
     const locations=[[516,143],[217,102],[195,88],[136,132],[174,111],[194,145],[144,139],[517,178],[129,183],[437,198]];
     if(locations[k])[g.jx,g.jy]=locations[k];
    }
    const dir=aim(g,g.jx,g.jy);
    fan(g,warp?'♦':'♠',g.jx,g.jy,dir,warp?235:186,warp?3:5,warp?.31:.29,4);
    if(!warp)voice(3);
   },.47,end-.77);break;
  }
  case 'ring':
   run(2,k=>{
    const gap=floor(random()*10);
    for(let j=0;j<10;j++){
     const a=j*tau/10+k*.103;
     bullet(g,'spade',...point(a,129),0,0,9,{orbit:a,lag:((j+10-gap)%10)*.079,life:2.35});
    }
   },.37,end-1.38);break;
  case 'knives':case 'redknife':
   if(!g.events.blades){
    for(let j=0;j<4;j++)bullet(g,'knife',...point(j*PI/2,195),0,0,9,{base:j*PI/2,life:8.1,delay:.49});
    g.events.blades=1;
   }
   if(id==='redknife')every(g,'red',1.86,end-1.05,2.52,k=>{
    const a=k*2.65+3.63;
    const [x,y]=point(a,173);
    fan(g,'red',x,y,aim(g,x,y),195,1,0,17,{delay:.36,life:2.05});
   });
   break;
  case 'carousel':case 'ducks':{
   if(g.events.ride)break;
   const radius=164;
   for(let j=0;j<8;j++)for(let row=-1;row<=1;row++){
    const a=j*tau/8+.38;
    bullet(g,id==='ducks'&&j%2?'duck':'horse',320,171,0,0,14,{row,base:a,radius,life:8,delay:.38});
   }
   g.events.ride=1;break;
  }
  case 'hearts':case 'clubs':case 'spades':case 'bomb':
   run(({hearts:.99,clubs:.73,spades:.72,bomb:.57})[id],k=>{
    const suit=id==='bomb'?'♣♠♦♣♦♠♥'[k%7]:({hearts:'♥',clubs:'♣',spades:'♠'})[id];
    seal(k,suit);
   },.02,end-1.6);break;
  case 'diamonds':
   run(.166,k=>{
    let x=320+sin(k*.52)*86+(random()-.5)*36;
    bullet(g,'gem',x,380,0,-204-random()*45,7,{base:x,jitter:k});
   },.04,end-.72);break;
  case 'clover':
   run(.83,k=>{
    let a=k*2.399,[x,y]=point(a,170),dir=aim(g,x,y);
    bullet(g,'outline',x,y,0,0,0,{safe:true,life:1});
    for(let j=-1;j<=1;j++)for(let m=0;m<3;m++){
     const d=dir+j*.35;
     bullet(g,'pearl',x,y,cos(d)*197,sin(d)*197,5,{delay:m*.1+.18});
    }
   });break;
  case 'final':
   every(g,'rain',.65,13.9,.37,k=>{
    let x=(k*183+floor(random()*97))%640;
    bullet(g,'blade',x,-72,sin(k*3.24)*69,206+random()*82,15,{life:3,spin:k%2?3:-3});
   });
   while((g.events.column||0)<beams.length){
    const i=g.events.column||0,[at,...xs]=beams[i];
    if(t<at-.61)break;
    for(const x of xs)bullet(g,'beam',x,240,0,0,36,{life:.78,warn:.54});
    g.events.column=i+1;tone(350,.18,.028,'triangle',770);
   }
   if(t>14.65&&!g.events.crash){
    g.events.crash=1;tone(170,4.1,.12,'sawtooth',28);
   }
   break;
 }
}
function move(g,b,dt){
 if(b.delay>0){b.delay-=dt;if(b.delay>0)return;dt=-b.delay}
 const u=b.age+=dt;
 b.x+=dt*b.vx;b.y+=dt*b.vy;
 if(b.orbit!==undefined){
  const a=b.orbit,d=128+max(0,.31-u)*100-max(0,u-.67-b.lag)**2*246;
  b.angle=a+PI;b.x=320+d*cos(a);b.y=171+d*sin(a);
  if(d<1)b.dead=true;
 }else if(b.launch!==undefined){
  const a=b.launch+min(u,.43)*3.5,d=min(47,u*135)+max(0,u-.43)*207;
  b.x=b.ox+d*cos(a);b.y=b.oy+d*sin(a);b.angle=a;
 }else if(b.kind==='knife'){
  const a=b.base+max(0,u-.45)*2.08+.42,d=148*cos(max(0,u-.35)*PI/1.37);
  b.x=320+cos(a)*d;b.y=171+sin(a)*d;
 }else if(b.radius){
  const a=b.base-u*1.52;
  b.x=320+b.radius*cos(a);b.y=171+80*b.row+sin(u*1.35+.7)*min(58,u*23)+cos(a)*27;
  b.depth=sin(a);b.safe=b.depth<.28||u<.35;
 }else if(b.kind==='gem')b.x=b.base+sin(u*5+b.jitter)*10;
 if(u>b.life||b.x< -130||b.x>770||b.y< -159||b.y>600)b.dead=true;
}
function dodge(g,dt){
 const {soul:s,area:{x,y,w,h},t}=g;
 const dx=+keys.has('right')-+keys.has('left'),dy=+keys.has('down')-+keys.has('up');
 const speed=(keys.has('x')?(g.final?139:89):(g.final?300:181))/max(1,hypot(dx,dy));
 s.x=clamp(s.x+dx*speed*dt,x-w/2+8,x+w/2-8);
 s.y=clamp(s.y+dy*speed*dt,y-h/2+8,y+h/2-8);
 g.shield-=dt;
 emit(g);
 if(g.final&&t>=14.6&&t<19.6){
  const bottom=78+(t-14.6)*54-abs(s.x-320)*.38;
  if(s.y<bottom)damage(g);
 }
 if(g.phase!=='wave')return;
 for(const b of g.bullets){
  move(g,b,dt*(1-(b.radius||b.kind==='knife'||b.orbit!==undefined||b.kind==='beam'?0:g.slow*.55)));
  if(b.dead||b.safe||b.delay>0||b.age<b.warn)continue;
  const rx=abs(s.x-b.x),ry=abs(s.y-b.y);
  const d=b.kind==='beam'?rx+3:b.radius?hypot(rx*.77,ry*1.1):b.kind==='gem'?hypot(rx*1.2,ry*.68):hypot(rx,ry);
  if(d<b.r+3){
   damage(g);if(g.phase!=='wave')return;
  }else if(d<b.r+20&&!b.grazed&&g.shield<=0){
   b.grazed=true;g.tp=min(100,g.tp+(g.boost?3:2));g.graze=.105;tone(1290,.053,.023,'sine');
  }
 }
 g.bullets=g.bullets.filter(b=>!b.dead);
 if(t>=g.duration)waveEnd(g);
}
function step(g,dt){
 for(let p of g.team)if(p.flash>0)p.flash-=dt;
 if(playing&&(!track||track.error))music(g);
 if(g.phase==='intro'||g.phase==='outro'){
  if(g.phase==='intro'&&g.page===3)return;
  const msg=(g.phase==='intro'?intro:outro)[g.page];
  if(g.t<msg.length/36&&floor(g.t*15)!==floor((g.t-dt)*15))tone(291,.058,.02,'square',220);
  if(g.t>1.8+msg.length/30)input(g,'z');
 }
 if(g.phase==='strike'&&g.bars.some(b=>b.quality===undefined&&g.t>b.target+.24))strike(g);
 if(g.phase==='result'&&g.t>(g.pacified||g.hypno?3:1.6))after(g);
 if(g.phase==='talk'&&g.t>1.63)waveStart(g);
 if(g.phase==='wave')dodge(g,dt);
}

// Rendering. Keep the stage perspective and combat HUD independent of
// the logical hit boxes. Only the front half of the carousel can hurt.
function poly(points,c){
 ctx.beginPath();points.forEach(([x,y],i)=>i?ctx.lineTo(round(x),round(y)):ctx.moveTo(round(x),round(y)));
 ctx.closePath();ctx.fillStyle=c;ctx.fill();
}
function stage(g,story=false){
 const a=time*.46,spread=story?263:311;
 for(let k=0;k<8;k++){
  let b=a+k*PI/4,d=b+PI/4;
  for(const dir of [-1,1]){
   const point=q=>[320+spread*1.49*cos(q),137+dir*(164+105*sin(q))];
   const p=point(b),q=point(d);
   poly([[320,137],p,q],k%2?'#0d0e50':'#03086c');
  }
 }
 poly([[285,81],[352,81],[320,174]],'#080d60');
 if(!story)for(let j=0;j<24;j++){
  const b=j*tau/24-a*.64;
  if(sin(b)<0)continue;
  const x=320+336*cos(b),w=55*sin(b);
  ctx.save();ctx.globalAlpha=.35;
  poly([[x,137-w],[x+w,137-w*1.2],[x+w+22,137+w],[x+18,137+w]],'#02041c');
  ctx.restore();
 }
}
function lettering(s,x,y,k=2,c=white,center=false){
 ctx.save();ctx.translate(round(x),round(y));
 if(center)ctx.translate(-round((s.length*6-1)*k/2),0);
 ctx.fillStyle=c;let l=0;
 for(const char of s.toUpperCase()){
  for(const [u,v] of pixels[char]||[]){
   const left=round((l+u)*k),top=round(v*k);
   ctx.fillRect(left,top,round((l+u+1)*k)-left,round((v+1)*k)-top);
  }
  l+=6;
 }
 ctx.restore();
}
function print(lines,x,y,step=28,k=3,c=white){
 lines.forEach((msg,j)=>lettering(msg,x,y+j*step,k,c));
}
function wrap(msg,n){
 return msg.split('\n').flatMap(p=>{
  const lines=[''];for(let word of p.split(' ')){
   let i=lines.length-1;
   if(lines[i].length+word.length+1>n)lines.push(word);
   else lines[i]+=(lines[i]?' ':'')+word;
  }
  return lines;
 });
}
function story(g){
 const open=g.phase==='intro',i=g.page,gate=open&&i<6;
 let face=open?(i===8?'ralFace':i===11||i===12||i===13?'susFace':null):null;
 if(gate){
  draw('gate',233,263);
  if(i===5)draw('open',410,265);
  spark(179,298,8+3*sin(time*5),white);
 }else{
  stage(g,true);
  if(!open||i<13)draw('walk',115,200);
  else team(g);
  if(open||i!==9){
   ctx.globalAlpha=open?1:.7+.3*sin(g.t*4);
   draw(!open&&i===0?'j3':'j0',500,262+sin(time*3)*5);
   ctx.globalAlpha=1;
  }else spark(509,261,max(1,18-g.t*19),gold);
  if(open&&i===9)draw('blade',406+sin(g.t*5)*111,280-g.t*178,1.1,g.t*8);
 }
 const top=gate?13:325;
 box(33,top,574,141,'#000');edge(33,top,574,141,white,4);
 for(let x of [33,607])for(let y of [top,top+141]){
  spark(x,y,11,white);edge(x-5,y-5,10,10,violet,2);
 }
 if(face)draw(face,115,top+71,1.22);
 if(gate&&i===3){
  for(let j=0;j<2;j++){
   const active=+g.decline===j;
   if(active)heart(94+308*j,top+67,2);
   label(j?'Do not':'Use Key',115+308*j,top+57,3,active?gold:white);
  }
 }else{
  let text=(open?intro:outro)[i].slice(0,floor(g.t*36));
  const lines=wrap(text,face?22:28);
  print(lines.map((s,n)=>(n===0||text.includes('\n')?'* ':'  ')+s),face?177:55,top+23,36);
 }
 label('Z  NEXT    X  SKIP',385,gate?178:294,2,'#afa7c4');
}
function team(g){
 const spell=g.phase==='result'&&g.hypno;
 g.team.forEach((p,i)=>{
  const fighting=g.phase==='wave'||g.phase==='talk';
  const focus=g.phase==='menu'&&actor(g)===p;
  const target=g.target===3||i===g.target||!g.team[g.target]?.hp;
  let x=[99,109,131][i]+(focus?11:0),y=144+55*i+round(sin(time*4+i)*2);
  ctx.save();
  if(!p.hp)ctx.globalAlpha=.35;
  else if(fighting&&!target)ctx.globalAlpha=.46;
  else if(p.flash>.35&&floor(p.flash*14)%2)ctx.filter='brightness(2.1)';
  if(spell){
   draw(['castK','castS','castR'][i],x+14,y+(i===2?16:0));
   for(let j=0;j<3;j++)heart(x+34+(g.t*70+19*j)%68,y-10-j*6,.6,pink);
  }else if(p.guard&&fighting){
   const [a,b,w]=rects.guard;
   if(art.naturalWidth)ctx.drawImage(art,a,b+[0,39,83][i],w,[39,44,56][i],x-37,y-24,77,[52,58,74][i]);
  }else draw(p.id,x,y,4/3,p.hp?(g.spin&&i===0&&g.phase==='result'?min(tau*2,g.t*12):0):-1.4);
  ctx.restore();
  if(target&&g.phase==='talk'&&p.hp){
   label('TARGET',x-33,y-36,2);line(x-36,y-41,x-36,y-23,white);line(x-36,y-41,x-22,y-41,white);
   line(x+37,y+28,x+37,y+14,white);line(x+37,y+28,x+21,y+28,white);
  }
  if(p.flash>0){
   let py=y-33+10*cos(p.flash*7);
   mid(p.float,x+32,py+2,3,'black',2);mid(p.float,x+32,py,3,p.healed?'#72ff42':white);
  }
 });
}
function boss(g){
 const t=g.t,w=g.phase==='wave',talk=g.phase==='talk',id=g.wave;
 let x=520,y=182+sin(time*4)*7,name=g.turn>=5&&!ready(g)?'j2':'j0';
 if(w&&['knives','redknife','hearts','clubs','spades','bomb'].includes(id))return;
 if(talk&&['knives','redknife','final'].includes(id)){
  draw('blade',526,177,1.17,sin(t*3)*.22);return;
 }
 if(!w)box(501,240,44,5,'#02020b');
 if(w&&['volley','warp'].includes(id)){
  x=g.jx;y=g.jy;name='j3';
  if(id==='warp'){
   ctx.globalAlpha=.45;draw('j1',640-x,342-y);ctx.globalAlpha=1;
  }
 }else if(g.turn>=16&&!ready(g)){
  for(let j=6;j>=0;j--){
   let a=time*4-j*.27;
   ctx.globalAlpha=(7-j)*.11;
   draw('j2',505+cos(a)*58,166+sin(2*a)*64);
  }
  ctx.globalAlpha=1;x=505+cos(time*4)*58;y=166+sin(time*8)*64;
 }else if(name==='j2')y+=sin(time*3)*32;
 const spell=g.phase==='result'&&g.hypno;
 if(g.hurt>0||g.phase==='menu'&&g.sub==='enemy'&&sin(time*12)>.35)ctx.filter='brightness(2.3)';
 draw(spell?'j1':g.pacified?'j3':name,x,y,4/3,spell?min(tau*3,t*14):sin(time*4)*.031,x<320?-1:1);
 ctx.filter='none';
 if(g.hurt>0){line(x-46,y+53,x+46,y-49,white,6);mid(g.damage,x,y-62,3,gold)}
 if(spell)for(let j=0;j<3;j++){
  const a=t*6+j*tau/3;ctx.strokeStyle='rgba(255,255,255,'+max(0,1-t*.5)+')';ctx.lineWidth=6;
  ctx.beginPath();ctx.arc(x+22*cos(a),y+22*sin(a),33+9*sin(a),0,tau);ctx.stroke();
 }
 if(g.pacified)for(let k=0;k<9;k++)spark(x+sin(k*9)*46,y+52-(t*52+k*27)%128,4,white);
}
function meter(g){
 const tp=floor(clamp(g.phase==='menu'?available(g):g.tp,0,100)),h=tp*1.68;
 box(38,48,25,188,'black');poly([[41,67],[60,47],[60,214],[41,234]],'#620000');
 if(tp){poly([[41,234],[60,214],[60,214-h],[41,214-h]],tp===100?gold:'#ff9a23');box(41,214-h,19,2,white)}
 print(['T','P'],13,77,18,2);mid(tp,21,119,2);mid('%',21,143,2);
}
function bubble(g){
 box(344,140,123,88,white);box(339,146,133,76,white);
 poly([[470,170],[493,182],[470,190]],white);
 print(g.line.slice(0,floor(g.t*41)).split('\n'),347,149,18,1.5,'#050411');
}
function projectile(b){
 const {kind:k,age:u,r,x,y}=b;
 if(b.delay>0&&k!=='red')return;
 ctx.save();ctx.translate(round(x),round(y));
 if(k==='beam'){
  if(u<b.warn){const w=r*(.25+u);box(-w,-240,2*w,480,'#ffffff38');box(-2,-240,4,480,'#ffdae065');mid('!',0,-205,3,red)}
  else{box(-r,-240,2*r,480,'#cccdd5');box(-r-9,-240,2*r+18,480,'#fff4')}
 }else if(k==='spade'){
  ctx.globalAlpha=b.orbit!==undefined?clamp((u-b.lag)*2.4,.43,1):1;ctx.filter='brightness(1.5)';draw('spade',0,0,1.31,b.angle);
 }else if(k==='knife')draw('knife',0,0,1.27,u*7);
 else if(k==='red'){if(b.delay>0)ctx.globalAlpha=.46;draw('red',0,0,1.14,u*6)}
 else if(k==='blade')draw('blade',0,0,1.23,u*b.spin);
 else if(b.radius){
  const d=b.depth;ctx.globalAlpha=d<.28?.38:1;
  draw(k,0,0,d<.28?1.04:1.28,0,max(.08,abs(d))*(d<0?-1:1));
 }else if(k==='gem'){
  poly([[0,-18],[10,0],[0,18],[-10,0]],white);
  poly([[0,-14],[7,0],[0,14],[-7,0]],'#060611');
  poly([[0,-9],[4,0],[0,9],[-4,0]],white);
  poly([[0,-5],[2,0],[0,5],[-2,0]],'#060611');
 }else if(k==='seal'){
  ctx.globalAlpha=clamp(1.8-u*1.55,0,1);
  if(u>.4)disk(0,0,22+u*30,'#ffffff61');
  let inv=u<.35;disk(0,0,22,white);if(inv)disk(0,0,20,'#05050d');
  mid(b.suit,0,-11,3,inv?white:'#111');
 }else if(k==='pearl')disk(0,0,6,white);
 else if(k==='outline'){ctx.globalAlpha=1-u;mid('♣',0,-16,5,white)}
 else if(k==='♥')heart(0,0,2.16,white);
 else if(k==='♣'){
  ctx.rotate(u*b.spin);
  for(let i=0;i<3;i++)disk(7*cos(i*tau/3),7*sin(i*tau/3),7,white);
  box(-3,0,6,14,white);
 }else if(k==='♦'){
  ctx.rotate(b.angle||0);poly([[-12,0],[0,-6],[12,0],[0,6]],white);
 }else{
  ctx.rotate((b.angle||0)-PI/2);
  heart(0,0,1.43,white);box(-2,-8,4,6,white);
 }
 ctx.restore();
}
function arena(g){
 const t=g.t,s=g.soul;
 if(g.final&&t>10.5&&t<13.5)draw('j3',320,120+sin(t*4)*18);
 if(!g.final){
  const f=clamp(min(t,g.duration-t)/.38,0,1);
  ctx.save();ctx.translate(320,171);ctx.rotate((1-f)*1.56);ctx.scale(f,f);
  box(-73,-73,146,146,'#000');edge(-73,-73,146,146,'#20d801',3);ctx.restore();
 }
 for(let b of g.bullets)if(b.safe&&b.radius)projectile(b);
 for(let b of g.bullets)if(!b.safe||!b.radius)projectile(b);
 if(g.graze>0){ctx.beginPath();ctx.arc(s.x,s.y,21,0,tau);ctx.strokeStyle='#fff9';ctx.lineWidth=1;ctx.stroke()}
 if(g.shield<=0||floor(g.shield*14)%2===0)heart(s.x,s.y,2,red);
 if(g.final&&t>14.3){
  const f=clamp((t-14.3)/5.6,0,1);
  draw('blade',325,-403+f*298,11,PI+.36);
  box(0,0,640,480,'rgba(255,255,255,'+min(.98,f*f*1.23)+')');
 }
}
function prompt(g){
 if(ready(g))return 'JEVIL is truly exhausted!';
 if(g.turn>=16)return "JEVIL's pulling out all the stops!";
 if(g.turn===15)return 'Something terrible is coming...!';
 if(g.turn===14)return 'JEVIL is laughing incomprehensibly.';
 if(g.turn===13)return 'CHAOS BOMB was prepared FOR YOU!';
 if(g.turn===0)return 'LET THE GAMES BEGIN!';
 return ['Smells like chaos.','JEVIL is laughing incomprehensibly.','The air crackles with freedom.'][g.turn%3];
}
function controls(g){
 const n=actor(g).id==='kris'?['FIGHT','ACT','ITEM','SPARE','DEFEND']:['FIGHT','MAGIC','ITEM','SPARE','DEFEND'];
 const x=213*g.team.indexOf(actor(g));
 for(let j=0;j<5;j++){
  let col=g.choice===j?gold:'#ff9135',l=x+15+36*j;
  edge(l,334,30,24,col);
  if(j===0){line(l+7,339,l+22,354,col,3);line(l+13,353,l+21,345,col,3)}
  if(j===1)lettering(actor(g).id==='kris'?'ACT':'*',l+15,340,1.5,col,true);
  if(j===2){disk(l+15,349,7,col);box(l+12,339,7,5,col);box(l+13,345,3,4,'black')}
  if(j===3)mid('X',l+15,339,2,col);
  if(j===4){poly([[l+7,339],[l+23,339],[l+22,350],[l+15,355],[l+8,350]],col);box(l+10,342,10,7,'black')}
 }
 if(!g.sub){
  print(wrap('* '+prompt(g),33),26,385,29,2.8);
  label(n[g.choice],25,452,2,gold);
  label(ready(g)?'RALSEI  MAGIC > PACIFY':'Z  CONFIRM     X  BACK',158,452,2,ready(g)?blue:violet);
  return;
 }
 const a=list(g),i=g.cursor,grid=g.sub==='bag'||g.sub==='act',first=grid?floor(i/6)*6:0;
 for(let j=first;j<min(a.length,first+6);j++){
  let x=grid?32+226*(j%2):76,y=385+30*(grid?floor((j-first)/2):j);
  if(j===i)heart(x-17,y+8,1.8);
  const [name,cost]=a[j];
  lettering(name,x,y,2.2,(cost>available(g)||name==='Pacify'&&!ready(g)||name==='Hypnosis'&&g.active.length<3)?'#888895':j===i?gold:white);
  if(!grid&&g.sub!=='magic'){
   let p=g.sub==='enemy'?g:g.team[j];
   box(423,y,154,15,'#76161e');box(423,y,154*p.hp/p.max,15,'#39f516');
   if(p===g&&ready(g))label('TIRED',285,y,2,blue);
  }
 }
 const [,cost,hint]=a[i];
 if(g.sub!=='enemy'){
  print(wrap(hint,12),482,385,21,2,'#b9b4ce');
  if(cost)label(cost+'% TP',484,431,2,'#ff9531');
  if(a.length>6)label((first/6+1)+' / '+Math.ceil(a.length/6),489,433,2,violet);
 }
 if(g.message){box(0,451,640,29,'#000');mid(g.message,320,457,2,pink)}
}
function hud(g){
 box(0,328,640,152,'#000');line(0,328,640,328,'#262332');line(0,366,640,366,'#262332');
 const menuOpen=g.phase==='menu';
 g.team.forEach((p,i)=>{
  const active=menuOpen&&p===actor(g),x=i*213,y=active?295:329,c=p.c;
  if(active){box(x,y,212,71,'black');edge(x+1,y,210,71,c,2);line(x,y+34,x+210,y+34,c)}
  draw((p.guard?'shield':'head')+i,x+25,y+19,1.22);
  lettering(p.name,x+43,y+10,1.7,white);
  lettering('HP',x+106,y+22,1.25);
  lettering(p.hp?p.hp+'/'+p.max:'DOWN',x+164,y+4,1.85,p.hp>p.max*.25?white:p.hp?gold:red,true);
  box(x+125,y+21,77,8,'#690c19');box(x+125,y+21,77*p.hp/p.max,8,c);
 });
 if(menuOpen)controls(g);
 if(g.phase==='result'){
  let lines=g.log.map(m=>'* '+m);
  if(!g.hypno)print(lines,25,385,30,2.65);
  else lines.forEach((line,i)=>lettering(line.slice(0,max(0,floor((g.t-.56*i)*53))),25,385+30*i,2.7));
 }
}
function render(g){
 box(0,0,640,480,'black');
 if(g.phase==='intro'||g.phase==='outro')return story(g);
 const wave=g.phase==='wave',full=wave&&g.final,attack=wave||g.phase==='talk';
 if(!full){
  ctx.save();ctx.beginPath();ctx.rect(0,0,640,329);ctx.clip();
  stage(g);
  if(attack)box(0,0,640,330,'#000d');
  if(!(wave&&g.target===3))team(g);
  boss(g);
  if(g.phase==='talk')bubble(g);
  ctx.restore();
 }
 meter(g);
 if(!full&&g.phase!=='strike')hud(g);
 if(wave)arena(g);
}
return {start,stop,sync,menu:prepare,input,step,render,wave,damage,resolve};
})();
