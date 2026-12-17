'use strict';
const sprites = {"j":[0,0,66,63],"jj":[67,0,66,62],"jjj":[134,0,70,76],"tilt":[205,0,72,77],"n":[278,0,136,130],"nn":[0,131,126,130],"nnn":[127,131,131,130],"hurt":[259,131,126,130],"kris":[386,131,58,60],"susie":[0,262,73,53],"ral":[74,262,49,63],"horse":[124,262,58,42],"scythe":[183,262,37,40],"core":[221,262,36,38],"phone":[258,262,45,18],"big":[304,262,156,360],"face":[461,262,45,104],"sword":[0,623,40,49],"g":[41,623,109,79]};
const cv=document.querySelector('canvas'), ctx=cv.getContext('2d'), atlas=new Image();
const byId=id=>document.getElementById(id);
const {sin,cos,PI,floor,abs,round,hypot,min,max,random}=Math, tau=2*PI;
const clamp=(v,low,high)=>max(low,min(high,v));
const white='#fffaf3', gold='#fff126', violet='#afa0e5', red='#ff173e', green='#18e137', pink='#ff58ac', blue='#46edff';
const bosses=['JEVIL','SPAMTON NEO','GERSON'], accents=['#ba92ff','#ff78b6','#8ff5b4'];
let select=max(0,['#jevil','#spamton','#gerson'].indexOf(location.hash)), time=0, game=null, paused=false, pauseIndex=0;
const keys=new Set();
const glyphs={
 A:'0e11111f111111',B:'1e11111e11111e',C:'0f10101010100f',D:'1e11111111111e',E:'1f10101e10101f',F:'1f10101e101010',
 G:'0f10101711110f',H:'1111111f111111',I:'0e04040404040e',J:'0702020212120c',K:'11121418141211',L:'1010101010101f',
 M:'111b1515111111',N:'11191513111111',O:'0e11111111110e',P:'1e11111e101010',Q:'0e11111115120d',R:'1e11111e141211',
 S:'0f10100e01011e',T:'1f040404040404',U:'1111111111110e',V:'11111111110a04',W:'1111111515150a',X:'11110a040a1111',
 Y:'11110a04040404',Z:'1f01020408101f',0:'0e11131519110e',1:'040c040404040e',2:'0e11010204081f',3:'1e01010e01011e',
 4:'02060a121f0202',5:'1f10101e01011e',6:'0e10101e11110e',7:'1f010204080808',8:'0e11110e11110e',9:'0e11110f01010e',
 '♥':'000a1f1f0e0400','♦':'040e0e1f0e0e04','♠':'040e1f1f15040e','♣':'040e041f1f040e','/':'01010204081010',
 '+':'0004041f040400','-':'0000001f000000','<':'02040810080402','>':'08040201020408','!':'04040404040004',
 '%':'19190204081313','?':'0e110102040004','.':'00000000000606','*':'0004150e150400','$':'040f140e051e04',
 '[':'0e08080808080e',']':'0e02020202020e',"'":'04040800000000',',':'00000000000604',':':'00040000000400'
};
const pixels={};
for(const [k,hex] of Object.entries(glyphs)){
 pixels[k]=[];
 for(let y=0;y<7;y++)for(let x=0;x<5;x++)if(parseInt(hex.slice(2*y,2*y+2),16)&(16>>x))pixels[k].push([x,y]);
}
function box(x,y,w,h,color){ctx.fillStyle=color;ctx.fillRect(round(x),round(y),round(w),round(h))}
function edge(x,y,w,h,color,t=2){ctx.strokeStyle=color;ctx.lineWidth=t;ctx.strokeRect(round(x),round(y),w,h)}
function line(x,y,u,v,color,t=2){
 ctx.beginPath();ctx.moveTo(x,y);ctx.lineTo(u,v);ctx.lineWidth=t;ctx.strokeStyle=color;ctx.stroke();
}
function disk(x,y,r,color){ctx.fillStyle=color;ctx.beginPath();ctx.arc(x,y,r,0,tau);ctx.fill()}
function label(s,x,y,k=2,color=white,center=false,bold=0){
 s=String(s).toUpperCase();
 if(center)x-=(s.length*6-1)*k/2;
 ctx.fillStyle=color;
 for(const char of s){
  for(const [i,j] of pixels[char]||[])ctx.fillRect(round(x+i*k),round(y+j*k),k+bold,k);
  x+=6*k;
 }
}
function mid(s,x,y,k=2,color=white,b=0){label(s,x,y,k,color,true,b)}
function sprite(id,x,y,scale=1,angle=0){
 const [sx,sy,w,h]=sprites[id];
 ctx.save();ctx.translate(round(x),round(y));if(angle)ctx.rotate(angle);
 ctx.drawImage(atlas,sx,sy,w,h,round(-w*scale/2),round(-h*scale/2),round(w*scale),round(h*scale));ctx.restore();
}
function spark(x,y,s,col){box(x-s,y,2*s+1,1,col);box(x,y-s,1,2*s+1,col);box(x-1,y-1,3,3,col)}
function heart(x,y,k=3,col=red,side=false){
 ctx.save();ctx.translate(round(x),round(y));if(side)ctx.rotate(-PI/2);
 for(let i=0;i<6;i++){
  let w=[7,9,9,7,5,3][i];box(-w*k/2,(i-3)*k,w*k,k,col);
 }
 box(-k/2,3*k,k,k,col);box(-1.5*k,-3*k,k*3,k,'black');box(-k/2,-2*k,k,k,'black');ctx.restore();
}
function curtain(x,y,w,h){
 for(let i=0;i<9;i++){
  const a=i*tau/9+time*.36,b=a+tau/18;
  ctx.fillStyle=i%2?'#191149':'#171367';ctx.beginPath();ctx.moveTo(x,y);
  ctx.lineTo(x+w*cos(a),y+h*sin(a));ctx.lineTo(x+w*cos(b),y+h*sin(b));ctx.fill();
 }
}
function tunnel(x,y,w,h,hue){
 for(let i=0;i<h;i+=3){
  let f=sin(i*.08+time*3)+.5*cos(i*.16-time*5),v=round(w*(.45+.055*f));
  box(x-v,y+i,v*2,3,'hsl('+hue+' 68% '+(21+7*f)+'%)');
  for(let d of [-1,1]){
   box(x+d*v,y+i,3,3,'hsl('+hue+' 68% 54%)');
   box(x+d*v*.85,y+i,3,3,'hsl('+hue+' 68% 38%)');
  }
 }
}
function cast(i,x,y,moving=false,hurt=false){
 if(i===0){
  let bounce=sin(time*4),s=moving?['jj','jjj','tilt','j'][floor(time*6)%4]:'j';
  box(x-24,y+53,48,5,'#000');sprite(s,x,y+bounce*8,1.6,bounce*.06);
 }else if(i===1){
  for(let k=0;k<5;k++)line(x-30+k*8,-5,x-32+k*8,y-40,'#245826',1);
  sprite(hurt?'hurt':moving?'nnn':sin(time*4)>0?'n':'nn',x,y+sin(time*3)*7,1.26,sin(time*2)*.05);
 }else sprite('g',x,y+sin(time*3)*4,1.52);
}
function card(i){
 const on=i===select,c=accents[i],x=42+i*249,y=on?118:125,w=234,h=264;
 ctx.save();ctx.translate(x,y);
 box(-4,6,w+8,h+2,'#030209');box(0,0,w,h,'#090814');
 ctx.save();ctx.beginPath();ctx.rect(4,4,w-8,200);ctx.clip();
 if(i===0){
  curtain(115,106,260,220);
  for(let j=0;j<8;j++){
   let a=j*PI/4+time*.28;
   mid('♠♥♦♣'[j%4],117+94*cos(a),105+73*sin(a),3,'#7761c3');
  }
 }else if(i===1){
  tunnel(120,0,121,206,313);
  for(let j=0;j<24;j++)box((j*43)%232,(j*73+time*32)%204,2,9,'#8e406d');
 }else{
  box(0,0,234,204,'#071718');
  for(let j=0;j<5;j++){
   let a=5+j*47;
   box(a,8,37,182,'#0d2828');edge(a+3,21,30,146,'#143834',3);
   for(let k=0;k<5;k++)box(a+4,38+k*28,29,3,'#185044');
  }
  for(let j=0;j<35;j++)spark(11+j*41%211,(200+j*69-time*13%200)%200,2,'#409e81');
 }
 ctx.fillStyle='#0003';ctx.fillRect(0,0,w,204);
 cast(i,w/2,115,i===0&&on);
 if(!on)box(0,0,w,204,'#03011121');
 ctx.restore();
 box(12,12,80,23,'#060512');label('CH. 0'+[1,2,4][i],18,17,2,c);
 box(0,204,w,2,on?gold:c);mid(bosses[i],117,224,3,on?gold:white,1);
 edge(0,0,w,h,on?gold:c,on?4:2);
 for(let a of [0,w])for(let b of [0,h])box(a-4,b-4,8,8,on?gold:c);
 if(on)heart(117,264+sin(time*5)*3,3);
 ctx.restore();
}
function lobby(){
 box(0,0,816,480,'#050410');
 for(let i=0;i<142;i++){
  const x=(i*157)%816,y=(i*53+floor(i/9)*11)%480;
  if(i%11===0)spark(x,y,round(3+sin(time*3+i)),'#8174bf');
  else box(x,y,2,2,i%2?'#29244e':'#4b4673');
 }
 mid('D E L T A R U N E',408,18,2,violet);
 for(let d of [-1,1]){line(408+d*122,25,408+d*181,25,'#625790');spark(408+d*186,25,5,gold)}
 mid('SECRET BOSSES',408,52,7,'#61459d',2);mid('SECRET BOSSES',408,46,7,white,2);
 for(let i=0;i<3;i++)card(i);
 mid(['KRIS + SUSIE + RALSEI','KRIS  /  SNOWGRAVE','SUSIE  /  HAMMER OF JUSTICE'][select],408,411,2,accents[select]);
 mid('< >  CHOOSE      Z / ENTER  FIGHT',408,452,2,white);
}

// Audio uses a small two-voice sequencer. No video or network stream is needed.
let audio,muted=false;
function tone(hz,duration=.07,volume=.04,type='square',end=hz){
 if(muted||!audio||audio.state!=='running')return;
 let osc=audio.createOscillator(),gain=audio.createGain(),at=audio.currentTime;
 osc.type=type;osc.frequency.value=hz;osc.frequency.exponentialRampToValueAtTime(end,at+duration);
 gain.gain.value=volume;gain.gain.exponentialRampToValueAtTime(.0001,at+duration);
 osc.connect(gain);gain.connect(audio.destination);osc.start();osc.stop(at+duration);
}
function wake(){
 try{audio??=new AudioContext();if(audio.state==='suspended')audio.resume()}catch{}
}
function music(g){
 const beat=floor(g.age/(g.neo?.112:.124));
 if(g.beat===beat)return;
 g.beat=beat;
 const i=beat%16,bar=floor(beat/16)%8;
 let base=(g.neo?[40,40,43,38,40,36,38,35]:[38,41,43,37,38,34,33,37])[bar];
 const note=n=>440*2**((base+n-69)/12);
 const part=(g.neo?[12,0,19,24,22,0,19,0,27,24,19,0,15,19,0,22]:[24,27,31,0,30,27,19,0,15,19,24,27,31,0,19,0])[i];
 if(part)tone(note(part+(bar%3===1?5:0)),.16,.021,bar%2?'triangle':'square');
 if(i%2===0)tone(note([0,12,7,12][i/2%4]),.22,.074,'triangle');
 if(i%4===0)tone(130,.11,.055,'sine',32);
 if(i%4===2)tone(2200,.045,.013,'sawtooth',380);
}
const jevilWaves=['Spade volley','Spade ring','Heart burst','Devilsknife','Carousel','Club volley','Diamonds','Spade spiral','Devilsknife +','All suits','Diamond flood','Final chaos'];
const neoWaves=['Mini NEO','Pipis convoy','Heart on a chain','Pipis cannon','Phone hands','Eyes nose mouth','Heart barrage','Heart barrage +','Broken heart','Wreck / Spew'];
const party=[['KRIS',90,blue,'kris'],['SUSIE',110,'#fa54e7','susie'],['RALSEI',70,'#8bfa74','ral']];
function resize(play){
 document.body.classList.toggle('playing',play);byId('leave').hidden=!play;
 cv.width=play?640:816;ctx.imageSmoothingEnabled=false;
 cv.setAttribute('aria-label',play?bosses[select]+' battle. Escape pauses.':'Boss select. '+bosses[select]+'. Use arrows and Z.');
 keys.clear();cv.focus({preventScroll:true});
}
function start(){
 if(select===2){location.assign('gerson.html');return}
 resize(true);paused=false;
 const neo=select===1,health=neo?4350:3850;
 game={neo,hp:health,max:health,age:0,beat:-1,turn:0,tp:0,items:neo?3:4,hits:0,tired:0,calls:0,
  team:party.slice(0,neo?1:3).map(([name,hp,c,id])=>({name,max:neo?160:hp,hp:neo?160:hp,c,id})),
  bullets:[],shots:[],fx:[],hurt:0,shield:0,shake:0,charge:0,slow:0,ending:false};
 menu(game);tone(620,.2,.06,'triangle',1240);
}
function leave(){
 game=null;paused=false;resize(false);
 if(document.fullscreenElement)document.exitFullscreen().catch(()=>{});
}
function phase(g,name){g.phase=name;g.t=0}
function menu(g){
 phase(g,'menu');g.commands=[];g.index=0;g.choice=0;g.message='';g.fx=[];
 for(const p of g.team)p.guard=false;
 g.active=g.team.filter(p=>p.hp>0);
 g.wave=(g.neo?neoWaves:jevilWaves)[g.turn%(g.neo?neoWaves.length:jevilWaves.length)];
}
function actor(g){return g.active[g.index]}
function options(g){
 const p=actor(g);
 if(g.ending)return [['CALL','Call for help',0],['ITEM','Darkburger +80',0]];
 const spell={
  kris:g.neo?['ACT','X-Slash',25]:['ACT','Pirouette',20],
  susie:['MAGIC','Rude Buster',50],ral:['MAGIC','Heal Prayer',32]
 };
 let extra=p.id==='ral'&&g.tired>=5?['SPARE','Pacify',16]:
   g.neo?['HEAL','Fried Pipis +90',32]:['HYPNO','Hypnosis',50];
 return [['FIGHT','Timed strike',0],spell[p.id],['ITEM','Darkburger +80',0],extra,['DEFEND','Guard and gain TP',0]];
}
function available(g){
 return g.tp-g.commands.reduce((a,b)=>a+b.cost,0);
}
function command(g){
 const p=actor(g),[name,action,cost]=options(g)[g.choice];
 const whole=action==='Hypnosis';
 if(whole&&(g.index||g.active.length!==3)){g.message='Hypnosis needs all three allies.';tone(110);return}
 if(available(g)<cost){g.message='You need more TP.';tone(110);return}
 if(name==='ITEM'&&g.items<=g.commands.filter(c=>c.name==='ITEM').length){g.message='Out of items.';tone(110);return}
 tone(660,.08);
 g.commands.push({p,name,action,cost,choice:g.choice});
 g.index++;g.choice=0;g.message='';
 if(!whole&&g.index<g.active.length)return;
 g.tp=available(g);g.slow=0;
 const bars=g.commands.filter(c=>c.name==='FIGHT');
 bars.forEach((c,i)=>{c.target=.93+i*.35+random()*.17});
 g.bars=bars;
 if(bars.length)phase(g,'strike');else resolveActions(g);
}
function strike(g){
 let a=g.bars.find(b=>b.quality===undefined);
 if(!a)return;
 a.quality=max(0,1-abs(a.target-g.t)/.24);a.offset=g.t-a.target;
 tone(a.quality>.8?980:240,.18,.08,'sawtooth',75);
 if(g.bars.every(b=>b.quality!==undefined))resolveActions(g);
}
function heal(g,n){
 let p=g.team.slice().sort((a,b)=>a.hp/a.max-b.hp/b.max)[0];
 p.hp=min(p.max,p.hp+n);tone(460,.3,.05,'sine',900);
 return p.name+' +'+n+' HP';
}
function resolveActions(g){
 phase(g,'result');g.log=[];g.damage=0;
 for(const c of g.commands){
  const {p,action,name}=c;
  let n=0,msg='';
  if(name==='FIGHT'){
   n=round((g.neo?325:p.id==='susie'?134:p.id==='kris'?110:88)*(.22+.78*c.quality));
   g.tp+=round(c.quality*5);msg=p.name+(c.quality>.8?' * ':' - ')+n;
  }else if(name==='DEFEND'){p.guard=true;g.tp+=16;msg=p.name+' guards.'}
  else if(name==='ITEM'){g.items--;msg=heal(g,80)}
  else if(name==='CALL'){msg=['You call for Susie.','You call for Ralsei.','You whisper to Noelle.'][g.calls++]}
  else if(action==='Rude Buster'){n=237;msg=action+' - '+n}
  else if(action==='Heal Prayer'||action.startsWith('Fried'))msg=heal(g,action.startsWith('Fried')?90:65);
  else if(action==='X-Slash'){n=540;msg='X-Slash!  270 + 270'}
  else if(action==='Pacify'){g.pacified=true;msg='Jevil falls asleep.'}
  else if(action==='Hypnosis'){g.tired+=2;g.slow=.24;msg='Jevil gets sleepier...'}
  else{g.tired++;g.slow=.14;msg=g.turn%2?heal(g,35):'The world spins slower.'}
  g.damage+=n;g.log.push(msg);
 }
 g.tp=min(100,g.tp);g.hp=max(0,g.hp-g.damage);
 if(g.damage){g.hurt=.48;g.shake=.15;tone(190,.22,.06,'sawtooth',40)}
 if(g.neo&&g.hp<=g.max*.06){
  g.hp=max(1,g.hp);
  if(g.turn<10){g.turn=9;g.wave=neoWaves[9];g.lastStand=true}
  else g.ending=true;
 }
}
function finish(g,won){
 phase(g,won?'won':'lost');keys.clear();g.bullets=[];g.shots=[];
 tone(won?440:300,.8,.1,'triangle',won?880:45);
}
function next(g){
 if(g.ending){
  if(g.calls===3)phase(g,'freeze');
  else menu(g);
 }else if(!g.neo&&g.hp<=0&&g.turn<12&&!g.pacified){
  g.hp=1;g.finishing=true;g.turn=11;g.wave=jevilWaves[11];waveStart(g);
 }else if(g.hp<=0||g.pacified)finish(g,true);
 else waveStart(g);
}
function waveStart(g){
 phase(g,'wave');g.bullets=[];g.shots=[];g.fx=[];g.shield=0;g.charge=0;g.fire=0;g.events={};
 g.pattern=g.turn%(g.neo?10:12);
 let i=g.pattern;
 let [x,y,w,h]=g.neo?([[268,172,238,110],[300,172,244,168],[247,172,148,148],[248,172,148,148],[281,177,222,110],[260,172,148,148],[245,172,148,148],[245,172,148,148],[245,172,148,148],[247,174,184,138]][i])
  :i===11?[320,184,434,314]:[320,172,148,148];
 g.area={x,y,w,h};g.soul={x,y};g.duration=(g.neo?[7,10,8,10,7,10,9,10,10,15]:[7,7,7,7,8,7,8,8,8,9,9,17])[i];
 g.core=null;g.features=null;g.force=0;g.mode='';
}
function waveEnd(g){
 if(g.finishing){g.hp=0;finish(g,true);return}
 if(g.lastStand)g.ending=true;
 g.turn++;g.bullets=[];g.shots=[];g.charge=0;
 for(const p of g.team)if(p.hp<=0){p.down=(p.down||0)+1;if(p.down>=3){p.hp=round(p.max*.22);p.down=0}}
 menu(g);
}
function hurt(g){
 if(g.shield>0)return;
 const alive=g.team.filter(p=>p.hp>0);
 const p=alive[floor(random()*alive.length)];
 if(!p)return;
 p.hp=max(0,p.hp-round((g.neo?26:23)*(p.guard?.53:1)*(1-g.slow)));
 if(!p.hp)p.down=0;
 g.hits++;g.shield=.93;g.shake=.2;tone(180,.27,.07,'sawtooth',37);
 if(!g.team.some(p=>p.hp>0))finish(g,false);
}

// All patterns use seconds. Events fire once even across uneven animation frames.
function every(g,key,from,until,period,emit){
 let i=g.events[key]||0;
 while(from+period*i<=min(g.t,until)){
  emit(i++);g.events[key]=i;
 }
}
function bullet(g,kind,x,y,vx,vy,r=6,extra={}){
 let b={kind,x,y,vx,vy,r,age:0,life:8,...extra};g.bullets.push(b);return b;
}
function fan(g,kind,x,y,dir,speed,n,step,r,extra){
 for(let j=0;j<n;j++){
  let a=dir+(j-(n-1)/2)*step;
  bullet(g,kind,x,y,speed*cos(a),speed*sin(a),r,{angle:a,...extra});
 }
}
function aim(g,x,y){return Math.atan2(g.soul.y-y,g.soul.x-x)}
function burst(g,x,y,c,n=8){
 for(let i=0;i<n;i++)g.fx.push({x,y,c,vx:random()*200-100,vy:random()*200-100,t:.15+random()*.2});
}
function jevil(g){
 let t=g.t,i=g.pattern,{x,y,w,h}=g.area;
 const run=(period,fn,start=.45)=>every(g,'main',start,g.duration-1,period,fn);
 function emitter(k,suit){
  let a=(k*3+1)*PI/4,X=x+cos(a)*150,Y=y+sin(a)*146;
  bullet(g,'seal',X,Y,0,0,0,{suit,life:.79,safe:true});
  const dir=aim(g,X,Y);
  if(suit==='♥'){
   bullet(g,'♥',X,Y,cos(dir)*111,sin(dir)*111,9,{split:.64});
  }else if(suit==='♣'){
   for(let j=0;j<3;j++)fan(g,suit,X,Y,dir+(j-1)*.33,122+j*15,3,.13,5,{delay:.26});
  }else if(suit==='♠')fan(g,suit,X,Y,dir,155,7,.26,6,{delay:.22});
  else fan(g,suit,X,Y,dir,154,5,.23,5,{delay:.23});
 }
 switch(i){
  case 0:
   run(.7,k=>{
    let a=k*2.4,X=x+cos(a)*167,Y=y+sin(a)*152;
    fan(g,'♠',X,Y,aim(g,X,Y),149,5,.209,5);
   });break;
  case 1:case 7:
   run(i===1?1.62:1.27,k=>{
    let size=i===1?10:13,gap=floor(random()*size);
    for(let j=0;j<size;j++){
     if(j===gap||j===(gap+1)%size)continue;
     let a=j*tau/size+k*.42;
     bullet(g,'♠',x+126*cos(a),y+126*sin(a),0,0,9,{orbit:a,spin:(k%2?1:-1)*(i===1?1.5:2.3),angle:a});
    }
   },.12);break;
  case 2:run(.94,k=>emitter(k,'♥'));break;
  case 3:case 8:
   run(i===3?2.3:1.87,k=>{
    for(let j=0;j<4;j++){
     let a=j*PI/2+k*.65;
     bullet(g,'knife',x+cos(a)*156,y+sin(a)*156,0,0,12,{sweep:a,sign:k%2?1:-1,life:2.25});
    }
   },.1);
   if(i===8)every(g,'extra',1,7,1.38,k=>emitter(k,'♠'));
   break;
  case 4:
   run(1.09,k=>{
    let dy=sin(k*1.49)*30;
    for(let j=-1;j<=1;j++)bullet(g,'horse',x+160,y+dy+j*77,-106,0,17,{row:j,base:y+dy+j*77,life:3.2});
   },.1);break;
  case 5:run(.86,k=>emitter(k,'♣'));break;
  case 6:case 10:
   run(i===6?.41:.29,k=>{
    let sign=i===10&&k%2?-1:1,offset=x-64+random()*111;
    for(let m=0;m<3;m++)bullet(g,'♦',offset+m*16,y+sign*(138+m*18),0,-sign*192,5);
   },.06);break;
  case 9:run(.69,k=>emitter(k,'♠♥♣♦'[k%4]));break;
  case 11:
   every(g,'rain',.1,15.4,.24,k=>{
    let X=x-w/2+random()*w;
    bullet(g,'knife',X,-32,sin(k)*32,163+random()*57,12);
   });
   every(g,'beam',3.4,15,1.05,k=>{
    let X=clamp(g.soul.x,x-w/2+24,x+w/2-24);
    bullet(g,'beam',X,y,0,0,22,{life:1.04,warn:.72});
    if(k>5)bullet(g,'beam',X+(X>x?-130:130),y,0,0,22,{life:1.04,warn:.72});
   });
 }
}
function neo(g){
 const {pattern:i,t,area:{x,y,w,h}}=g;
 const run=(period,fn,start=.38)=>every(g,'main',start,g.duration-.95,period,fn);
 switch(i){
  case 0:
   run(.48,k=>{
    let Y=y+sin(k*2.46)*44;
    bullet(g,'mini',474,Y,-151,0,11,{hp:1,base:Y});
   });break;
  case 1:
   run(1.78,k=>{
    let gap=1+k%4;
    bullet(g,'car',542,290,-102,0,9);
    for(let j=0;j<7;j++)if(j!==gap)bullet(g,j%2?'♦':'block',542,64+j*33,-102,0,13,{hp:j%2?1:2});
   },.04);break;
  case 2:case 6:case 7:case 8:{
   if(!g.core)g.core={x:378,y:168,hp:14,gone:0};
   let a=g.core;
   if(t<a.gone){g.events.main=Math.max(g.events.main||0,1+floor((t-.67)/(i===2?.91:i===8?.49:.64)));break;}
   if(a.hp<=0)a.hp=14;
   a.x=393+sin(t*2.8)*26;a.y=y+sin(t*2)*61;
   let period=i===2?.91:i===8?.49:.64;
   every(g,'main',.67,g.duration-.66,period,k=>{
    let n=i===2?7:11;
    fan(g,'♦',a.x,a.y,aim(g,a.x,a.y)+(k%2?.23:0),i===8?182:147,n,tau/n,6,{hp:1});
   });
   break;
  }
  case 3:
   run(1,k=>{
    let Y=94+(k%3)*80;
    bullet(g,'pipis',484,Y,-151,(y-Y)*.77,12,{hp:2,split:1.08});
   });break;
  case 4:
   run(.85,k=>{
    let X=x+cos(k*2.1)*81,Y=y+(k%2?82:-82);
    bullet(g,'phone',X,Y,0,0,14,{life:1.37,hp:2,split:.75});
    bullet(g,'ring',491,y+sin(k*2)*48,-146,0,9,{hp:1});
   });break;
  case 5:
   if(!g.features)g.features=[-47,0,47].map(d=>({x:470,y:y+d,hp:7}));
   run(.46,k=>{
    const j=k%3,b=g.features[j];if(!b.hp)return;
    if(j===1)fan(g,'nose',b.x-26,y,PI,200,3,.21,8,{hp:1});
    if(j===0)bullet(g,'laser',b.x-10,b.y,-221,0,5);
    if(j===2)fan(g,'tear',b.x-5,b.y,aim(g,b.x,b.y),155,2,.29,6,{hp:1});
   });break;
  case 9:{
   const part=t<5.1?0:t<7?1:t<10.2?2:3;
   g.mode=['WRECK','PAUSE','SPEW','WRECK'][part];
   g.force=part===0||part===3?44:0;
   if(part===1)break;
   every(g,'mode'+part,[.45,0,7,10.2][part],14.2,part===2?.75:.26,k=>{
    if(part===2)bullet(g,'ghost',500,102+random()*145,-182,0,16,{hp:3});
    else fan(g,'$',440,y+sin(t*4)*21,PI+sin(k*1.6)*.36,166,1,0,7,{hp:1});
   });
  }
 }
}
function shoot(g,big=false){
 if(g.fire>0&&!big)return;
 g.shots.push({x:g.soul.x+11,y:g.soul.y,vx:big?477:396,big,r:big?13:5});
 g.fire=big?.18:.1;tone(big?710:960,.12,big?.07:.032,'triangle',180);
}
function targets(g){
 let a=g.features||[];
 if(g.core&&g.core.hp>0)a=[g.core];
 for(const s of g.shots){
  if(s.dead)continue;
  for(const b of [...g.bullets,...a]){
   if(!b.hp||b.dead||hypot(s.x-b.x,s.y-b.y)>s.r+(b.r||20))continue;
   if(s.pierced?.has(b))continue;
   b.hp=max(0,b.hp-(s.big?4:1));
   burst(g,b.x,b.y,gold,4);
   if(!b.hp){
    b.dead=true;g.tp=min(100,g.tp+1);
    if(b===g.core){b.gone=g.t+1.8;b.dead=false;g.hp=max(g.max*.061,g.hp-85)}
    tone(370,.12,.05,'triangle',89);
   }
   if(!s.big||b.hp>0||a.includes(b)){s.dead=true;break}
   (s.pierced??=new Set()).add(b);
  }
 }
}
function advance(g,b,dt){
 if(b.delay>0){b.delay-=dt;return}
 b.age+=dt;b.x+=b.vx*dt;b.y+=b.vy*dt;
 const u=b.age,{x,y}=g.area;
 if(b.orbit!==undefined){
  const a=b.orbit+min(u,.82)*b.spin,d=126-max(0,u-.82)*171;
  b.x=x+d*cos(a);b.y=y+d*sin(a);b.angle=a+PI;
  if(d< -125)b.dead=true;
 }
 if(b.sweep!==undefined){
  const a=b.sweep+u*2.3*b.sign,d=9+142*abs(1-u/1.1);
  b.x=x+d*cos(a);b.y=y+d*sin(a);
 }
 if(b.kind==='horse')b.y=b.base+sin(3.6*u)*28;
 if(b.kind==='mini')b.y=b.base+sin(u*5)*12;
 if(b.split&&u>=b.split){
  b.dead=true;
  let hearts=b.kind==='♥',phone=b.kind==='phone';
  fan(g,hearts?'♥':phone?'ring':'mini',b.x,b.y,aim(g,b.x,b.y),hearts?124:141,hearts?5:phone?3:6,
      hearts?tau/5:phone?.37:.36,6,hearts?{}:{hp:1,base:b.y});
  burst(g,b.x,b.y,white);
 }
 if(u>b.life||b.x< -90||b.x>720||b.y< -135||b.y>560)b.dead=true;
}
function updateWave(g,dt){
 const s=g.soul,{x,y,w,h}=g.area;
 let dx=+keys.has('right')-keys.has('left'),dy=+keys.has('down')-keys.has('up');
 let speed=(keys.has('x')?87:180)/max(1,hypot(dx,dy));
 s.x=clamp(s.x+(dx*speed+g.force)*dt,x-w/2+8,x+w/2-8);
 s.y=clamp(s.y+dy*speed*dt,y-h/2+8,y+h/2-8);
 g.shield-=dt;g.fire-=dt;
 if(g.neo){
  neo(g);
  if(keys.has('z')){
   g.charge+=dt;
   if(g.charge>=.65){shoot(g,true);g.charge=0}
  }
  for(let shot of g.shots)shot.x+=dt*shot.vx;
  targets(g);g.shots=g.shots.filter(b=>b.x<640&&!b.dead);
 }else jevil(g);
 for(let b of g.bullets.slice()){
  if(b.dead)continue;
  advance(g,b,dt*(1-g.slow));
  if(b.dead||b.safe||b.delay>0||b.age<b.warn)continue;
  const dx=abs(b.x-s.x),dy=abs(b.y-s.y);
  let distance=b.kind==='beam'?dx:b.kind==='horse'?hypot(dx*.8,dy*1.13):hypot(dx,dy);
  if(distance<b.r+3){
   hurt(g);if(g.phase!=='wave')return;
  }else if(distance<b.r+17&&!b.grazed&&g.shield<=0){
   b.grazed=true;g.tp=min(100,g.tp+2);g.graze=.13;tone(1300,.04,.018,'sine');
  }
 }
 g.bullets=g.bullets.filter(b=>!b.dead);
 if(g.t>=g.duration)waveEnd(g);
}
function step(g,dt){
 g.t+=dt;g.age+=dt;g.hurt-=dt;g.shake-=dt;g.graze=(g.graze||0)-dt;
 for(let f of g.fx){f.t-=dt;f.x+=f.vx*dt;f.y+=f.vy*dt}
 g.fx=g.fx.filter(f=>f.t>0);
 if(['lost','won'].includes(g.phase))return;
 music(g);
 switch(g.phase){
  case 'strike':if(g.bars.some(b=>b.quality===undefined&&g.t>b.target+.24))strike(g);break;
  case 'result':if(g.t>(g.ending?1.65:1.1))next(g);break;
  case 'wave':updateWave(g,dt);break;
  case 'freeze':if(g.t>2.5){g.hp=0;finish(g,true)}break;
 }
}

function drawProjectile(b,g){
 let {x,y,kind:k,r,age:u}=b;
 ctx.save();ctx.translate(round(x),round(y));
 if(b.delay>0)ctx.globalAlpha=.45;
 switch(k){
  case 'knife':sprite('scythe',0,0,1.24,u*7);break;
  case 'horse':sprite('horse',0,0,1.08);break;
  case 'seal':box(-17,-17,34,34,white);mid(b.suit,0,-14,4,'#000');break;
  case 'beam':
   if(u<b.warn){
    box(-r,-165,2*r,330,'#ff1c3929');edge(-r,-165,2*r,330,red);mid('!',0,-140,4,red);
   }else{box(-r,-165,2*r,330,white);box(-r-6,-165,2*r+12,330,'#fff8')}
   break;
  case 'block':box(-13,-14,26,28,white);edge(-10,-10,20,20,'#827cb1');break;
  case 'car':box(-17,-10,34,17,white);disk(-11,8,5,'#666');disk(11,8,5,'#666');mid('$',0,-10,2,'#000');break;
  case 'pipis':disk(0,0,14,'#12bafa');disk(-4,-5,4,blue);break;
  case 'mini':
   ctx.rotate(sin(7*u)*.24);box(-r,-r,2*r,2*r,'#00afda');box(-1,-5,5,4,gold);
   box(-9,-5,5,4,pink);box(-r-5,0,r,3,white);box(-6,4,10,3,'#000');break;
  case 'phone':
   for(let i=0;i<10;i++)disk(i*16,i*i*.4,8,'#177a24');
   sprite('phone',0,0,1);break;
  case 'ring':
   for(let i=0;i<3;i++){ctx.beginPath();ctx.arc(8,0,6+6*i,2.37,3.92);ctx.lineWidth=3;ctx.strokeStyle=white;ctx.stroke()}
   break;
  case 'laser':box(-7,-3,20,6,white);break;
  case 'tear':disk(0,0,7,white);box(3,-4,11,7,white);break;
  case 'nose':for(let j=0;j<8;j++)box(-12+j*3,-j,3,2*j+1,white);break;
  case 'ghost':
   disk(0,0,18,white);box(-15,0,31,20,white);box(-12,-7,4,9,'black');box(-2,-7,4,9,'black');mid('$',3,4,2,'#888');break;
  default:{
   if(k==='♠'||k==='♦')ctx.rotate((b.angle||0)+PI/2);
   const s=r>7?4:r>5?3:2;mid(k,0,-3*s,s,white);
  }
 }
 ctx.restore();
}
function battlefield(g){
 const wave=g.phase==='wave',final=wave&&g.pattern===(g.neo?9:11);
 box(0,0,640,480,'black');
 if(!final){
  ctx.save();ctx.beginPath();ctx.rect(0,0,640,324);ctx.clip();
  if(g.neo)tunnel(320,0,180,258,42+g.turn*25);
  else{
   box(0,0,640,324,'#080524');curtain(320,140,570,314);
   for(let j=0;j<16;j++){
    let a=time*.43+j*PI/8;
    if(sin(a)<0)box(320+316*cos(a),48+26*sin(a),21,95,'#06062080');
   }
  }
  if(wave)box(0,0,640,324,'#0009');
  let X=g.neo?542:513,Y=g.neo?174:187;
  if(g.hurt>0)X+=sin(51*g.hurt)*8;
  if(!g.neo&&wave){X+=sin(g.t*3)*29;Y+=sin(g.t*4)*53}
  if(g.neo&&wave&&g.pattern===5){
   box(336,98,171,148,'#000');edge(336,98,171,148,green,3);
   sprite('face',475,172,1.36);
   for(let b of g.features||[])if(!b.hp)box(426,b.y-22,78,45,'#050309');
  }else{
   if(g.hurt>0&&floor(g.hurt*13)%2)ctx.filter='brightness(2.5)';
   cast(g.neo?1:0,X,Y,wave,g.hurt>0);ctx.filter='none';
  }
  if(g.hurt>0){
   line(X-51,Y+42,X+39,Y-48,white,6);
   mid(g.damage,X,Y-76+g.hurt*36,3,gold,1);
  }
  g.team.forEach((p,i)=>{
   let px=[94,119,130][i],py=(g.neo?212:132+i*62)+sin(time*4+i)*3;
   if(g.phase==='menu'&&actor(g)===p)px+=9;
   if(p.hp<=0||wave)ctx.globalAlpha=p.hp?.74:.29;
   sprite(p.id,px,py,1.28,p.hp?0:-1.5);
   ctx.globalAlpha=1;
   if(p.guard)edge(px-33,py-35,66,70,blue);
  });
  ctx.restore();
 }else if(g.neo)sprite('big',536,240,1.333);
 if(!final||g.neo){
  box(42,41,15,186,'#630000');box(42,227-g.tp*1.86,15,g.tp*1.86,g.tp===100?gold:'#ff9a30');
  label('TP',9,66,2);label(g.tp,4,87,2);label('%',14,106,2);
 }
 if(g.phase==='menu'&&!g.index){
  const jTalk=[['CHAOS, CHAOS!','LET US PLAY!'],['THE WORLD','IS SPINNING!'],['MY HEARTS','GO OUT TO YOU!'],['A BEAUTIFUL','KNIFE!'],['ENJOY THE','RIDE!'],['CLUBS FOR','EVERYONE!'],['SHINY, SHINY!'],['ROUND AND','ROUND!'],['AGAIN, AGAIN!'],['PICK A CARD!','ANY CARD!'],['MORE, MORE!'],['FINAL','CHAOS!']];
  const nTalk=[['HEY KRIS!','LOOK AT ME!'],['SPECIAL','[Delivery]'],['TAKE MY','[Heart]'],['FRESH','[Pipis]'],['HELLO?','HELLO!?'],['EYES ON','THE PRIZE!'],['NO MORE','[Strings]'],['DEAL OR','NO DEAL?'],['ONE LAST','[Offer]'],['TIME TO BE','A [BIG SHOT]']];
  const lines=g.ending?['CAN ANYONE','HEAR YOU?']:g.neo?nTalk[g.turn%10]:jTalk[g.turn%12];
  box(216,115,192,76,white);box(208,123,208,60,white);
  for(let i=0;i<8;i++)box(416+i*3,146+i,3,17-2*i,white);
  lines.forEach((msg,j)=>mid(msg,312,146-(lines.length-1)*12+j*24,2,'#050411'));
 }
 if(!wave){
  box(0,0,640,32,'#000b');label(bosses[select],14,10,2);
  box(171,11,144,10,'#581138');box(171,11,144*g.hp/g.max,10,green);
  label(Math.ceil(g.hp/g.max*100)+'%',325,9,2);
  if(g.ending)label('DEF MAX',478,10,2,gold);
  else if(g.tired>=5)label('TIRED',490,10,2,blue);
  else label('TURN '+(g.turn+1),510,10,2,violet);
 }
}
function arena(g){
 const {x,y,w,h}=g.area,s=g.soul;
 let l=x-w/2,top=y-h/2;
 box(l,top,w,h,'black');edge(l,top,w,h,green,3);
 if(g.core&&g.core.hp){
  const a=g.core;
  for(let i=0;i<12;i++)disk(a.x+(520-a.x)*i/12,a.y+(179-a.y)*i/12,9,'#287697');
  sprite('core',a.x,a.y,1.23);
 }
 if(g.neo&&g.pattern===1)line(0,301,640,301,white);
 if(g.neo&&g.pattern===9){
  mid(g.mode,125,300,3,red);
  line(l+w,top,437,166,green);line(l+w,top+h,437,190,green);
 }
 for(const b of g.bullets)drawProjectile(b,g);
 for(const f of g.fx)box(f.x,f.y,4,4,f.c);
 for(const b of g.shots){
  if(b.big){disk(b.x,b.y,14,gold);disk(b.x-2,b.y,9,'#000');box(b.x-23,b.y-3,20,6,gold)}
  else box(b.x-7,b.y-3,14,6,gold);
 }
 if(g.graze>0)edge(s.x-17,s.y-17,34,34,'#fff8');
 if(g.charge>.12)for(let i=0;i<4;i++){
  const a=i*PI/2+time*7,d=29-g.charge*24;
  disk(s.x+d*cos(a),s.y+d*sin(a),4,gold);
 }
 if(g.shield<=0||floor(g.shield*14)%2===0)heart(s.x,s.y,2,g.neo?gold:red,g.neo);
}
function statusBar(g){
 const menu=g.phase==='menu';
 box(0,326,640,154,'black');line(0,326,640,326,'#49414e');
 for(let i=0;i<g.team.length;i++){
  let p=g.team[i],x=g.neo?213:213*i,on=menu&&actor(g)===p,c=p.c;
  if(on){box(x,317,212,49,'black');edge(x+1,317,210,49,c)}
  let y=on?329:338;
  label(p.name,x+9,y,2,c);
  label(p.hp+'/'+p.max,x+97,y-3,2,p.hp?white:red);
  box(x+97,y+15,98,6,'#6b112b');box(x+97,y+15,98*p.hp/p.max,6,c);
  if(!p.hp)label('DOWN',x+10,y+17,1,red);
 }
 line(0,368,640,368,'#49414e');
 if(menu){
  let list=options(g),w=610/list.length;
  list.forEach(([name,,cost],i)=>{
   let active=i===g.choice,col=active?gold:cost>available(g)?'#91574d':'#ff9334';
   edge(17+i*w,379,round(w)-6,33,col);
   mid(name,14+(i+.5)*w,389,2,col,active?1:0);
  });
  const [name,action,cost]=list[g.choice];
  label('* '+(g.message||action+(cost?'  '+cost+' TP':name==='ITEM'?'  X'+g.items:'')),16,427,2,g.message?pink:white);
  const hint=g.ending?'DEF is maxed out. Call for help.':g.tired>=5?'Ralsei can now pacify Jevil.':
   g.index?'X  Back     Z  Confirm':g.turn===0?'Left / right  Choose      Z  Confirm':'Next / '+g.wave;
  label(hint,16,455,2,violet);
 }else if(g.phase==='strike'){
  g.bars.forEach((b,i)=>{
   let y=374+i*34,offset=b.offset??g.t-b.target;
   label(b.p.name,9,y+7,2,b.p.c);edge(107,y,105,27,b.p.c);box(123,y,5,27,gold);
   const pos=125-offset*320;
   for(let k=5;k>=0;k--)box(pos+10*k,y,5,27,k?'#646071':white);
   if(b.quality!==undefined)label(b.quality>.8?'PERFECT':'HIT',240,y+6,2,gold);
  });
  box(113,267,414,40,'#000c');mid('Z  Strike at the yellow line',320,280,2);
 }else if(g.phase==='result'){
  g.log.forEach((msg,i)=>label('* '+msg,16,380+30*i,2));
  if(g.ending&&g.calls>0&&g.calls<3)label('But nobody came.',44,415,2,violet);
 }else if(g.phase==='wave'){
  mid(g.wave,320,387,2,g.neo?gold:white);
  box(160,416,320,4,'#262135');box(160,416,320*(1-g.t/g.duration),4,g.neo?gold:violet);
  mid(g.neo?'Z  Shoot / Hold to charge    X  Slow':'Arrows  Move    X  Slow    Esc  Pause',320,443,2,'#b5adcd');
 }
}
function popup(g){
 const win=g.phase==='won',c=paused?white:win?gold:red;
 box(0,0,640,480,'#000b');box(78,102,484,274,'black');edge(78,102,484,274,c,4);
 mid(paused?'PAUSED':win?'VICTORY':'GAME OVER',320,132,5,c,1);
 mid(bosses[select]+' / '+g.hits+' HITS / '+(g.turn+1)+' TURNS',320,195,2);
 if(paused){
  ['RESUME','RETRY','BOSS SELECT'].forEach((s,i)=>{
   mid(s,320,239+i*39,3,i===pauseIndex?gold:white);
   if(i===pauseIndex)heart(195,249+i*39,2);
  });
 }else{
  mid(win?g.pacified?'Jevil fell asleep.':g.neo?'The strings are silent.':'Chaos is finally quiet.':'Stay determined.',320,246,2,violet);
  mid('Z  RETRY     X  BOSS SELECT',320,317,2,gold);
 }
}
function render(g){
 ctx.save();
 if(g.shake>0)ctx.translate(round(sin(time*92)*4),round(3*cos(time*72)));
 battlefield(g);
 if(g.phase==='wave')arena(g);
 statusBar(g);
 if(g.phase==='freeze'){
  for(let i=0;i<55;i++){
   let x=520+sin(i*41)*min(g.t*220,520),h=min(420,max(0,g.t*450-i*12));
   line(x,335,x+16*sin(i),335-h,'#b2faff',7);
  }
  box(0,0,640,480,'rgba(203,255,255,'+min(1,g.t*.55)+')');
 }
 ctx.restore();
 if(paused||g.phase==='won'||g.phase==='lost')popup(g);
}

function pause(){
 paused=!paused;pauseIndex=0;keys.clear();game.charge=0;tone(350);
}
function choose(i){
 if(i!==select){select=i;tone(510);cv.setAttribute('aria-label','Boss select. '+bosses[i])}
}
function input(key){
 if(!game){
  if(key==='left'||key==='up')choose((select+2)%3);
  if(key==='right'||key==='down')choose((select+1)%3);
  if(key==='z')start();
  return;
 }
 let g=game;
 if(g.phase==='won'||g.phase==='lost'){
  if(g.t<.4)return;
  if(key==='x'||key==='esc')leave();
  if(key==='z')start();
  return;
 }
 if(key==='esc'){pause();return}
 const d=key==='right'||key==='down'?1:key==='left'||key==='up'?-1:0;
 if(paused){
  if(d){pauseIndex=(pauseIndex+d+3)%3;tone(510)}
  if(key==='x')pause();
  if(key==='z')[pause,start,leave][pauseIndex]();
  return;
 }
 if(g.phase==='menu'){
  if(d){let count=options(g).length;g.choice=(g.choice+d+count)%count;tone(510);g.message=''}
  if(key==='x'&&g.index){g.index--;g.choice=g.commands.pop().choice;g.message='';tone(250)}
  if(key==='z')command(g);
 }else if(key==='z'){
  if(g.phase==='strike')strike(g);
  else if(g.phase==='result'&&g.t>.36)next(g);
  else if(g.phase==='wave'&&g.neo)shoot(g);
 }
}
function full(){
 if(document.fullscreenElement)document.exitFullscreen().catch(()=>{});
 else document.body.requestFullscreen?.().catch(()=>{});
}
function mute(){muted=!muted;byId('sound').textContent='Sound '+(muted?'off':'on')+' [M]';tone(500)}
byId('full').hidden=!document.fullscreenEnabled;
byId('full').onclick=full;byId('leave').onclick=leave;byId('sound').onclick=mute;
const codes={KeyA:'left',KeyD:'right',KeyW:'up',KeyS:'down',ArrowUp:'up',ArrowDown:'down',ArrowRight:'right',ArrowLeft:'left',
 KeyZ:'z',Enter:'z',Space:'z',KeyX:'x',ShiftLeft:'x',ShiftRight:'x',Escape:'esc',KeyP:'esc',KeyM:'mute',KeyF:'full'};
window.addEventListener('keydown',e=>{
 if(e.metaKey||e.altKey||e.ctrlKey||!atlas.naturalWidth)return;
 let k=codes[e.code];if(!k)return;
 if(e.target.closest?.('nav')&&['Enter','Space'].includes(e.code))return;
 e.preventDefault();if(e.repeat)return;
 wake();cv.focus({preventScroll:true});
 if(k==='full')return full();
 if(k==='mute')return mute();
 keys.add(k);input(k);
});
window.addEventListener('keyup',e=>{
 const k=codes[e.code];keys.delete(k);
 if(k==='z'&&game?.phase==='wave'&&game.neo&&!paused){
  if(game.charge>.43)shoot(game,true);game.charge=0;
 }
});
window.addEventListener('blur',()=>{
 keys.clear();
 if(game&&!paused&&!['won','lost'].includes(game.phase))pause();
});
function hitCard(e){
 let r=cv.getBoundingClientRect(),x=(e.clientX-r.left)*816/r.width-42,y=(e.clientY-r.top)*480/r.height;
 if(x>=0&&x<747&&x%249<234&&y>=118&&y<=389)return floor(x/249);
 return -1;
}
cv.onpointermove=e=>{
 const i=game?-1:hitCard(e);
 cv.style.cursor=i<0?'default':'pointer';
 if(i>=0)choose(i);
};
cv.onclick=e=>{
 if(game||!atlas.naturalWidth)return;
 let i=hitCard(e);if(i<0)return;
 wake();choose(i);start();cv.style.cursor='default';
};
let previous=0;
function frame(ms){
 let delta=min(.065,(ms-previous)/1000);previous=ms;
 if(!paused)time+=delta;
 if(game){
  if(!paused)while(delta>0){let dt=min(1/120,delta);step(game,dt);delta-=dt}
  render(game);
 }else lobby();
 requestAnimationFrame(frame);
}
atlas.onload=()=>{resize(false);requestAnimationFrame(frame)};
atlas.onerror=()=>{mid('Sprite load failed. Reload to retry.',408,228,2,red)};
atlas.src='cast.png';
