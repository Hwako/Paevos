/* Paevos · Mint prototype. Sample data only; nothing leaves this device. */
(() => {
const TODAY = '2026-11-12';
const KEY = 'paevos-green-directions-v1-' + (new URLSearchParams(location.search).get('direction') || 'forest');

/* ---------- data ---------- */
const CATS = {
  groceries:{name:'Groceries',color:'#8fbfa6'},
  dining:{name:'Dining & coffee',color:'#d6b27c'},
  transport:{name:'Transport',color:'#8fa8cc'},
  shopping:{name:'Shopping',color:'#b7a79b'},
  entertainment:{name:'Entertainment',color:'#a39fac'},
  health:{name:'Health',color:'#a1b3b0'},
  personal:{name:'Personal care',color:'#bba9a2'},
  other:{name:'Other',color:'#b6a2c8'},
  bills:{name:'Bills',color:'#66756d'},
  income:{name:'Income',color:'#1f7a68'}
};
const SPEND = ['groceries','dining','transport','shopping','entertainment','health','personal','other'];
const MERCH = {
  'Starbucks':['#00704a','S'],'Metro pass':['#0b5cad','icon:train'],'Blue Bottle':['#1b7fc4','B'],'Sweetgreen':['#2d7a3a','S'],
  'Whole Foods':['#00674b','W'],'Uber':['#111111','U'],'Ralphs':['#c8102e','R'],'Target':['#cc0000','icon:target'],'Bavel':['#8a5a3c','B'],
  'Jon & Vinny’s':['#b0322b','J'],'Dayglow':['#e39b12','D'],'Trader Joe’s':['#b3202a','T'],'Gjusta':['#6b5b4a','G'],'Shell':['#f4c400','icon:fuel','#3a2c00'],
  'Rent':['#5b6b63','icon:home'],'Paycheck':['#1f7a68','icon:arrowdown'],
  'Car insurance':['#2b3a55','icon:car'],'Spotify':['#1ed760','icon:spotify','#0b0b0b'],'Internet':['#3b6fd8','icon:wifi'],'Phone':['#5b6b63','icon:phone']
};
function seed(){
  const tx=[['t1','Starbucks',12,'dining','2026-11-12','pending'],['t2','Metro pass',46,'transport','2026-11-12','posted'],['t3','Blue Bottle',4,'dining','2026-11-12','posted'],['t4','Sweetgreen',18,'dining','2026-11-11','posted'],['t5','Whole Foods',82,'groceries','2026-11-10','posted'],['t6','Uber',22,'transport','2026-11-09','posted'],['t7','Ralphs',38.2,'groceries','2026-11-08','posted'],['t8','Target',35.8,'groceries','2026-11-08','posted'],['t9','Bavel',90,'dining','2026-11-08','posted'],['t10','Jon & Vinny’s',52,'dining','2026-11-07','posted'],['t11','Dayglow',6,'dining','2026-11-06','posted'],['t12','Whole Foods',76,'groceries','2026-11-05','posted'],['t13','Uber',20,'transport','2026-11-04','posted'],['t14','Trader Joe’s',64,'groceries','2026-11-03','posted'],['t15','Gjusta',12,'dining','2026-11-02','posted'],['t16','Shell',38,'transport','2026-11-01','posted'],['t17','Rent',1480,'bills','2026-11-01','posted','bill'],['t18','Paycheck',3200,'income','2026-11-01','posted','income']]
    .map(([id,name,amount,category,date,status,type])=>({id,name,amount,category,date,status,type:type||'expense',note:'',reviewed:!['t2','t3','t4'].includes(id)}));
  return {
    theme:'system',reduce:false,profile:{name:'',email:''},
    accounts:[
      {id:'a1',bank:'Chase',name:'Everyday checking',kind:'checking',mask:'4821',balance:1946.32,skin:'b-chase'},
      {id:'a2',bank:'Ally',name:'Emergency savings',kind:'savings',mask:'9306',balance:1840,skin:'b-ally'},
      {id:'a3',bank:'Ally',name:'Bills checking',kind:'checking',mask:'6158',balance:900,skin:'b-ally2'},
      {id:'a4',bank:'Capital One',name:'Travel savings',kind:'savings',mask:'2047',balance:420,skin:'b-cap'}],
    budgets:{groceries:500,dining:250,transport:200,other:250},
    goals:[{id:'emergency',name:'Emergency fund',target:3000,saved:1840,monthly:160,icon:'shield'},{id:'japan',name:'Japan trip',target:2400,saved:420,monthly:120,icon:'plane'}],
    debts:[{id:'card',name:'Credit card',balance:2480.5,original:3600,apr:19.99,monthly:180,icon:'card'},{id:'car-loan',name:'Car loan',balance:12640,original:18000,apr:5.4,monthly:385,icon:'car'},{id:'mortgage',name:'Mortgage',balance:214800,original:250000,apr:4.5,monthly:1450,icon:'home'}],
    bills:[{id:'insurance',name:'Car insurance',amount:142,previous:142,due:'2026-11-13',frequency:'Monthly',status:'upcoming',history:[142,142,142]},{id:'spotify',name:'Spotify',amount:12,previous:12,due:'2026-11-15',frequency:'Monthly',status:'upcoming',history:[12,12,12]},{id:'internet',name:'Internet',amount:68,previous:62,due:'2026-11-20',frequency:'Monthly',status:'upcoming',history:[62,62,62]},{id:'rent',name:'Rent',amount:1480,previous:1480,due:'2026-11-01',frequency:'Monthly',status:'paid',history:[1480,1480,1480]}],
    transactions:tx,chat:[]
  };
}
let S;
try{S=JSON.parse(localStorage.getItem(KEY))||seed()}catch(e){S=seed()}
function restoreCustomCategories(){for(const c of (S.customCategories||[])){if(!CATS[c.id]){CATS[c.id]={name:c.name,color:'#a1b7aa'};SPEND.push(c.id)}}}
restoreCustomCategories();
const save=()=>localStorage.setItem(KEY,JSON.stringify(S));

/* ---------- helpers ---------- */
const $=(s,r=document)=>r.querySelector(s);
const esc=s=>String(s).replace(/[&<>"]/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]));
const fmt=(n,dec=true)=>{const v=Math.abs(n),s=v.toLocaleString('en-US',{minimumFractionDigits:dec&&v%1?2:0,maximumFractionDigits:dec?2:0});return (n<0?'−':'')+'$'+s};
const fmt2=n=>(n<0?'−':'')+'$'+Math.abs(n).toLocaleString('en-US',{minimumFractionDigits:2,maximumFractionDigits:2});
const short=n=>n>=10000?'$'+(n/1000).toFixed(n>=100000?0:1)+'k':fmt(n,false);
function money(n,cls=''){const v=Math.abs(n),w=Math.floor(v),c=Math.round((v-w)*100);return `<div class="money num ${cls}"><span class="cur">${n<0?'−':''}$</span>${w.toLocaleString('en-US')}<span class="cents">.${String(c).padStart(2,'0')}</span></div>`}
const D=s=>{const [y,m,d]=s.split('-').map(Number);return new Date(y,m-1,d)};
const iso=d=>d.getFullYear()+'-'+String(d.getMonth()+1).padStart(2,'0')+'-'+String(d.getDate()).padStart(2,'0');
const days=(a,b)=>Math.round((D(b)-D(a))/864e5);
const mon=['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
const wk=['Sun','Mon','Tue','Wed','Thu','Fri','Sat'];
const wkLong=['Sunday','Monday','Tuesday','Wednesday','Thursday','Friday','Saturday'];
const md=s=>mon[D(s).getMonth()]+' '+D(s).getDate();
function rel(s){const n=days(TODAY,s);return n===0?'Today':n===1?'Tomorrow':n===-1?'Yesterday':n>1&&n<7?wkLong[D(s).getDay()]:md(s)}
function addMonths(n){const d=D(TODAY);d.setDate(1);d.setMonth(d.getMonth()+n);return mon[d.getMonth()]+' '+d.getFullYear()}
function goalMonths(g){const remaining=Math.max(0,g.target-g.saved);return remaining===0?0:g.monthly>0?Math.ceil(remaining/g.monthly):Infinity}
const sum=(a,f=x=>x)=>a.reduce((t,x)=>t+f(x),0);

const CATEGORY_ICONS={"groceries":"<path d=\"M4 9h16l-1 10H5L4 9Z\"/><path d=\"m8 9 4-6 4 6\"/>","dining":"<path d=\"M6 3v7M9 3v7M6 7h3M7.5 10v11M16 3c-3 3-3 8 0 8v10M16 3v8\"/>","transport":"<rect x=\"4\" y=\"5\" width=\"16\" height=\"13\" rx=\"3\"/><path d=\"M7 18v2M17 18v2M4 11h16M8 15h.01M16 15h.01\"/>","shopping":"<path d=\"M4 8h16l-1 12H5L4 8Z\"/><path d=\"M9 8V6a3 3 0 0 1 6 0v2\"/>","entertainment":"<rect x=\"3\" y=\"5\" width=\"18\" height=\"14\" rx=\"2\"/><path d=\"m10 9 5 3-5 3Z\"/>","health":"<path d=\"M9 4h6v5h5v6h-5v5H9v-5H4V9h5Z\"/>","personal":"<path d=\"M8 8h8l1 12H7L8 8ZM10 8V5h4v3M10 5V3h5\"/>","other":"<circle cx=\"5\" cy=\"12\" r=\"1\"/><circle cx=\"12\" cy=\"12\" r=\"1\"/><circle cx=\"19\" cy=\"12\" r=\"1\"/>"};
function categoryIcon(id){const path=CATEGORY_ICONS[id];return path?`<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${path}</svg>`:`<span class="category-initial">${esc(CATS[id].name.trim().split(/\s+/).slice(0,2).map(word=>Array.from(word)[0]||'').join('').toLocaleUpperCase())}</span>`}

/* ---------- derived ---------- */
const total=()=>sum(S.accounts,a=>a.balance);
const checking=()=>sum(S.accounts.filter(a=>a.kind==='checking'),a=>a.balance);
const posted=()=>S.transactions.filter(t=>t.status==='posted');
const spendTx=()=>posted().filter(t=>t.type==='expense'&&SPEND.includes(t.category));
const spent=c=>sum(spendTx().filter(t=>!c||t.category===c),t=>t.amount);
const pendingAmt=()=>sum(S.transactions.filter(t=>t.status==='pending'&&t.type==='expense'),t=>t.amount);
const upcoming=()=>S.bills.filter(b=>b.status==='upcoming').sort((a,b)=>a.due<b.due?-1:1);
const billsDue=()=>sum(upcoming(),b=>b.amount);
const categoryInUse=c=>(Number(S.budgets[c])>0)||S.transactions.some(t=>t.type==='expense'&&t.category===c)||(S.enabledCategories||[]).includes(c)||(S.customCategories||[]).some(x=>x.id===c);
const budgetTotal=()=>sum(SPEND,c=>S.budgets[c]||0);
const budgetLeft=()=>sum(SPEND,c=>Math.max(0,(S.budgets[c]||0)-spent(c)));
const toReview=()=>S.transactions.filter(t=>!t.reviewed&&t.type==='expense'&&t.status==='posted');
const monthDaysLeft=()=>{const d=D(TODAY);return new Date(d.getFullYear(),d.getMonth()+1,0).getDate()-d.getDate()+1};
function netSince(){return sum(posted(),t=>t.type==='income'?t.amount:-t.amount)}
function balanceSeries(){const d0=D(TODAY).getDate(),out=[];for(let d=0;d<=d0;d++){const after=posted().filter(t=>D(t.date).getDate()>d);out.push(total()-sum(after,t=>t.type==='income'?t.amount:-t.amount))}return out}
function payoffMonths(d){if(d.balance<=0)return 0;const r=d.apr/1200;if(!d.monthly)return Infinity;if(r===0)return Math.ceil(d.balance/d.monthly);if(d.monthly<=d.balance*r)return Infinity;return Math.ceil(-Math.log(1-r*d.balance/d.monthly)/Math.log(1+r))}
function afford(amount,o){const bal=checking(),pend=pendingAmt(),bills=o.bills?billsDue():0,bud=o.budget?budgetLeft():0;return {bal,pend,bills,bud,buffer:o.buffer||0,left:bal-pend-amount-bills-bud-(o.buffer||0)}}

/* ---------- icons ---------- */
const P={
  gear:'<circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.7 1.7 0 0 0 .3 1.8l.1.1a2 2 0 1 1-2.8 2.8l-.1-.1a1.7 1.7 0 0 0-1.8-.3 1.7 1.7 0 0 0-1 1.5V21a2 2 0 1 1-4 0v-.1a1.7 1.7 0 0 0-1.1-1.5 1.7 1.7 0 0 0-1.8.3l-.1.1a2 2 0 1 1-2.8-2.8l.1-.1a1.7 1.7 0 0 0 .3-1.8 1.7 1.7 0 0 0-1.5-1H3a2 2 0 1 1 0-4h.1a1.7 1.7 0 0 0 1.5-1.1 1.7 1.7 0 0 0-.3-1.8l-.1-.1a2 2 0 1 1 2.8-2.8l.1.1a1.7 1.7 0 0 0 1.8.3H9a1.7 1.7 0 0 0 1-1.5V3a2 2 0 1 1 4 0v.1a1.7 1.7 0 0 0 1 1.5 1.7 1.7 0 0 0 1.8-.3l.1-.1a2 2 0 1 1 2.8 2.8l-.1.1a1.7 1.7 0 0 0-.3 1.8V9a1.7 1.7 0 0 0 1.5 1H21a2 2 0 1 1 0 4h-.1a1.7 1.7 0 0 0-1.5 1z"/>',
  eye:'<path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/>',
  up:'<path d="M12 19V5M6 11l6-6 6 6"/>',down:'<path d="M12 5v14M6 13l6 6 6-6"/>',
  right:'<path d="M9 5l7 7-7 7"/>',left:'<path d="M15 5l-7 7 7 7"/>',x:'<path d="M6 6l12 12M18 6 6 18"/>',
  plus:'<path d="M12 5v14M5 12h14"/>',search:'<circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/>',
  dollar:'<circle cx="12" cy="12" r="9"/><path d="M15 9.2c-.6-.9-1.7-1.4-3-1.4-1.7 0-2.8.8-2.8 2s1.1 1.7 2.8 2.1 2.9.9 2.9 2.2-1.2 2.1-2.9 2.1c-1.4 0-2.5-.5-3.1-1.5M12 6v1.8M12 16.2V18"/>',
  home4:'<rect x="4" y="4" width="7" height="7" rx="2"/><rect x="13" y="4" width="7" height="7" rx="2"/><rect x="4" y="13" width="7" height="7" rx="2"/><rect x="13" y="13" width="7" height="7" rx="2"/>',
  activity:'<path d="M3 17l5-6 4 3 6-8 3 3"/>',budget:'<path d="M6 4v16M12 4v16M18 4v16M4 9h4M10 14h4M16 7h4"/>',
  goals:'<circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="4"/>',
  shield:'<path d="M12 3l7 3v5c0 4.5-3 8.3-7 10-4-1.7-7-5.5-7-10V6z"/>',plane:'<path d="M10.5 13.5 4 11l1.5-1.5 7 1L17 6a1.8 1.8 0 0 1 2.5 2.5l-4.5 4.5 1 7L14.5 21.5 12 15l-3 3v2.5L7.5 22 6 18l-4-1.5L3.5 15H6z"/>',
  card:'<rect x="3" y="5.5" width="18" height="13" rx="2.5"/><path d="M3 10h18M7 15h3"/>',
  car:'<path d="M5 16v-4l2-5h10l2 5v4M5 16h14M5 16v2h2v-2M17 16v2h2v-2M5 12h14"/>',
  home:'<path d="M4 11 12 4l8 7v8.5a.5.5 0 0 1-.5.5H15v-6H9v6H4.5a.5.5 0 0 1-.5-.5z"/>',
  wifi:'<path d="M3.5 9.5a12 12 0 0 1 17 0M6.5 12.5a7.5 7.5 0 0 1 11 0M9.5 15.5a3.2 3.2 0 0 1 5 0"/><circle cx="12" cy="18.3" r=".6"/>',
  train:'<rect x="6" y="3.5" width="12" height="13" rx="3"/><path d="M6 10h12M9 20l-1.5 1.5M15 20l1.5 1.5M9 13.5h.01M15 13.5h.01"/>',
  target:'<circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="4.5"/><circle cx="12" cy="12" r="1.2"/>',
  fuel:'<path d="M5 20V6a2 2 0 0 1 2-2h5a2 2 0 0 1 2 2v14M4 20h11M5 10h9M14 9l3 2v6a1.5 1.5 0 0 0 3 0V8l-3-3"/>',
  arrowdown:'<path d="M12 5v14M6 13l6 6 6-6"/>',phone:'<rect x="7" y="3" width="10" height="18" rx="2.5"/><path d="M11 18h2"/>',
  spotify:'<path d="M6 9.2c4-1.2 8.4-.8 12 1.2M6.8 12.6c3.3-.9 6.8-.6 9.8 1M7.6 15.8c2.6-.6 5.2-.4 7.6.8"/>',
  bills:'<path d="M6 3h12v18l-3-2-3 2-3-2-3 2z"/><path d="M9 8h6M9 12h6"/>',bank:'<path d="M3 10 12 4l9 6M5 10v8M9.5 10v8M14.5 10v8M19 10v8M3 20h18"/>',
  moon:'<path d="M20 14.5A8 8 0 0 1 9.5 4 8 8 0 1 0 20 14.5z"/>',sun:'<circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"/>',
  motion:'<path d="M4 12h3l2-5 4 10 2-5h5"/>',reset:'<path d="M4 4v6h6"/><path d="M5 15a7 7 0 1 0 1.5-7.5L4 10"/>',
  info:'<circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 8h.01"/>',check:'<path d="m5 12.5 4.5 4.5L19 7.5"/>',send:'<path d="M12 19V5M6 11l6-6 6 6"/>',
  trend:'<path d="M3 17l6-6 4 4 8-8M15 7h6v6"/>',pie:'<path d="M12 3v9h9A9 9 0 1 1 12 3z"/><path d="M15 3.5A9 9 0 0 1 20.5 9H15z"/>',spark:'<path d="M12 3v4M12 17v4M3 12h4M17 12h4"/>',
  basket:'<path d="M4 9h16l-1.5 10a1.5 1.5 0 0 1-1.5 1.3H7a1.5 1.5 0 0 1-1.5-1.3z"/><path d="M8.5 9 11 4M15.5 9 13 4M9 13v4M15 13v4M12 13v4"/>',
  cup:'<path d="M5 8h12v5a6 6 0 0 1-12 0z"/><path d="M17 9.5h1.5a2.5 2.5 0 0 1 0 5H17M8 3.5v2M11 3.5v2M14 3.5v2"/>',
  minus:'<path d="M5 12h14"/>',
  pen:'<path d="M4 20h4L19 9l-4-4L4 16z"/>',tag:'<path d="M3 12V4h8l9 9-8 8z"/><circle cx="7.5" cy="8.5" r="1.2"/>'
};
const I=(n,c='')=>`<svg class="i ${c}" viewBox="0 0 24 24">${P[n]||''}</svg>`;
const LOGO={'Starbucks':'starbucks.png','Metro pass':'metro.png','Blue Bottle':'bluebottle.svg','Sweetgreen':'sweetgreen.png','Whole Foods':['wholefoods-wordmark.svg',1],'Uber':'uber.png','Ralphs':['ralphs.png',1],'Target':'target.png','Bavel':['bavel.png',1],'Jon & Vinny’s':['jonvinnys.png',1],'Dayglow':'dayglow.png','Trader Joe’s':'traderjoes.png','Gjusta':['gjusta.png',1],'Shell':['shell.png',1],'Spotify':['spotify.svg',1]};
function mark(name,cls=''){const lg=LOGO[name];if(lg){const [f,pad]=Array.isArray(lg)?lg:[lg,0];return `<span class="mk logo ${pad?'pad':''} ${cls}"><img src="${f==='wholefoods-wordmark.svg'?'assets/':'../mint/logos/'}${f}" alt="${esc(name)}"></span>`}const m=MERCH[name]||['#7c9086',name[0]];const inner=m[1].startsWith('icon:')?I(m[1].slice(5)):esc(m[1]);return `<span class="mk ${cls}" style="background:${m[0]};color:${m[2]||'#fff'}">${inner}</span>`}
function bankLogo(a){if(a.bank==='Chase')return `<span class="blogo"><img src="../home-assets/chase.svg" alt=""></span>`;if(a.bank==='Capital One')return `<span class="blogo full"><img src="../home-assets/capitalone.png" alt=""></span>`;if(a.bank==='Ally')return `<span class="blogo full"><img src="../home-assets/ally.png" alt=""></span>`;return `<span class="blogo word">${esc(a.bank.toLowerCase())}</span>`}
function smooth(pts){if(pts.length<2)return '';let d=`M${pts[0][0]} ${pts[0][1]}`;for(let i=0;i<pts.length-1;i++){const p0=pts[i-1]||pts[i],p1=pts[i],p2=pts[i+1],p3=pts[i+2]||p2;const c1=[p1[0]+(p2[0]-p0[0])/6,p1[1]+(p2[1]-p0[1])/6],c2=[p2[0]-(p3[0]-p1[0])/6,p2[1]-(p3[1]-p1[1])/6];d+=` C${c1[0].toFixed(1)} ${c1[1].toFixed(1)} ${c2[0].toFixed(1)} ${c2[1].toFixed(1)} ${p2[0].toFixed(1)} ${p2[1].toFixed(1)}`}return d}
const ring=(pct,cls='')=>{const r=19,c=2*Math.PI*r;return `<div class="ring ${cls}"><svg viewBox="0 0 46 46"><circle class="tr" cx="23" cy="23" r="${r}"/><circle class="fg" cx="23" cy="23" r="${r}" stroke-dasharray="${c}" stroke-dashoffset="${c*(1-Math.min(1,pct))}"/></svg><span>${Math.round(pct*100)}%</span></div>`};
const head=(title,actions='',eyebrow='')=>`<header class="head in">${'<div>'+(eyebrow?`<div class="eyebrow">${eyebrow}</div>`:'')+`<h1>${title}</h1></div>`}<div class="head-actions">${actions}</div></header>`;
const sampleRow=()=>'';
const gearBtn=`<button class="icon-btn" data-act="settings" aria-label="Settings">${I('gear')}</button>`;
const subhead=(title,right='')=>`<div class="subhead"><button class="back" data-act="back">${I('left')}Back</button><h2>${title}</h2><div>${right}</div></div>`;

/* ---------- pages ---------- */
const pages={};
pages.home=()=>{
  const t=total(),ser=balanceSeries(),mn=Math.min(...ser),mx=Math.max(...ser),W=390,H=96,n=ser.length;
  const pts=ser.map((v,i)=>[i/(n-1)*(W-24),10+(1-(v-mn)/((mx-mn)||1))*(H-20)]);const line=smooth(pts),last=pts[n-1];
  const delta=netSince(),bills=upcoming(),rev=toReview(),in9=bills.filter(b=>days(TODAY,b.due)<=8),w=Math.floor(t),c=Math.round((t-w)*100);
  const EDGE={'b-chase':'#1a6cbb','b-ally':'#86307f','b-ally2':'#c27bb6','b-cap':'#d03027'};
  return `<div class="wash"></div>
  <header class="phead in"><div><small>${wkLong[D(TODAY).getDay()]}, ${md(TODAY)}</small><h1>Home</h1></div>${gearBtn}</header>
  <section class="pbal in" style="animation-delay:.06s">
    <div class="plbl">Total cash · ${S.accounts.length} accounts</div>
    <div class="pamt num"><span class="d">$</span>${w.toLocaleString('en-US')}<span class="c">.${String(c).padStart(2,'0')}</span></div>
    <div class="pdelta"><b>${delta<0?'−':'+'}${fmt(Math.abs(delta),false)}</b> since ${mon[D(TODAY).getMonth()]} 1</div>
    <div class="pspark interactive-chart" role="slider" tabindex="0" aria-label="Balance history" aria-valuemin="0" aria-valuemax="${n-1}" aria-valuenow="${n-1}" aria-valuetext="Today, ${fmt2(t)}."><svg viewBox="0 0 ${W} ${H}" preserveAspectRatio="none"><defs><linearGradient id="gfill" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="var(--accent)" stop-opacity=".16"/><stop offset="1" stop-color="var(--accent)" stop-opacity="0"/></linearGradient></defs>
      <path class="ar" d="${line} L${last[0]} ${H} L0 ${H}Z"/><path class="ln" d="${line}"/><circle class="now" cx="${last[0]}" cy="${last[1]}" r="4"/><line class="chart-guide" x1="0" x2="0" y1="0" y2="${H}"/><circle class="chart-marker" cx="0" cy="0" r="4"/></svg><div class="chart-readout" aria-live="polite"></div></div>
    <div class="pticks"><span>${mon[D(TODAY).getMonth()]} 1</span><span>Touch and drag to explore</span><span>Today</span></div>
  </section>
  <div class="psec in" style="animation-delay:.1s"><h2>Accounts</h2>${S.accounts.length>1?'<button class="account-order-link" data-act="account-order">Edit order</button>':'<span>No accounts</span>'}</div>
  <div class="rail prail in" style="animation-delay:.12s" data-rail>${S.accounts.map(a=>{const w=Math.floor(a.balance),c=Math.round((a.balance-w)*100);return `<button class="pcard" style="--edge:${EDGE[a.skin]}" data-act="account" data-id="${a.id}"><div class="pc-top"><span class="pc-bank">${bankLogo(a)}<b>${esc(a.bank)}</b></span><span class="pc-kind">${a.kind}</span></div><div class="pc-nm">${esc(a.name)}</div><div class="pc-val num">${fmt2(a.balance)}</div><div class="pc-bottom"><span class="pc-mask">•••• ${esc(a.mask)}</span><span>Available balance</span></div></button>`}).join('')}</div>
  <div class="ppager in" data-dots>${S.accounts.map((_,i)=>`<i class="${i?'':'on'}"></i>`).join('')}</div>
  <button class="pafford in" style="animation-delay:.16s" data-act="push" data-page="afford"><span class="ic">${I('dollar')}</span><span class="tx"><b>Afford it</b><span>Check before you buy</span></span><span class="go">Check</span></button>
  <div class="psec in" style="animation-delay:.2s"><h2>Upcoming bills</h2><button class="num" data-act="push" data-page="bills">${fmt(sum(in9,b=>b.amount),false)} · next 9 days ›</button></div>
  <div class="ppanel in" style="animation-delay:.22s">${bills.map(b=>{const n=days(TODAY,b.due),up=b.amount>b.previous;return `<button class="pbill" data-act="bill" data-id="${b.id}"><div class="pdate"><small>${wk[D(b.due).getDay()]}</small><b>${D(b.due).getDate()}</b></div><div class="mid"><b>${esc(b.name)}${n<=1?`<span class="soon">${rel(b.due)}</span>`:''}</b><span class="${up?'warn':''}">${up?fmt(b.amount-b.previous)+' more than last month':b.frequency}</span></div><div class="amt num">${fmt(b.amount)}</div></button>`}).join('')}<div class="ptotal"><span>${in9.length} bills</span><b class="num">${fmt2(sum(in9,b=>b.amount))}</b></div></div>
  ${rev.length?`<button class="preview in" style="animation-delay:.26s" data-act="review"><div class="faces">${rev.slice(0,3).map(t=>mark(t.name)).join('')}</div><span class="tx"><b>${rev.length} transactions to review</b><span>${rev.map(t=>t.name).join(', ')}</span></span><span class="r">Review</span></button>`:''}
  <div style="height:16px"></div>`;
};
function billTile(b){const n=days(TODAY,b.due),up=b.amount>b.previous;return `<button class="tile" data-act="bill" data-id="${b.id}"><div class="tile-top">${mark(b.name,'sq')}<span class="when ${n<=1?'soon':''}">${n<=1?rel(b.due):n<7?wk[D(b.due).getDay()]:md(b.due)}</span></div><div class="tile-name">${esc(b.name)}</div><div class="tile-amt num">${fmt(b.amount)}${up?`<em class="upflag">+${fmt(b.amount-b.previous)}</em>`:''}</div></button>`}
/* ---------- shared visuals ---------- */
const MONTHS=['January','February','March','April','May','June','July','August','September','October','November','December'];
function donut(segs,size=120,sw=14,gap=1.5){const r=(size-sw)/2,c=2*Math.PI*r,t=sum(segs,s=>s.v)||1;let off=0;return `<svg class="donut" viewBox="0 0 ${size} ${size}" width="${size}" height="${size}"><circle cx="${size/2}" cy="${size/2}" r="${r}" fill="none" stroke="var(--rule)" stroke-width="${sw}"/>${segs.map(s=>{const len=Math.max(0,s.v/t*c-gap),o=off;off+=s.v/t*c;return `<circle cx="${size/2}" cy="${size/2}" r="${r}" fill="none" stroke="${s.color}" stroke-width="${sw}" stroke-dasharray="${len} ${c}" stroke-dashoffset="${-o}" transform="rotate(-90 ${size/2} ${size/2})"/>`}).join('')}</svg>`}
const GOALTINT=['#5da98b','#9ac5b3','#3f806a','#b2d0c0','#779e8c'];
const tint=(c,p)=>`color-mix(in srgb, ${c} ${p}%, transparent)`;

/* ---------- activity ---------- */
let actFilter='all',actDay=null,actQuery='',showSearch=false;
pages.activity=()=>{
  const d0=D(TODAY).getDate(),M=D(TODAY).getMonth(),perDay=[...Array(d0)].map((_,i)=>sum(spendTx().filter(t=>D(t.date).getDate()===i+1),t=>t.amount));
  const mx=Math.max(...perDay,1),top=perDay.indexOf(Math.max(...perDay))+1,tot=spent(),pend=pendingAmt(),avg=tot/d0;
  const ws=D(TODAY).getDate()-D(TODAY).getDay(),thisWk=sum(spendTx().filter(t=>D(t.date).getDate()>=ws),t=>t.amount),lastWk=sum(spendTx().filter(t=>{const x=D(t.date).getDate();return x>=ws-7&&x<ws}),t=>t.amount);
  const cats=SPEND.map(c=>({c,v:spent(c),n:spendTx().filter(t=>t.category===c).length})).filter(x=>x.v).sort((a,b)=>b.v-a.v);
  const merch={};spendTx().forEach(t=>{merch[t.name]=merch[t.name]||{v:0,n:0};merch[t.name].v+=t.amount;merch[t.name].n++});
  const topM=Object.entries(merch).sort((a,b)=>b[1].v-a[1].v).slice(0,6);
  let list=S.transactions.slice().sort((a,b)=>a.date<b.date?1:a.date>b.date?-1:0);
  if(actFilter!=='all')list=list.filter(t=>t.category===actFilter);
  if(actDay)list=list.filter(t=>D(t.date).getDate()===actDay);
  if(actQuery)list=list.filter(t=>t.name.toLowerCase().includes(actQuery.toLowerCase()));
  const groups={};list.forEach(t=>(groups[t.date]=groups[t.date]||[]).push(t));
  const sel=actDay||top,wkDelta=thisWk-lastWk;
  return `<div class="wash"></div>${head('Activity','',MONTHS[M]+' '+D(TODAY).getFullYear())}
  ${sampleRow()}
  <section class="hero in" style="animation-delay:.04s">
    <div class="hero-top"><span class="label">Spent so far</span>${pend?`<span class="chip amber">${fmt(pend)} pending</span>`:''}</div>
    ${money(tot)}
    <div class="caption">Everyday purchases only</div>
    <div class="bars-wrap"><div class="avg-line" style="bottom:${avg/mx*100}%"><span>avg ${fmt(avg,false)}/day</span></div>
    <div class="bars">${perDay.map((v,i)=>`<button data-act="day" data-day="${i+1}" class="${i+1===sel?'on':''}" aria-label="${mon[M]} ${i+1}"><i style="height:${Math.max(3,v/mx*100)}%;animation-delay:${i*25}ms"></i></button>`).join('')}</div></div>
    <div class="bars-axis"><span>${mon[M]} 1</span><span class="sel">${mon[M]} ${sel} · <b class="num">${fmt2(perDay[sel-1])}</b>${!actDay?' · highest':''}</span><span>Today</span></div>
    <div class="duo">
      <div><span>This week</span><b class="num">${fmt(thisWk,false)}</b><em class="${wkDelta>0?'neg':''}">${I(wkDelta>0?'up':'down')}${fmt(Math.abs(wkDelta),false)} vs last week</em></div>
      <div><span>Last week</span><b class="num">${fmt(lastWk,false)}</b><em>${mon[M]} ${Math.max(1,ws-7)}–${ws-1}</em></div>
    </div>
  </section>

  <div class="sec in" style="animation-delay:.08s"><h3>Where it went</h3><span class="count">${cats.length} categories</span></div>
  <section class="card split-card in" style="animation-delay:.1s">
    <div class="donut-wrap">${donut(cats.map(x=>({v:x.v,color:CATS[x.c].color})),132,16)}<div class="donut-mid"><b class="num">${cats[0]?Math.round(cats[0].v/tot*100):0}%</b><span>${cats[0]?CATS[cats[0].c].name.toLowerCase():''}</span></div></div>
    <div class="cat-list">${cats.map(x=>`<button class="${actFilter===x.c?'on':''}" data-act="filter" data-cat="${x.c}"><i style="background:${CATS[x.c].color}"></i><span>${CATS[x.c].name}<small>${x.n} purchase${x.n===1?'':'s'}</small></span><b class="num">${fmt(x.v,false)}</b></button>`).join('')}</div>
  </section>

  <div class="sec in" style="animation-delay:.12s"><h3>Top places</h3><span class="count">by amount</span></div>
  <div class="merch-rail in" style="animation-delay:.14s">${topM.map(([n,m],i)=>`<div class="merchant-card">${mark(n,'lg')}<b class="num">${fmt(m.v,false)}</b><span>${esc(n)}</span><small>${m.n} visit${m.n===1?'':'s'}</small>${i===0?'<em>Top</em>':''}</div>`).join('')}</div>

  <section class="band sheetband tail in" style="animation-delay:.16s">
    <div class="sec"><h3>Transactions</h3><button class="link" data-act="search">${showSearch?'Close':'Search'}</button></div>
    ${showSearch?`<label class="search" style="margin-top:0">${I('search')}<input id="q" placeholder="Search purchases" value="${esc(actQuery)}" autocomplete="off"></label>`:''}
    <div class="chips" style="padding-top:4px">${['all',...SPEND,'bills','income'].map(c=>`<button class="${actFilter===c?'on':''}" data-act="filter" data-cat="${c}">${c==='all'?'All':CATS[c].name}</button>`).join('')}</div>
    <div class="transaction-add-wrap"><button class="transaction-add" data-act="form" data-form="tx"><span aria-hidden="true">+</span> Add transaction</button></div>
    ${actDay||actQuery?`<div class="sample"><span>${actDay?'Showing '+mon[M]+' '+actDay:'Matching “'+esc(actQuery)+'”'}</span><button data-act="clear-act">Show all</button></div>`:''}
    ${Object.keys(groups).map(d=>`<div class="daylabel"><span>${rel(d)==='Today'||rel(d)==='Yesterday'?rel(d)+' · '+md(d):wkLong[D(d).getDay()]+', '+md(d)}</span><span class="num">${fmt2(sum(groups[d].filter(t=>t.type==='expense'),t=>t.amount))}</span></div><div class="list flat">${groups[d].map(txRow).join('')}</div>`).join('')||`<div class="empty">No purchases match.</div>`}
  </section>`;
};
function txRow(t){const inc=t.type==='income';return `<button class="row" data-act="tx" data-id="${t.id}">${mark(t.name)}<div class="main"><div class="t">${esc(t.name)}${t.status==='pending'?'<span class="pend">Pending</span>':''}</div><div class="s"><i class="cdot" style="background:${CATS[t.category]?.color||'#999'}"></i>${CATS[t.category]?.name||'Uncategorized'}${t.reviewed?'':' · <span style="color:var(--amber-ink)">Needs review</span>'}${t.note?' · '+esc(t.note):''}</div></div><div class="r num ${inc?'pos':''}">${inc?'+':'−'}${fmt2(t.amount)}</div></button>`}

/* ---------- budget ---------- */
let editCat=null;
pages.budget=()=>{
  const lim=budgetTotal(),sp=spent(),left=budgetLeft(),dl=monthDaysLeft(),d0=D(TODAY).getDate(),M=D(TODAY).getMonth(),dim=d0+dl-1;
  const daily=lim/dim,perDay=[...Array(dim)].map((_,i)=>i<d0?sum(spendTx().filter(t=>D(t.date).getDate()===i+1),t=>t.amount):null);
  const under=perDay.filter(v=>v!==null&&v<=daily).length,first=new Date(D(TODAY).getFullYear(),M,1).getDay();
  const merchants=c=>[...new Set(spendTx().filter(t=>t.category===c).map(t=>t.name))];
  return `<div class="wash"></div>${head('Budget','',MONTHS[M])}
  <section class="hero in" style="animation-delay:.04s">
    <div class="hero-top"><span class="label">Left to spend</span><span class="chip">${dl} days left</span></div>
    ${money(left)}
    <div class="caption">About <b class="num">${fmt(left/dl,false)}</b> a day from here</div>
    <div class="cal">${wk.map(w=>`<span class="cal-h">${w[0]}</span>`).join('')}${[...Array(first)].map(()=>'<span></span>').join('')}${perDay.map((v,i)=>{const cls=v===null?'future':i+1===d0?'today '+(v<=daily?'ok':'hi'):v<=daily?'ok':'hi';return `<span class="cal-d ${cls}" title="${mon[M]} ${i+1}">${i+1}</span>`}).join('')}</div>
    <div class="cal-key"><span><i class="ok"></i>Under ${fmt(daily,false)}</span><span><i class="hi"></i>Over</span><b>${under} of ${d0} days under</b></div>
  </section>
  <div class="sec in" style="animation-delay:.08s"><h3>Categories</h3><span class="count num">${fmt(sp,false)} of ${fmt(lim,false)}</span></div>
  <div class="list in" style="animation-delay:.1s">${SPEND.filter(categoryInUse).map(c=>{const l=S.budgets[c]||0,s=spent(c),p=l?s/l:0,col=CATS[c].color;return `<button class="row crow" data-act="limit" data-cat="${c}">
    <span class="category-mark" aria-hidden="true">${categoryIcon(c)}</span>
    <div class="main"><div class="crow-top"><span class="t">${esc(CATS[c].name)}</span><span class="r num ${p>1?'negc':''}">${l?(l-s>=0?fmt(l-s,false)+' left':fmt(s-l,false)+' over'):'Set limit'}</span></div>
    <div class="cbar"><i style="width:${Math.min(100,p*100)}%;background:${p>1?'var(--neg)':col}"></i></div>
    <div class="category-meta"><span class="num">${fmt(s,false)} of ${fmt(l,false)}</span><span>${merchants(c).length?esc(merchants(c).slice(0,2).join(' · ')):'No spending yet'}</span></div></div>${I('right','chev')}</button>`}).join('')}</div>
  <button class="add-category" data-act="form" data-form="category">+ Add category</button>
  <div class="sec in" style="animation-delay:.12s"><h3>Not counted here</h3></div>
  <div class="stats in" style="animation-delay:.14s">
    <button data-act="push" data-page="bills" style="text-align:left"><strong class="num">${fmt(billsDue(),false)}</strong><span>Bills ahead ›</span></button>
    <div><strong class="num">${fmt(pendingAmt(),false)}</strong><span>Pending</span></div>
    <div><strong class="num">${fmt(sum(S.bills.filter(b=>b.status==='paid'),b=>b.amount),false)}</strong><span>Bills paid</span></div>
  </div>
  <div style="height:20px"></div>`;
};
let limDraft=0;
const limitSheet=c=>{const s=spent(c),l=limDraft,p=l?s/l:0;
  return `<div class="budget-editor-head"><div><span>MONTHLY BUDGET</span><h2>${esc(CATS[c].name)}</h2></div><button class="x" data-act="close" aria-label="Close">${I('x')}</button></div><div class="sheet-body budget-editor-body">
  <div class="budget-editor-label">YOUR LIMIT</div><div class="stepper"><button data-act="lim-step" data-d="-25" aria-label="Minus $25">${I('minus')}</button><label class="step-amt"><span>$</span><input id="lim-in" aria-label="Exact monthly limit" inputmode="decimal" value="${l}"></label><button data-act="lim-step" data-d="25" aria-label="Plus $25">${I('plus')}</button></div>
  <p class="budget-editor-hint">Tap the amount to enter it exactly · adjust by $25</p><div class="budget-editor-summary"><span>Spent so far <b>${fmt(s,false)}</b></span><span>${l?(l-s>=0?'Left':'Over'):'Limit'} <b>${l?(l-s>=0?fmt(l-s,false):fmt(s-l,false)):'Not set'}</b></span></div><div class="cbar big"><i style="width:${Math.min(100,p*100)}%"></i></div>
  <div class="presets">${[150,250,400,500].map(v=>`<button class="${l===v?'on':''}" data-act="lim-set" data-v="${v}">$${v}</button>`).join('')}</div><div class="stack-btns"><button class="btn" data-act="lim-save" data-cat="${c}">Save limit</button></div></div>`};
function goalArt(g){
  const travel=g.icon==='plane', reserve=g.icon==='shield';
  return `<span class="goal-object ${travel?'travel-tag':reserve?'reserve-envelope':'savings-object'}" aria-hidden="true">${travel?`<span class="tag-hole"></span><span class="tag-type">TRAVEL</span>${I('plane')}<span class="tag-dots"></span>`:reserve?`<span class="envelope-fold"></span><span class="reserve-stamp">${I('shield')}</span>`:I(g.icon)}</span>`;
}
/* ---------- goals ---------- */
pages.goals=()=>{
  const saved=sum(S.goals,g=>g.saved),target=sum(S.goals,g=>g.target),debt=sum(S.debts,d=>d.balance),monthly=sum(S.goals,g=>g.monthly),dMonthly=sum(S.debts,d=>d.monthly);
  const topApr=S.debts.slice().sort((a,b)=>b.apr-a.apr)[0];
  const pay=S.debts.map(d=>({d,m:payoffMonths(d)})).sort((a,b)=>a.m-b.m),fin=pay.filter(x=>x.m!==Infinity),lastM=Math.max(...fin.map(x=>x.m),0);
  const R=92,C=2*Math.PI*R,arc=C*300/360;let off=0;
  const segs=S.goals.map((g,i)=>{const len=arc*g.saved/(target||1),o=off;off+=len;return `<circle cx="110" cy="110" r="${R}" class="ring-seg" stroke="${GOALTINT[i%5]}" stroke-dasharray="${Math.max(0,len-3)} ${C}" stroke-dashoffset="${-o}" style="animation-delay:${.2+i*.15}s"/>`}).join('');
  // next milestone (Rocket Money)
  let ms=null;S.goals.forEach(g=>{const p=g.saved/g.target,t=[.25,.5,.75,1].find(t=>t>p+1e-9);if(t&&g.monthly){const need=t*g.target-g.saved,dep=Math.ceil(need/g.monthly);if(!ms||dep<ms.dep)ms={g,t,need,dep,from:[0,.25,.5,.75][[.25,.5,.75,1].indexOf(t)]}}});
  const msP=ms?(ms.g.saved/ms.g.target-ms.from)/(ms.t-ms.from):0;
  return `<div class="wash"></div>${head('Goals','','Saving and paying down')}${sampleRow()}
  <section class="ringhero in" style="animation-delay:.04s">
    <div class="ringbox"><svg viewBox="0 0 220 220"><g transform="rotate(120 110 110)"><circle cx="110" cy="110" r="${R}" class="ring-track" stroke-dasharray="${arc} ${C}"/>${segs}</g></svg>
      <div class="ring-mid"><span>Saved</span>${money(saved,'md')}<em>${fmt(Math.max(0,target-saved),false)} to go · ${fmt(monthly,false)}/mo</em></div></div>
    ${ms?`<div class="milestone"><span class="ms-badge">${Math.round(ms.t*100)}%</span><div class="ms-main"><b>${ms.dep} deposit${ms.dep===1?'':'s'} to your next milestone</b><span>${fmt(ms.need,false)} more gets ${esc(ms.g.name)} to ${Math.round(ms.t*100)}%</span><div class="ms-bar"><i style="width:${msP*100}%"></i></div></div></div>`:''}
  </section>

  <div class="sec in" style="animation-delay:.08s"><h3>Saving</h3><span class="count num">${fmt2(saved)}</span></div>
  <div class="sched in" style="animation-delay:.1s">${S.goals.map(g=>({g,m:goalMonths(g)})).sort((a,b)=>a.m-b.m).map(({g,m},i)=>{const c=GOALTINT[S.goals.indexOf(g)%5],p=Math.min(1,g.saved/g.target);return `<button class="sitem" data-act="goal" data-id="${g.id}" style="--c:${c}"><div class="srail"><i class="gnode"></i></div><div class="sbody">
      <div class="shead"><span>${p>=1?'Reached':m===Infinity?'Set a monthly amount':'Reach by '+addMonths(m)}</span><em class="gtag">${p>=1?'Done':m===Infinity?'No date yet':m+' mo left'}</em></div>
      <div class="srow">${goalArt(g)}<div class="main"><div class="t">${esc(g.name)}<span class="num">${fmt(g.saved,false)}</span></div><div class="dbar2 g"><i style="width:${p*100}%"></i></div><div class="s"><span>${fmt(g.monthly,false)}/mo · goal ${fmt(g.target,false)}</span><span>${Math.round(p*100)}% saved</span></div></div></div>
    </div></button>`}).join('')}<div class="sitem add-payoff-inline"><div class="srail"><i></i></div><div class="sbody"><button class="add-payoff-link" data-act="form" data-form="goal">+ Add a goal</button></div></div></div>

  <div class="sec in" style="animation-delay:.12s"><h3>Paying down</h3><span class="count num">${fmt2(debt)}</span></div>
  ${fin.length&&fin.length===pay.length?`<div class="ynab in" style="animation-delay:.13s">You’ll be debt-free by <b>${addMonths(lastM)}</b> if you keep paying <b class="num">${fmt(dMonthly,false)}</b> a month.</div>`:''}
  <div class="sched in" style="animation-delay:.14s">${pay.map((x,i)=>{const d=x.d,p=1-d.balance/d.original,first=d===topApr;return `<button class="sitem" data-act="debt" data-id="${d.id}"><div class="srail"><i class="${i===0?'next':''}"></i></div><div class="sbody">
      <div class="shead"><span>${x.m===Infinity?'Payment too low':'Paid off '+addMonths(x.m)}</span>${first?'<em>Pay first · highest APR</em>':''}</div>
      <div class="srow"><span class="dic2">${I(d.icon)}</span><div class="main"><div class="t">${esc(d.name)}<span class="num">${fmt(d.balance,false)}</span></div><div class="dbar2"><i style="width:${p*100}%"></i></div><div class="s"><span>${d.apr}% APR · ${fmt(d.monthly,false)}/mo</span><span>${Math.round(p*100)}% paid</span></div></div></div>
    </div></button>`}).join('')}<div class="sitem add-payoff-inline"><div class="srail"><i></i></div><div class="sbody"><button class="add-payoff-link" data-act="form" data-form="debt">+ Add a payoff</button></div></div><div class="sitem end"><div class="srail"><i></i></div><div class="sbody"><div class="shead"><span>Debt-free</span></div></div></div></div>
  <div style="height:16px"></div>`;
};

/* ---------- ask ---------- */
pages.ask=()=>{
  const chat=S.chat,g=S.goals[0],variant=new URLSearchParams(location.search).get('idea')||'glance';
  const totalSpent=fmt(spent(),false),bills=fmt(billsDue(),false),goal=g?Math.round(g.saved/g.target*100)+'%':'—';
  const questions=['Could I spend $150 this weekend?','What bills are coming up?','Where could I cut back?'];
  const prompts=`<div class="ask-open-prompts">${questions.map(q=>`<button data-act="ask-q" data-q="${esc(q)}">${esc(q)}${I('right','chev')}</button>`).join('')}</div>`;
  const stats=`<div class="ask-open-stats"><button data-act="ask-q" data-q="How much have I spent?"><b>${totalSpent}</b><span>Spent this month</span></button><button data-act="ask-q" data-q="What bills are coming up?"><b>${bills}</b><span>Bills ahead</span></button><button data-act="ask-q" data-q="When will I hit my emergency fund?"><b>${goal}</b><span>${g?esc(g.name):'Goal progress'}</span></button></div>`;
  let content;
  if(variant==='glance')content=`<div class="ask-open-layout glance"><h1>What’s on<br>your mind?</h1><p class="ask-open-intro">Your money, a little clearer.</p><div class="ask-open-label">A LOOK AT YOUR MONEY</div>${stats}<div class="ask-open-label question-label">ASK ABOUT</div>${prompts}</div>`;
  else if(variant==='insight'){const top=SPEND.map(c=>[c,spent(c)]).sort((a,b)=>b[1]-a[1])[0];content=`<div class="ask-open-layout insight"><h1>What’s on<br>your mind?</h1><div class="ask-open-label insight-label">YOUR MONEY TODAY</div><div class="ask-insight-line"><span>01</span><p>${top&&top[1]>0?`${esc(CATS[top[0]].name)} is your largest spending category this month.`:'Your spending insights will appear here.'}</p></div><div class="ask-small-stats"><div><b>${totalSpent}</b><span>Spent this month</span></div><div><b>${bills}</b><span>Bills ahead</span></div></div><div class="ask-open-label question-label">PICK UP THE CONVERSATION</div>${prompts}</div>`}
  else content=`<div class="ask-open-layout focus"><h1>What’s on<br>your mind?</h1><div class="ask-open-label focus-label">YOUR MONEY, IN CONTEXT</div><div class="ask-focus-number">${totalSpent}<span>spent this month</span></div><div class="ask-focus-lines"><button data-act="ask-q" data-q="What bills are coming up?"><span>Bills ahead</span><b>${bills}</b>${I('right','chev')}</button><button data-act="ask-q" data-q="When will I hit my emergency fund?"><span>${g?esc(g.name):'Goal progress'}</span><b>${goal}</b>${I('right','chev')}</button></div><div class="ask-open-label question-label">SUGGESTED QUESTIONS</div>${prompts}</div>`;
  return `<div class="ask-top"><span class="ask-badge">${I('spark')}Ask about your money</span></div>${chat.length?`<div class="chat">${chat.map(m=>`<div class="msg ${m.me?'me':'bot'}">${esc(m.text)}${m.link?`<br><button data-act="${m.link[1]}" data-page="${m.link[2]||''}">${m.link[0]} ›</button>`:''}</div>`).join('')}</div><div style="text-align:center;margin-top:18px"><button class="ask-clear" data-act="clear-chat">New conversation</button></div>`:content}`;
};

let aff={amount:120,bills:true,budget:true,buffer:250};
pages.afford=(asSheet=false)=>`${asSheet?sheetHead('Afford it'):subhead('Afford it',`<button class="icon-btn" data-act="sheet-info" aria-label="How it works">${I('info')}</button>`)}
  <div class="afford-intro"><p>Before you buy</p><h1>Make room for it.</h1></div>
  <label class="big-input"><span>$</span><input id="aff-amt" aria-label="Purchase amount" inputmode="decimal" placeholder="0" value="${aff.amount||''}" style="width:${Math.max(1,String(aff.amount||'0').length)+.4}ch"></label>
  <div class="quick">${[25,50,120,300].map(v=>`<button class="${aff.amount===v?'on':''}" data-act="aff-quick" data-v="${v}" aria-pressed="${aff.amount===v}">$${v}</button>`).join('')}</div>
  <div id="verdict" aria-live="polite">${verdict()}</div>
  <div class="afford-protection"><div class="afford-section-title"><h2>Keep covered</h2><span>Included in this check</span></div>
    ${[['bills','Upcoming bills',fmt2(billsDue())+' across '+upcoming().length+' bills'],['budget','Remaining budget',fmt2(budgetLeft())+' left this month']].map(([k,t,d])=>`<button class="protection-row ${aff[k]?'selected':''}" data-act="aff-toggle" data-k="${k}" aria-pressed="${aff[k]}"><span class="selection-check">${I('check')}</span><span class="protection-copy"><b>${t}</b><small>${d}</small></span><span class="protection-status">${aff[k]?'Included':'Add'}</span></button>`).join('')}
    <label class="buffer-row"><span><b>Cash cushion</b><small>Leave yourself a little breathing room</small></span><span class="amount-in"><span>$</span><input id="aff-buf" aria-label="Cash cushion" inputmode="decimal" value="${aff.buffer}"></span></label>
  </div>
  <p class="fine">Based on ${fmt2(checking())} across ${S.accounts.filter(a=>a.kind==='checking').length} checking accounts. Future income and unrecorded charges aren’t included.</p>`;
function verdict(){const r=afford(aff.amount||0,aff),state=r.left<0?'no':r.left<300?'tight':'ok';
  const word={ok:['Yes, comfortably','chip'],tight:['Possible, but tight','chip amber'],no:['Not right now','chip neg']}[state];
  return `<section class="verdict ${state}"><div class="label"><span>Left after this purchase</span><span class="${word[1]}">${word[0]}</span></div>${money(r.left,'md')}
  <div class="ledger"><div><span>All checking accounts</span><b>${fmt2(r.bal)}</b></div>${r.pend?`<div><span>Pending charges</span><b>−${fmt2(r.pend)}</b></div>`:''}<div><span>This purchase</span><b>−${fmt2(aff.amount||0)}</b></div>${aff.bills?`<div><span>Upcoming bills</span><b>−${fmt2(r.bills)}</b></div>`:''}${aff.budget?`<div><span>Remaining budget</span><b>−${fmt2(r.bud)}</b></div>`:''}${r.buffer?`<div><span>Buffer</span><b>−${fmt2(r.buffer)}</b></div>`:''}</div></section>`}

let billView='upcoming';
pages.bills=(asSheet=false)=>{const up=upcoming(),paid=S.bills.filter(b=>b.status==='paid'),risen=S.bills.filter(b=>b.status==='upcoming'&&b.amount>b.previous);
  const list=billView==='upcoming'?up:paid;
  return `${asSheet?`<div class="grab"></div><div class="sheet-head bills-panel-head"><h2>Bills</h2><span><button class="icon-btn" data-act="form" data-form="bill" aria-label="Add bill">${I('plus')}</button><button class="x" data-act="close" aria-label="Close">${I('x')}</button></span></div>`:subhead('Bills',`<button class="icon-btn" data-act="form" data-form="bill" style="width:34px;height:34px" aria-label="Add bill">${I('plus')}</button>`)}
  <div class="bills-layout"><section class="hero bills-summary" style="margin-top:6px"><div class="hero-top"><span class="label">Still to pay this month</span><span class="chip amber">${up.length} upcoming</span></div>${money(billsDue())}<div class="caption">${fmt2(sum(paid,b=>b.amount))} already paid · not yet taken out of total cash</div></section>
  ${risen.map(b=>`<button class="insight warm bills-change" data-act="bill" data-id="${b.id}"><span class="ico">${I('up')}</span><div style="flex:1"><b>${esc(b.name)} is ${fmt(b.amount-b.previous)} higher</b><p>${fmt2(b.amount)} expected, ${fmt2(b.previous)} for the last ${b.history.length} months.</p></div>${I('right','chev')}</button>`).join('')}
  <div class="seg" style="margin-top:20px"><button class="${billView==='upcoming'?'on':''}" data-act="bill-view" data-v="upcoming">Upcoming</button><button class="${billView==='paid'?'on':''}" data-act="bill-view" data-v="paid">Paid</button></div>
  <div class="list bills-list" style="margin-top:14px">${list.map(b=>`<button class="row" data-act="bill" data-id="${b.id}">${mark(b.name,'sq')}<div class="main"><div class="t">${esc(b.name)}</div><div class="s">${b.status==='paid'?'Paid · '+md(b.due):rel(b.due)+(rel(b.due)!==md(b.due)?' · '+md(b.due):'')} · ${b.frequency}</div></div><div class="r num">${fmt2(b.amount)}</div>${I('right','chev')}</button>`).join('')||`<div class="empty">${billView==='paid'?'Nothing paid yet this month.':'No upcoming bills.'}</div>`}</div>
  <div class="bills-add-wrap"><button class="bills-add" data-act="form" data-form="bill">+ Add a bill</button></div>
  <p class="fine">Expected dates and amounts can change. Check the provider’s statement to confirm.</p></div>`};

/* ---------- sheets ---------- */
const sheets={};sheets.limit=(...a)=>limitSheet(...a);
const sheetHead=t=>`<div class="grab"></div><div class="sheet-head"><h2>${t}</h2><button class="x" data-act="close" aria-label="Close">${I('x')}</button></div>`;
sheets.account=id=>{const a=S.accounts.find(x=>x.id===id),w=Math.floor(a.balance),c=Math.round((a.balance-w)*100);
  return `${sheetHead(a.name)}<div class="sheet-body"><div class="acct ${a.skin}" style="width:100%;height:190px;margin:8px 0 18px"><div class="acct-top">${bankLogo(a)}<span class="type">${a.kind}</span></div><div class="acct-name">${esc(a.name)}</div><div class="acct-meta">${a.bank} •• ${a.mask}</div><div class="acct-bal num" style="font-size:32px">$${w.toLocaleString('en-US')}<span class="cents" style="font-size:18px;vertical-align:10px">.${String(c).padStart(2,'0')}</span></div></div>
  <div class="kv"><div><span>Bank</span><b>${a.bank}</b></div><div><span>Type</span><b style="text-transform:capitalize">${a.kind}</b></div><div><span>Account ending</span><b>${a.mask}</b></div><div><span>Share of total cash</span><b>${Math.round(a.balance/total()*100)}%</b></div><div><span>Counts toward Afford it</span><b>${a.kind==='checking'?'Yes':'No'}</b></div></div>
  <form data-form-submit="balance" data-id="${a.id}"><label class="field"><span>Update balance</span><div class="money-field"><span>$</span><input name="amount" inputmode="decimal" value="${a.balance.toFixed(2)}"></div></label><div class="stack-btns"><button class="btn">Save balance</button></div></form></div>`};
sheets.bill=id=>{const b=S.bills.find(x=>x.id===id);if(!b)return '';
  return `${sheetHead('')}<div class="sheet-body"><div class="detail-top">${mark(b.name,'lg')}<div class="t">${esc(b.name)}</div><div class="s">${b.status==='paid'?'Paid':'Due '+(days(TODAY,b.due)<=1?rel(b.due).toLowerCase()+' · '+md(b.due):days(TODAY,b.due)<7?wkLong[D(b.due).getDay()]+' · '+md(b.due):md(b.due))}</div>${money(b.amount,'md')}</div>
  <div class="kv"><div><span>Repeats</span><b>${b.frequency}</b></div><div><span>Last amount</span><b>${fmt2(b.previous)}</b></div><div><span>Change</span><b style="color:${b.amount>b.previous?'var(--neg)':'inherit'}">${b.amount===b.previous?'None':(b.amount>b.previous?'+':'−')+fmt2(Math.abs(b.amount-b.previous))}</b></div><div><span>Last 3 months</span><b>${b.history.map(h=>fmt(h,false)).join(' · ')}</b></div></div>
  <div class="stack-btns">${b.status==='upcoming'?`<button class="btn" data-act="mark-paid" data-id="${b.id}">${I('check')}Mark as paid</button>`:`<button class="btn ghost" data-act="unpay" data-id="${b.id}">Move back to upcoming</button>`}<button class="btn quiet" data-act="form" data-form="bill" data-id="${b.id}">Edit bill</button><button class="btn danger" data-act="delete-bill" data-id="${b.id}">Delete bill</button></div></div>`};
sheets.tx=id=>{const t=S.transactions.find(x=>x.id===id);if(!t)return '';const cats=t.type==='income'?['income']:t.type==='bill'?['bills']:SPEND;
  return `${sheetHead('')}<div class="sheet-body"><div class="detail-top">${mark(t.name,'lg')}<div class="t">${esc(t.name)}</div><div class="s">${wkLong[D(t.date).getDay()]}, ${md(t.date)} · ${t.status==='pending'?'Pending':'Posted'}</div>${money(t.type==='income'?t.amount:-t.amount,'md')}</div>
  <div class="field"><span>Category</span><div class="options">${cats.map(c=>`<button class="${t.category===c?'on':''}" data-act="set-cat" data-id="${t.id}" data-cat="${c}"><i style="background:${CATS[c].color}"></i>${esc(CATS[c].name)}</button>`).join('')}</div></div>
  <label class="field"><span>Note</span><textarea data-note="${t.id}" placeholder="Add a note for yourself">${esc(t.note||'')}</textarea></label>
  <div class="stack-btns"><button class="btn quiet" data-act="goto-activity" data-q="${esc(t.name)}">See all from ${esc(t.name)}</button>${t.id.startsWith('m-')?`<button class="btn danger" data-act="delete-tx" data-id="${t.id}">Delete transaction</button>`:''}</div></div>`};
let rvIdx=0,rvIds=[];
sheets.review=()=>{if(rvIdx>=rvIds.length)return `${sheetHead('Review')}<div class="sheet-body"><div class="done"><span class="mk lg">${I('check')}</span><b>All caught up</b><p>Your budget now reflects every reviewed purchase.</p></div><div class="stack-btns"><button class="btn" data-act="close">Done</button></div></div>`;
  const t=S.transactions.find(x=>x.id===rvIds[rvIdx]);
  return `${sheetHead('Review')}<div class="sheet-body"><div class="review-steps">${rvIds.map((_,i)=>`<i class="${i<=rvIdx?'on':''}"></i>`).join('')}</div>
  <div class="review-card">${mark(t.name,'lg')}<div style="font:600 17px var(--font);margin-top:12px">${esc(t.name)}</div><div style="font:500 13px var(--font);color:var(--muted);margin-top:3px">${wkLong[D(t.date).getDay()]}, ${md(t.date)}</div>${money(-t.amount,'md')}</div>
  <div class="field"><span>What was this?</span><div class="options">${SPEND.map(c=>`<button class="${t.category===c?'on':''}" data-act="rv-cat" data-cat="${c}"><i style="background:${CATS[c].color}"></i>${esc(CATS[c].name)}</button>`).join('')}</div></div>
  <div class="stack-btns"><button class="btn" data-act="rv-ok">Confirm ${CATS[t.category].name}</button><button class="btn quiet" data-act="rv-skip">Skip for now</button></div></div>`};
sheets.goal=id=>{const g=S.goals.find(x=>x.id===id);if(!g)return '';const m=goalMonths(g);
  return `${sheetHead('')}<div class="sheet-body"><div class="detail-top"><span class="mk lg" style="background:var(--accent-soft);color:var(--accent)">${I(g.icon)}</span><div class="t">${esc(g.name)}</div><div class="s">${g.saved>=g.target?'Goal reached':m===Infinity?'Set a monthly amount to see a date':'On track for '+addMonths(m)}</div>${money(g.saved,'md')}<div class="prog" style="width:100%;margin-top:16px"><i style="width:${Math.min(100,g.saved/g.target*100)}%"></i></div><div class="goal-foot" style="width:100%;margin-top:8px"><span>${Math.round(g.saved/g.target*100)}% saved</span><span>Target <b>${fmt(g.target,false)}</b></span></div></div>
  <form data-form-submit="progress" data-id="${g.id}"><label class="field goal-contribution"><span>Add money to this goal</span><div class="goal-contribution-entry"><div class="money-field"><span>$</span><input name="amount" inputmode="decimal" placeholder="${g.monthly}"></div><button class="goal-add" type="submit">Add <span aria-hidden="true">↗</span></button></div></label>
  <div class="kv" style="margin-top:16px"><div><span>Monthly contribution</span><b>${fmt(g.monthly,false)}</b></div><div><span>Still to save</span><b>${fmt2(Math.max(0,g.target-g.saved))}</b></div><div><span>Months to go</span><b>${m===Infinity?'—':m}</b></div></div>
  <div class="goal-manage"><button type="button" data-act="form" data-form="goal" data-id="${g.id}">Edit goal</button><button type="button" class="goal-delete" data-act="delete-goal" data-id="${g.id}">Delete goal</button></div></form></div>`};
sheets.debt=id=>{const d=S.debts.find(x=>x.id===id);if(!d)return '';const m=payoffMonths(d),extra={...d,monthly:d.monthly+50},m2=payoffMonths(extra),int=m===Infinity?0:m*d.monthly-d.balance,int2=m2===Infinity?0:m2*extra.monthly-d.balance;
  return `${sheetHead('')}<div class="sheet-body"><div class="detail-top"><span class="mk lg" style="background:var(--neg-soft);color:var(--neg)">${I(d.icon)}</span><div class="t">${esc(d.name)}</div><div class="s">${d.apr}% APR · ${fmt(d.monthly,false)} a month</div>${money(d.balance,'md')}<div class="prog" style="width:100%;margin-top:16px"><i style="width:${(1-d.balance/d.original)*100}%"></i></div><div class="goal-foot" style="width:100%;margin-top:8px"><span>${Math.round((1-d.balance/d.original)*100)}% paid down</span><span>Started at <b>${fmt(d.original,false)}</b></span></div></div>
  <div class="kv"><div><span>Paid off</span><b>${m===Infinity?'Payment too low':addMonths(m)}</b></div><div><span>Interest left to pay</span><b>${fmt(int,false)}</b></div></div>
  ${m!==Infinity&&m2!==Infinity?`<div class="insight" style="margin:12px 0 0;width:100%"><span class="ico">${I('trend')}</span><div><b>Add $50 a month</b><p>Paid off ${addMonths(m2)}, ${m-m2} month${m-m2===1?'':'s'} sooner, saving about ${fmt(int-int2,false)} in interest.</p></div></div>`:''}
  <form data-form-submit="payment" data-id="${d.id}"><label class="field"><span>Log a payment</span><div class="money-field"><span>$</span><input name="amount" inputmode="decimal" placeholder="${d.monthly}"></div></label><div class="stack-btns"><button class="btn">Log payment</button></div></form></div>`};
sheets.info=()=>`${sheetHead('How Afford it works')}<div class="sheet-body"><p style="font:500 15px/1.55 var(--font);color:var(--ink-2)">We start from what’s in your checking accounts, take out pending charges and the purchase, then set aside anything you ask us to leave room for. What’s left is what you’d still have to live on.</p><div class="kv" style="margin-top:16px"><div><span>Comfortable</span><b>$300 or more left</b></div><div><span>Tight</span><b>Under $300</b></div><div><span>Not right now</span><b>Below $0</b></div></div><div class="stack-btns"><button class="btn" data-act="close">Got it</button></div></div>`;
sheets.confirm=(msg,act,id,label)=>`${sheetHead(msg)}<div class="sheet-body"><p style="font:500 15px/1.5 var(--font);color:var(--muted)">This can’t be undone.</p><div class="stack-btns"><button class="btn" style="background:var(--neg);color:#fff" data-act="${act}" data-id="${id}">${label}</button><button class="btn quiet" data-act="close">Cancel</button></div></div>`;
sheets.form=(kind,id)=>{
  if(kind==='bill'){const b=S.bills.find(x=>x.id===id)||{name:'',amount:'',due:TODAY,frequency:'Monthly'};
    return `${sheetHead(id?'Edit bill':'New bill')}<form class="sheet-body" data-form-submit="bill" data-id="${id||''}"><label class="field"><span>Name</span><input name="name" value="${esc(b.name)}" placeholder="e.g. Phone"></label><label class="field"><span>Amount</span><div class="money-field"><span>$</span><input name="amount" inputmode="decimal" value="${b.amount}" placeholder="0.00"></div></label><label class="field"><span>Next due date</span><input name="due" type="date" value="${b.due}"></label><div class="field"><span>Repeats</span><div class="options" data-pick="frequency">${['Weekly','Every 2 weeks','Monthly','Yearly'].map(f=>`<button type="button" class="${b.frequency===f?'on':''}" data-v="${f}">${f}</button>`).join('')}</div><input type="hidden" name="frequency" value="${b.frequency}"></div><div class="stack-btns"><button class="btn">${id?'Save bill':'Add bill'}</button></div></form>`}
  if(kind==='goal'){const g=S.goals.find(x=>x.id===id)||{name:'',target:'',saved:0,monthly:'',icon:'shield'};
    return `${sheetHead(id?'Edit goal':'New goal')}<form class="sheet-body" data-form-submit="goal" data-id="${id||''}"><label class="field"><span>What are you saving for?</span><input name="name" value="${esc(g.name)}" placeholder="e.g. New laptop"></label><label class="field"><span>Target</span><div class="money-field"><span>$</span><input name="target" inputmode="decimal" value="${g.target}" placeholder="0"></div></label><label class="field"><span>Already saved</span><div class="money-field"><span>$</span><input name="saved" inputmode="decimal" value="${g.saved}"></div></label><label class="field"><span>Each month</span><div class="money-field"><span>$</span><input name="monthly" inputmode="decimal" value="${g.monthly}" placeholder="0"></div></label><div class="field"><span>Icon</span><div class="options" data-pick="icon">${['shield','plane','home','car','card'].map(n=>`<button type="button" class="${g.icon===n?'on':''}" data-v="${n}" aria-label="${n}" style="width:46px;justify-content:center">${I(n)}</button>`).join('')}</div><input type="hidden" name="icon" value="${g.icon}"></div><div class="stack-btns"><button class="btn">${id?'Save goal':'Create goal'}</button></div></form>`}
  if(kind==='category')return `${sheetHead('Add category')}<div class="sheet-body category-available"><p>Choose a category or create your own.</p><div class="category-available-options">${SPEND.filter(c=>!categoryInUse(c)).map(c=>`<button data-act="category-activate" data-cat="${c}">${categoryIcon(c)}<span>${esc(CATS[c].name)}</span><span>+</span></button>`).join('')}</div></div><form class="sheet-body" data-form-submit="category"><label class="field"><span>Category name</span><input name="name" maxlength="40" placeholder="e.g. Health" required></label><label class="field"><span>Monthly limit</span><div class="money-field"><span>$</span><input name="amount" inputmode="decimal" placeholder="0.00"></div></label><div class="stack-btns"><button class="btn">Add category</button></div></form>`;
  if(kind==='debt')return `${sheetHead('Add payoff')}<form class="sheet-body" data-form-submit="debt"><label class="field"><span>What are you paying down?</span><input name="name" placeholder="e.g. Student loan" required></label><label class="field"><span>Current balance</span><div class="money-field"><span>$</span><input name="balance" inputmode="decimal" placeholder="0.00" required></div></label><label class="field"><span>Interest rate (APR)</span><input name="apr" inputmode="decimal" placeholder="0" required></label><label class="field"><span>Monthly payment</span><div class="money-field"><span>$</span><input name="monthly" inputmode="decimal" placeholder="0.00" required></div></label><div class="stack-btns"><button class="btn">Add payoff</button></div></form>`;
  if(kind==='tx')return `${sheetHead('New transaction')}<form class="sheet-body" data-form-submit="tx"><label class="field"><span>Description</span><input name="name" placeholder="e.g. Coffee"></label><label class="field"><span>Amount</span><div class="money-field"><span>$</span><input name="amount" inputmode="decimal" placeholder="0.00"></div></label><label class="field"><span>Date</span><input name="date" type="date" value="${TODAY}" max="${TODAY}"></label><div class="field"><span>Category</span><div class="options" data-pick="category">${SPEND.map((c,i)=>`<button type="button" class="${i?'':'on'}" data-v="${c}"><i style="background:${CATS[c].color}"></i>${esc(CATS[c].name)}</button>`).join('')}</div><input type="hidden" name="category" value="groceries"></div><div class="stack-btns"><button class="btn">Add transaction</button></div></form>`;
};
sheets.accountOrder=()=>`${sheetHead('Account order')}<div class="sheet-body"><p class="account-order-intro">Choose the order your accounts appear on Home.</p><div class="account-order-list">${S.accounts.map((a,i)=>`<div class="account-order-row">${bankLogo(a)}<span class="account-order-name"><b>${esc(a.bank)}</b><small>${esc(a.name)} · •••• ${esc(a.mask)}</small></span><button data-act="account-move" data-index="${i}" data-direction="-1" aria-label="Move ${esc(a.name)} up" ${i===0?'disabled':''}>↑</button><button data-act="account-move" data-index="${i}" data-direction="1" aria-label="Move ${esc(a.name)} down" ${i===S.accounts.length-1?'disabled':''}>↓</button></div>`).join('')}</div><div class="stack-btns"><button class="btn" data-act="close">Done</button></div></div>`;
const settingsRow=(icon,title,detail,screen)=>`<button class="row" data-act="settings-screen" data-screen="${screen}"><span class="settings-symbol">${I(icon)}</span><span class="main"><span class="t">${title}</span>${detail?`<span class="s">${detail}</span>`:''}</span>${I('right','chev')}</button>`;
const settingsHead=(title)=>`<div class="subhead"><button class="back" data-act="settings-home">${I('left')}Settings</button><h2>${title}</h2><button class="back" data-act="close">Done</button></div>`;
sheets.settings=()=>`<div class="settings-screen-head"><h1>Settings</h1><button data-act="close" aria-label="Close settings">${I('x')}</button></div>
  <button class="settings-person" data-act="settings-screen" data-screen="profile"><span class="settings-person-mark">${esc((S.profile?.name||'P')[0].toUpperCase())}</span><span class="settings-person-copy"><strong>${esc(S.profile?.name||'Your profile')}</strong><small>${esc(S.profile?.email||'Personal details')}</small></span>${I('right','chev')}</button>
  <div class="settings-group"><div class="settings-group-label">YOUR ACCOUNT</div><div class="settings-rows">${settingsRow('bank','Connected accounts','Manage connections','connections')}${settingsRow('card','Membership','Plans and billing','membership')}${settingsRow('shield','Security','App lock and sign-in','security')}</div></div>
  <div class="settings-group"><div class="settings-group-label">PREFERENCES</div><div class="settings-rows">${settingsRow('sun','Appearance',S.theme==='system'?'Match system':S.theme==='dark'?'Dark':'Light','display')}${settingsRow('bills','Notifications','Choose your alerts','notifications')}</div></div>
  <div class="settings-group"><div class="settings-group-label">SUPPORT & PRIVACY</div><div class="settings-rows">${settingsRow('info','Help & support','','support')}${settingsRow('shield','Privacy & data','Your data and choices','legal')}${settingsRow('reset','Manage account','Export or delete your data','data')}</div></div><p class="settings-caption">Paevos</p>`;
sheets.preferences=screen=>{
  const head=settingsHead({profile:'Profile',connections:'Connections',membership:'Membership',display:'Appearance',security:'Security',notifications:'Notifications',support:'Support',legal:'Privacy & data',data:'Manage account'}[screen]||'Settings');
  if(screen==='profile')return head+`<form class="sheet-body" data-form-submit="profile"><label class="field"><span>Name</span><input name="name" autocomplete="name" value="${esc(S.profile?.name||'')}" placeholder="Your name"></label><label class="field"><span>Email</span><input name="email" type="email" autocomplete="email" value="${esc(S.profile?.email||'')}" placeholder="you@example.com"></label><div class="stack-btns"><button class="btn">Save details</button></div></form>`;
  if(screen==='display')return head+`<div class="sheet-body"><div class="preference-heading"><h1>Make it yours.</h1><p>Follows your device until you choose a look.</p></div><div class="appearance-picker" role="group" aria-label="Appearance">${[['system','Match system','phone'],['light','Light','sun'],['dark','Dark','moon']].map(([v,t,i])=>`<button class="appearance-choice ${S.theme===v?'selected':''}" data-act="theme" data-v="${v}" aria-pressed="${S.theme===v}">${I(i)}<b>${t}</b><span class="selection-check">${I('check')}</span></button>`).join('')}</div><div class="list preference-list"><button class="row" data-act="reduce" aria-pressed="${!!S.reduce}"><span class="main"><span class="t">Reduce motion</span><span class="s">Keep transitions quiet</span></span><span class="selection-check ${S.reduce?'checked':''}">${I('check')}</span></button></div></div>`;
  if(screen==='connections')return head+`<div class="sheet-body"><div class="preference-heading"><h1>Your connections.</h1><p>Manage the accounts you share with Paevos.</p></div><div class="settings-empty"><b>No accounts connected</b><span>Connect a bank to see your money together.</span></div><div class="stack-btns"><button class="btn" data-act="connection-info">Connect an account</button></div></div>`;
  if(screen==='membership')return head+`<div class="sheet-body membership-settings"><div class="preference-heading"><h1>Your membership.</h1><p>Plans and billing</p></div><div class="membership-setting-plan"><div><b>Base</b><strong>$5.99 <small>/ month</small></strong></div><p>Up to 3 bank connections · budgets, goals and Afford it</p><small>Or $49.99 / year</small></div><div class="membership-setting-plan"><div><b>Pro</b><strong>$9.99 <small>/ month</small></strong></div><p>More connections · debt planning, investments and longer history</p><small>Or $79.99 / year</small></div><div class="stack-btns"><button class="btn ghost" data-act="design-only">Manage subscription</button><button class="btn quiet" data-act="design-only">Restore purchases</button></div></div>`;
  if(screen==='security')return head+`<div class="sheet-body"><div class="preference-heading"><h1>Security.</h1><p>Control access to your account and the app on this device.</p></div><div class="settings-detail-rows"><button class="row" data-act="design-toggle" data-setting="face"><span class="main"><span class="t">Face ID</span><span class="s">Require Face ID to open Paevos</span></span><span class="mock-switch ${S.settingsFace?'on':''}"></span></button><button class="row" data-act="design-only"><span class="main"><span class="t">Sign-in methods</span><span class="s">Manage how you sign in</span></span>${I('right','chev')}</button><button class="row" data-act="design-only"><span class="main"><span class="t">Sign out</span></span>${I('right','chev')}</button></div></div>`;
  if(screen==='notifications')return head+`<div class="sheet-body"><div class="preference-heading"><h1>Notifications.</h1><p>Choose what you want to hear about.</p></div><div class="settings-detail-rows">${[['bills','Upcoming bills','Reminders before a bill is due'],['spending','Spending alerts','Updates when spending needs attention'],['goals','Goal progress','Milestones and progress on your goals']].map(([id,label,description])=>`<button class="row" data-act="design-toggle" data-setting="${id}"><span class="main"><span class="t">${label}</span><span class="s">${description}</span></span><span class="mock-switch ${S['settings_'+id]?'on':''}"></span></button>`).join('')}</div></div>`;
  if(screen==='support')return head+`<div class="sheet-body"><div class="preference-heading"><h1>How can we help?</h1><p>Find answers or get in touch.</p></div><div class="settings-detail-rows"><button class="row" data-act="design-only"><span class="main"><span class="t">Help center</span><span class="s">Answers to common questions</span></span>${I('right','chev')}</button><button class="row" data-act="design-only"><span class="main"><span class="t">Contact support</span><span class="s">Get help with your account</span></span>${I('right','chev')}</button><button class="row" data-act="design-only"><span class="main"><span class="t">Report a problem</span><span class="s">Tell us when something looks wrong</span></span>${I('right','chev')}</button></div></div>`;
  if(screen==='legal')return head+`<div class="sheet-body"><div class="preference-heading"><h1>Privacy & data.</h1><p>Review your choices and learn how your information is handled.</p></div><div class="settings-detail-rows"><button class="row" data-act="design-only"><span class="main"><span class="t">Privacy policy</span><span class="s">How information is collected and used</span></span>${I('right','chev')}</button><button class="row" data-act="design-only"><span class="main"><span class="t">Terms of service</span></span>${I('right','chev')}</button><button class="row" data-act="design-only"><span class="main"><span class="t">AI data sharing</span><span class="s">Review data used for Ask</span></span>${I('right','chev')}</button></div></div>`;
  if(screen==='data')return head+`<div class="sheet-body"><div class="preference-heading"><h1>Manage your account.</h1><p>Control your information and account.</p></div><div class="settings-detail-rows"><button class="row" data-act="design-only"><span class="main"><span class="t">Export your data</span><span class="s">Get a copy of your information</span></span>${I('right','chev')}</button><button class="row danger-text" data-act="design-only"><span class="main"><span class="t">Delete account</span><span class="s">Review what happens before deleting</span></span>${I('right','chev')}</button></div></div>`;
  return head;
};

/* ---------- ask ---------- */
function answer(q){const l=q.toLowerCase(),num=q.replace(/,/g,'').match(/\$?\b(\d+(?:\.\d{1,2})?)\b/),amt=num?Number(num[1]):null;
  if(/afford|spend \$|could i spend|buy/.test(l)&&amt){const r=afford(amt,{bills:true,budget:true,buffer:0});return {text:r.left>=300?`Yes. After ${fmt(amt)}, your upcoming bills and the rest of this month’s budget, you’d still have ${fmt2(r.left)} in checking.`:r.left>=0?`It’s possible but tight. After ${fmt(amt)}, bills and your remaining budget you’d have ${fmt2(r.left)} left in checking.`:`Not right now. ${fmt(amt)} would leave you ${fmt2(-r.left)} short once bills and your budget are set aside.`,link:['Open Afford it','push','afford'],amt}}
  if(/cut|save more|spend less|where/.test(l)){const top=SPEND.map(c=>[c,spent(c)]).sort((a,b)=>b[1]-a[1]),big=spendTx().sort((a,b)=>b.amount-a.amount)[0];return {text:`${CATS[top[0][0]].name} is your biggest category at ${fmt2(top[0][1])} this month, then ${CATS[top[1][0]].name.toLowerCase()} at ${fmt2(top[1][1])}. Your largest single purchase was ${big.name} (${fmt2(big.amount)}).`,link:['See activity','goto','activity']}}
  if(/bill|due|coming up/.test(l)){const u=upcoming();return {text:u.length?`${u.length} bills are coming up, ${fmt2(billsDue())} in total. ${u[0].name} (${fmt2(u[0].amount)}) is due ${rel(u[0].due).toLowerCase()}.${u.some(b=>b.amount>b.previous)?' Internet is a little higher than usual.':''}`:'You have no upcoming bills recorded.',link:['View bills','push','bills']}}
  if(/goal|emergency|save|trip/.test(l)){const g=S.goals.find(x=>l.includes(x.name.toLowerCase().split(' ')[0]))||S.goals[0];if(!g)return {text:'You don’t have any savings goals yet.'};const m=goalMonths(g);return {text:m===Infinity?`${g.name} is at ${fmt(g.saved,false)} of ${fmt(g.target,false)}. Set a monthly amount to see an estimated date.`:`${g.name} is at ${fmt(g.saved,false)} of ${fmt(g.target,false)}. ${m===0?'You’ve reached your goal.':`Putting in ${fmt(g.monthly,false)} a month, you’d get there around ${addMonths(m)}.`}`,link:['Open goals','goto','goals']}}
  if(/debt|card|loan|pay off|apr/.test(l)){const d=S.debts.slice().sort((a,b)=>b.apr-a.apr)[0];return {text:`Your ${d.name.toLowerCase()} has the highest rate at ${d.apr}%. Any extra you can put there saves the most interest.`,link:['See payoff plan','goto','goals']}}
  if(/spent|spend|how much/.test(l))return {text:`You’ve spent ${fmt2(spent())} on everyday purchases this month, plus ${fmt2(pendingAmt())} pending.`,link:['See activity','goto','activity']};
  return {text:'I can help with spending, bills, goals, debt, or whether you can afford something. Try “Could I spend $80 on shoes?”'}}
function ask(q){if(!q.trim())return;S.chat.push({me:1,text:q});const a=answer(q);S.chat.push({text:a.text,link:a.link});if(a.amt)aff.amount=a.amt;save();render(false);const pg=$('#base');setTimeout(()=>pg.scrollTo({top:pg.scrollHeight,behavior:'smooth'}),30)}

/* ---------- shell ---------- */
const phone=$('#phone'),stackEl=$('#stack');
let tab='home',pushed=[],sheetFn=null;
function theme(){const dark=S.theme==='dark'||(S.theme==='system'&&matchMedia('(prefers-color-scheme: dark)').matches);phone.dataset.theme=dark?'dark':'light';document.body.classList.toggle('dark-page',dark);phone.classList.toggle('reduce',!!S.reduce)}
matchMedia('(prefers-color-scheme: dark)').addEventListener('change',theme);
function render(anim=true){
  theme();
  const base=$('#base'),top=base.scrollTop;
  base.className='page'+(tab==='ask'?' ask-page'+(S.chat.length?' chatting':''):'')+(pushed.length?' under':'')+(anim?' anim tabfade':'');
  base.innerHTML=pages[tab]();if(tab==='home')setupHomeChart(base);if(!anim)base.scrollTop=top;
  pushed.forEach(p=>{const el=p.el,t=el.scrollTop;el.innerHTML=pages[p.name]();el.scrollTop=t});
  document.querySelectorAll('.tab').forEach(b=>b.classList.toggle('on',b.dataset.tab===tab));
  $('.askbtn').classList.toggle('on',tab==='ask');
  phone.classList.toggle('hide-nav',pushed.length>0);
  const nf=$('.navfade');nf.className='navfade'+(pushed.length?'':({activity:' surf'}[tab]||''));nf.style.display=tab==='ask'&&!pushed.length?'none':'';
  $('#composer').style.display=tab==='ask'&&!pushed.length?'flex':'none';$('#composer').classList.add('ask-mode');$('#composer input').placeholder='Ask about your money';
  if(sheetFn)$('#sheet').innerHTML=sheetFn();
  bind();
}
function bind(){
  const gr=$('[data-grail]');if(gr)gr.onscroll=()=>{const i=Math.round(gr.scrollLeft/286);document.querySelectorAll('[data-gdots] i').forEach((d,k)=>d.classList.toggle('on',k===i))};
  const rail=$('[data-rail]');if(rail)rail.onscroll=()=>{const i=Math.round(rail.scrollLeft/((rail.querySelector('.pcard')?.getBoundingClientRect().width||268)+12));document.querySelectorAll('[data-dots] i').forEach((d,k)=>d.classList.toggle('on',k===i))};
  document.querySelectorAll('[data-budget]').forEach(inp=>inp.onchange=()=>{const v=parseFloat(inp.value);if(isNaN(v)||v<0){inp.value=S.budgets[inp.dataset.budget];return}S.budgets[inp.dataset.budget]=Math.round(v*100)/100;save();render(false);toast(CATS[inp.dataset.budget].name+' limit saved')});
  const q=$('#q');if(q){q.oninput=()=>{actQuery=q.value;const pos=q.selectionStart;render(false);const n=$('#q');n.focus();n.setSelectionRange(pos,pos)}}
  const am=$('#aff-amt');if(am)am.oninput=()=>{const v=parseFloat(am.value.replace(/[^0-9.]/g,''));aff.amount=isNaN(v)?0:Math.min(v,1e7);am.style.width=(Math.max(1,am.value.length)+.4)+'ch';phone.querySelectorAll('[data-act=aff-quick]').forEach(b=>{const selected=Number(b.dataset.v)===aff.amount;b.classList.toggle('on',selected);b.setAttribute('aria-pressed',selected)});$('#verdict').innerHTML=verdict()};
  const li=$('#lim-in');if(li)li.onchange=()=>{const v=parseFloat(li.value.replace(/[^0-9.]/g,''));limDraft=isNaN(v)?0:Math.round(v);render(false)};
  const bf=$('#aff-buf');if(bf)bf.oninput=()=>{const v=parseFloat(bf.value);aff.buffer=isNaN(v)?0:Math.max(0,v);$('#verdict').innerHTML=verdict()};
}
function push(name){const el=document.createElement('div');el.className='page sub push-in';el.innerHTML=pages[name]();stackEl.appendChild(el);pushed.push({name,el});render(false);el.scrollTop=0}
function back(){const p=pushed.pop();if(!p)return;p.el.classList.add('pop-out');setTimeout(()=>p.el.remove(),S.reduce?0:360);render(false)}
function setupHomeChart(base){
  const chart=base.querySelector('.interactive-chart');if(!chart)return;
  const series=balanceSeries(),min=Math.min(...series),max=Math.max(...series),count=series.length,svg=chart.querySelector('svg'),marker=chart.querySelector('.chart-marker'),guide=chart.querySelector('.chart-guide'),readout=chart.querySelector('.chart-readout');let index=count-1;
  function select(i){index=Math.max(0,Math.min(count-1,i));const x=index/(count-1)*366,y=10+(1-(series[index]-min)/((max-min)||1))*76;marker.setAttribute('cx',x);marker.setAttribute('cy',y);guide.setAttribute('x1',x);guide.setAttribute('x2',x);const date=index===0?'Before '+mon[D(TODAY).getMonth()]+' 1':mon[D(TODAY).getMonth()]+' '+index;readout.textContent=date+' · '+fmt2(series[index]);chart.classList.add('inspecting');chart.setAttribute('aria-valuenow',index);chart.setAttribute('aria-valuetext',date+', '+fmt2(series[index])+'.');}
  function point(e){const rect=svg.getBoundingClientRect();select(Math.round(Math.max(0,Math.min(1,(e.clientX-rect.left)/rect.width))*(count-1)*390/366))}
  chart.addEventListener('pointerdown',e=>{chart.setPointerCapture(e.pointerId);point(e)});chart.addEventListener('pointermove',e=>{if(e.buttons)point(e)});chart.addEventListener('keydown',e=>{if(e.key==='ArrowLeft'||e.key==='ArrowRight'){e.preventDefault();select(index+(e.key==='ArrowLeft'?-1:1))}else if(e.key==='Home'){e.preventDefault();select(0)}else if(e.key==='End'){e.preventDefault();select(count-1)}else if(e.key==='Escape')chart.classList.remove('inspecting')});
}
function goto(t,opts={}){closeSheet();pushed.forEach(p=>p.el.remove());pushed=[];tab=t;if(opts.cat){actFilter=opts.cat;actDay=null}if(opts.q){actQuery=opts.q;showSearch=true;actFilter='all'}render(true);$('#base').scrollTop=0}
function openSheet(fn,full){if(window._detailMode)full=true;sheetFn=fn;phone.style.setProperty('--status-fade',full?1:0);const s=$('#sheet');s.className='sheet'+(full?' full':'')+(window._detailMode?' detail-page '+window._detailMode:'')+(window._budgetEditor?' budget-editor':'')+(window._affordSheet?' afford-sheet':'')+(window._billsSheet?' bills-sheet':'');window._budgetEditor=false;window._affordSheet=false;window._billsSheet=false;window._detailMode=null;s.innerHTML=fn();s.scrollTop=0;requestAnimationFrame(()=>{s.classList.add('on');$('#scrim').classList.add('on')})}
function closeSheet(){sheetFn=null;phone.style.setProperty('--status-fade',1);$('#sheet').classList.remove('on');$('#scrim').classList.remove('on')}
let tt;function toast(msg,undo){const t=$('#toast');t.innerHTML=esc(msg)+(undo?'<button data-act="undo">Undo</button>':'');t.classList.add('on');t._undo=undo;clearTimeout(tt);tt=setTimeout(()=>t.classList.remove('on'),2600)}

phone.addEventListener('click',e=>{
  const pickBtn=e.target.closest('[data-pick] button');if(pickBtn){const g=pickBtn.parentElement;g.querySelectorAll('button').forEach(b=>b.classList.toggle('on',b===pickBtn));g.parentElement.querySelector(`input[name="${g.dataset.pick}"]`).value=pickBtn.dataset.v;return}
  const el=e.target.closest('[data-act],[data-tab]');if(!el)return;
  if(el.dataset.tab){goto(el.dataset.tab);return}
  const a=el.dataset.act,id=el.dataset.id;
  ({
    settings:()=>openSheet(sheets.settings,true),
    'settings-home':()=>openSheet(sheets.settings,true),
    'settings-screen':()=>openSheet(()=>sheets.preferences(el.dataset.screen),true),
    'connection-info':()=>toast('Connection is not available yet'),
    'design-only':()=>toast('This action is not available yet'),
    'design-toggle':()=>{const k=el.dataset.setting==='face'?'settingsFace':'settings_'+el.dataset.setting;S[k]=!S[k];save();render(false)},
    'preview-membership':()=>toast('No active subscription in this preview'),
    'export-data':()=>{const url=URL.createObjectURL(new Blob([JSON.stringify(S,null,2)],{type:'application/json'}));const a=document.createElement('a');a.href=url;a.download='paevos-data.json';a.click();setTimeout(()=>URL.revokeObjectURL(url),1000)},
    'delete-local':()=>openSheet(()=>sheets.confirm('Delete account data?','delete-local-ok','','Delete from this device')),
    'delete-local-ok':()=>{const theme=S.theme;S=seed();Object.assign(S,{theme,profile:{name:'',email:''},accounts:[],transactions:[],goals:[],debts:[],bills:[],budgets:{},chat:[]});save();closeSheet();goto('home');toast('Your data was deleted from this device')},
    push:()=>{closeSheet();if(el.dataset.page==='afford'){window._affordSheet=true;openSheet(()=>pages.afford(true));render(false)}else if(el.dataset.page==='bills'){window._billsSheet=true;openSheet(()=>pages.bills(true));render(false)}else push(el.dataset.page)},
    goto:()=>goto(el.dataset.page),
    back,close:closeSheet,
    'account-order':()=>openSheet(sheets.accountOrder),
    'account-move':()=>{const i=Number(el.dataset.index),j=i+Number(el.dataset.direction);if(j<0||j>=S.accounts.length)return;[S.accounts[i],S.accounts[j]]=[S.accounts[j],S.accounts[i]];save();render(false)},
    account:()=>{window._detailMode=new URLSearchParams(location.search).get('detail')||'slide';openSheet(()=>sheets.account(id),true)},
    bill:()=>openSheet(()=>sheets.bill(id)),
    tx:()=>openSheet(()=>sheets.tx(id)),
    goal:()=>openSheet(()=>sheets.goal(id)),
    debt:()=>openSheet(()=>sheets.debt(id)),
    'sheet-info':()=>openSheet(sheets.info),
    form:()=>openSheet(()=>sheets.form(el.dataset.form,id)),
    review:()=>{rvIds=toReview().map(t=>t.id);rvIdx=0;openSheet(sheets.review)},
    'rv-cat':()=>{const t=S.transactions.find(x=>x.id===rvIds[rvIdx]);t.category=el.dataset.cat;save();render(false)},
    'rv-ok':()=>{const t=S.transactions.find(x=>x.id===rvIds[rvIdx]);t.reviewed=true;rvIdx++;save();render(false)},
    'rv-skip':()=>{rvIdx++;render(false)},
    'set-cat':()=>{const t=S.transactions.find(x=>x.id===id);t.category=el.dataset.cat;t.reviewed=true;save();render(false);toast('Moved to '+CATS[t.category].name)},
    'mark-paid':()=>{const b=S.bills.find(x=>x.id===id);b.status='paid';save();closeSheet();render(false);toast(b.name+' marked paid',()=>{b.status='upcoming';save();render(false)})},
    unpay:()=>{const b=S.bills.find(x=>x.id===id);b.status='upcoming';save();closeSheet();render(false)},
    'delete-bill':()=>openSheet(()=>sheets.confirm('Delete this bill?','delete-bill-ok',id,'Delete bill')),
    'delete-bill-ok':()=>{S.bills=S.bills.filter(b=>b.id!==id);save();closeSheet();render(false);toast('Bill deleted')},
    'delete-goal':()=>openSheet(()=>sheets.confirm('Delete this goal?','delete-goal-ok',id,'Delete goal')),
    'delete-goal-ok':()=>{S.goals=S.goals.filter(g=>g.id!==id);save();closeSheet();render(false);toast('Goal deleted')},
    'delete-tx':()=>{S.transactions=S.transactions.filter(t=>t.id!==id);save();closeSheet();render(false);toast('Transaction deleted')},
    'bill-view':()=>{billView=el.dataset.v;render(false)},
    filter:()=>{actFilter=actFilter===el.dataset.cat&&el.dataset.cat!=='all'?'all':el.dataset.cat;render(false)},
    day:()=>{const d=+el.dataset.day;actDay=d&&actDay!==d?d:null;render(false)},
    'category-activate':()=>{const c=el.dataset.cat;S.enabledCategories=S.enabledCategories||[];if(!S.enabledCategories.includes(c))S.enabledCategories.push(c);save();limDraft=S.budgets[c]||0;window._budgetEditor=true;openSheet(()=>sheets.limit(c))},
    limit:()=>{const c=el.dataset.cat;limDraft=S.budgets[c]||0;window._budgetEditor=true;openSheet(()=>sheets.limit(c))},
    'lim-step':()=>{limDraft=Math.max(0,limDraft+ +el.dataset.d);render(false)},
    'lim-set':()=>{limDraft=+el.dataset.v;render(false)},
    'lim-save':()=>{const typed=parseFloat(($('#lim-in')?.value||'').replace(/[^0-9.]/g,''));if(Number.isFinite(typed))limDraft=Math.max(0,Math.round(typed));const c=el.dataset.cat;S.budgets[c]=limDraft;save();closeSheet();render(false);toast(CATS[c].name+' limit set to '+fmt(limDraft,false))},
    'clear-act':()=>{actDay=null;actQuery='';showSearch=false;render(false)},
    search:()=>{showSearch=!showSearch;if(!showSearch)actQuery='';render(false);if(showSearch)$('#q')?.focus()},
    'goto-activity':()=>goto('activity',{cat:el.dataset.cat,q:el.dataset.q}),
    'aff-quick':()=>{aff.amount=+el.dataset.v;render(false)},
    'aff-toggle':()=>{aff[el.dataset.k]=!aff[el.dataset.k];render(false)},
    'ask-q':()=>ask(el.dataset.q),
    'clear-chat':()=>{S.chat=[];save();render(false)},
    theme:()=>{S.theme=el.dataset.v;save();render(false)},
    reduce:()=>{S.reduce=!S.reduce;save();render(false)},
    'set-go':()=>{const how=el.dataset.how,p=el.dataset.page;closeSheet();if(how==='push')push(p);else goto(p)},
    reset:()=>openSheet(()=>sheets.confirm('Reset the demo?','reset-ok','','Reset demo')),
    'reset-ok':()=>{const th=S.theme;S=seed();S.theme=th;save();closeSheet();goto('home');toast('Data restored')},
    undo:()=>{const t=$('#toast');t._undo&&t._undo();t.classList.remove('on')}
  }[a]||(()=>{}))();
});
phone.addEventListener('input',e=>{const n=e.target.dataset.note;if(n){const t=S.transactions.find(x=>x.id===n);t.note=e.target.value;save()}});
phone.addEventListener('focusout',e=>{if(e.target.dataset.note)render(false)});
phone.addEventListener('submit',e=>{e.preventDefault();const f=e.target,k=f.dataset.formSubmit,id=f.dataset.id,fd=new FormData(f);
  const num=n=>{const raw=String(fd.get(n)||'').trim().replace(/[$,\s]/g,'');if(!/^(?:\d+\.?\d*|\.\d+)$/.test(raw))return null;const v=Number(raw);return Number.isFinite(v)?Math.round(v*100)/100:null};
  const err=(name,msg)=>{f.querySelectorAll('.err').forEach(x=>x.remove());const inp=f.querySelector(`[name="${name}"]`);(inp.closest('.field')||inp.parentElement).insertAdjacentHTML('beforeend',`<span class="err">${msg}</span>`);inp.focus()};
  if(k==='profile'){S.profile={name:String(fd.get('name')||'').trim(),email:String(fd.get('email')||'').trim()};save();openSheet(sheets.settings,true);toast('Details saved');return}
  if(k==='balance'){const v=num('amount');if(v===null)return err('amount','Enter a balance.');S.accounts.find(a=>a.id===id).balance=v;toast('Balance updated')}
  if(k==='progress'){const v=num('amount');if(!v)return err('amount','Enter an amount above $0.');S.goals.find(g=>g.id===id).saved+=v;toast(fmt(v)+' added')}
  if(k==='payment'){const v=num('amount');if(!v)return err('amount','Enter an amount above $0.');const d=S.debts.find(x=>x.id===id);d.balance=Math.max(0,d.balance-v);toast('Payment logged')}
  if(k==='bill'){const name=String(fd.get('name')).trim(),v=num('amount'),due=String(fd.get('due'));if(!name)return err('name','Give the bill a name.');if(!v)return err('amount','Enter an amount above $0.');if(!due)return err('due','Pick a due date.');
    const ex=S.bills.find(b=>b.id===id);if(ex)Object.assign(ex,{name,amount:v,due,frequency:fd.get('frequency')});else S.bills.push({id:'b'+Date.now().toString(36),name,amount:v,previous:v,due,frequency:fd.get('frequency'),status:'upcoming',history:[]});toast(ex?'Bill saved':'Bill added')}
  if(k==='goal'){const name=String(fd.get('name')).trim(),t=num('target'),s=String(fd.get('saved')||'').trim()?num('saved'):0,m=String(fd.get('monthly')||'').trim()?num('monthly'):0;if(!name)return err('name','Name your goal.');if(!t)return err('target','Enter a target above $0.');if(s===null)return err('saved','Enter a valid amount.');if(m===null)return err('monthly','Enter a valid amount.');
    const ex=S.goals.find(g=>g.id===id);const o={name,target:t,saved:s,monthly:m,icon:fd.get('icon')};if(ex)Object.assign(ex,o);else S.goals.push({id:'g'+Date.now().toString(36),...o});toast(ex?'Goal saved':'Goal created')}
  if(k==='category'){const name=String(fd.get('name')||'').trim(),amount=num('amount');if(!name)return err('name','Enter a category name.');if(String(fd.get('amount')||'').trim()&&amount===null)return err('amount','Enter a valid amount.');if(Object.values(CATS).some(c=>c.name.toLowerCase()===name.toLowerCase()))return err('name','That category already exists.');const cid='custom-'+Date.now().toString(36);S.customCategories=S.customCategories||[];S.customCategories.push({id:cid,name});CATS[cid]={name,color:'#a1b7aa'};SPEND.push(cid);S.budgets[cid]=amount===null?0:amount;toast('Category added')}
  if(k==='debt'){const name=String(fd.get('name')||'').trim(),balance=num('balance'),apr=num('apr'),monthly=num('monthly');if(!name)return err('name','Name your payoff.');if(!balance)return err('balance','Enter a balance above $0.');if(apr===null)return err('apr','Enter your interest rate, or 0.');if(!monthly)return err('monthly','Enter a monthly payment above $0.');S.debts.push({id:'d'+Date.now().toString(36),name,balance,original:balance,apr,monthly,icon:'card'});toast('Payoff added')}
  if(k==='tx'){const name=String(fd.get('name')).trim(),v=num('amount'),date=String(fd.get('date'));if(!name)return err('name','Add a description.');if(!v)return err('amount','Enter an amount above $0.');if(!date||date>TODAY)return err('date','Choose a date up to today.');
    S.transactions.push({id:'m-'+Date.now().toString(36),name,amount:v,category:fd.get('category'),date,status:'posted',type:'expense',note:'',reviewed:true});toast('Transaction added')}
  save();closeSheet();render(false)});
$('#scrim').onclick=closeSheet;
$('#composer').addEventListener('submit',e=>{e.preventDefault();const i=$('#composer input');ask(i.value);i.value=''});
document.querySelectorAll('[data-ext]').forEach(b=>b.onclick=()=>{const v=b.dataset.ext;if(v==='theme'){const cur=phone.dataset.theme;S.theme=cur==='dark'?'light':'dark';save();render(false)}if(v==='reset'){localStorage.removeItem(KEY);location.reload()}if(v==='replay'){goto(tab)}if(v==='lightpal'){const nx=phone.dataset.lightpal==='mono'?'green':'mono';phone.dataset.lightpal=nx;b.textContent=nx==='mono'?'Light: no green':'Light: green';if(phone.dataset.theme!=='light'){S.theme='light';save();render(false)}}if(v==='darkpal'){const order=['mono','accent'],lab={mono:'Dark: black & white',accent:'Dark: touch of green',green:'Dark: full green'},nx=order[(order.indexOf(phone.dataset.darkpal)+1)%3];phone.dataset.darkpal=nx;b.textContent=lab[nx];if(phone.dataset.theme!=='dark'){S.theme='dark';save();render(false)}}});
const qp=new URLSearchParams(location.search);if(qp.get('theme'))S.theme=qp.get('theme');phone.dataset.darkpal=qp.get('dark')==='accent'?'accent':'mono';phone.dataset.lightpal=qp.get('light')||'mono';phone.dataset.direction=qp.get('direction')||'forest';document.querySelectorAll('.direction-list a').forEach(a=>{if(new URL(a.href).searchParams.get('direction')===phone.dataset.direction)a.classList.add('selected')});if(qp.has('embed'))document.body.classList.add('embed');if(qp.get('tab'))tab=qp.get('tab');
render(true);
if(qp.get('push'))push(qp.get('push'));
window.PaevosMint={goto,push,openSheet:(n,id)=>openSheet(()=>sheets[n](id),n==='settings'),review:()=>{rvIds=toReview().map(t=>t.id);rvIdx=0;openSheet(sheets.review)},reset:()=>{localStorage.removeItem(KEY)}};
})();
