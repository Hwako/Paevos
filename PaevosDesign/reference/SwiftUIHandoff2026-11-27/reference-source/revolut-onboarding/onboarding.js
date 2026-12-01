/* Paevos onboarding preview — standalone. No app code, no real sign-in, no notifications are registered. */
(function(){
'use strict';

/* ---------- icons ---------- */
const I={
  back:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M19 12H5"/><path d="M12 19l-7-7 7-7"/></svg>',
  close:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"><path d="M18 6L6 18M6 6l12 12"/></svg>',
  chev:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg>',
  check:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"><path d="M5 12.5l4.5 4.5L19 7.5"/></svg>',
  del:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M21 6H9l-6 6 6 6h12a1 1 0 0 0 1-1V7a1 1 0 0 0-1-1z"/><path d="M18 9l-6 6M12 9l6 6"/></svg>',
  eye:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/></svg>',
  target:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="5"/><circle cx="12" cy="12" r="1.5" fill="currentColor"/></svg>',
  card:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="2.5" y="5" width="19" height="14" rx="3"/><path d="M2.5 10h19"/></svg>',
  wave:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M3 15c3-6 6-6 9 0s6 6 9 0"/><path d="M3 9c3-6 6-6 9 0s6 6 9 0" opacity=".4"/></svg>',
  trend:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 17l6-6 4 4 8-8"/><path d="M15 7h6v6"/></svg>',
  bell:'<svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 2a7 7 0 0 0-7 7v3.6L3.4 16a1 1 0 0 0 .8 1.6h15.6a1 1 0 0 0 .8-1.6L19 12.6V9a7 7 0 0 0-7-7zm0 20a3 3 0 0 0 3-3H9a3 3 0 0 0 3 3z"/></svg>',
  face:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="M4 8V6a2 2 0 0 1 2-2h2M16 4h2a2 2 0 0 1 2 2v2M4 16v2a2 2 0 0 0 2 2h2M16 20h2a2 2 0 0 0 2-2v-2"/><path d="M9 9.5v1M15 9.5v1M12 9.5v3.5h-1"/><path d="M9 15.5c1.5 1.3 4.5 1.3 6 0"/></svg>',
  bank:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 9l9-5 9 5"/><path d="M4 9h16v2H4zM6 11v6M10 11v6M14 11v6M18 11v6M3 19h18"/></svg>',
  lock:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="4" y="10" width="16" height="11" rx="3"/><path d="M8 10V7a4 4 0 0 1 8 0v3"/></svg>',
  mail:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="5" width="18" height="14" rx="3"/><path d="M3 8l9 6 9-6"/></svg>',
  phone:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="7" y="2.5" width="10" height="19" rx="2.5"/><path d="M11 18h2"/></svg>',
  google:'<svg viewBox="0 0 24 24"><path fill="#4285F4" d="M23 12.3c0-.8-.1-1.5-.2-2.2H12v4.3h6.2a5.3 5.3 0 0 1-2.3 3.5v2.9h3.7c2.2-2 3.4-5 3.4-8.5z"/><path fill="#34A853" d="M12 24c3.1 0 5.7-1 7.6-2.8l-3.7-2.9c-1 .7-2.3 1.1-3.9 1.1-3 0-5.5-2-6.4-4.8H1.8v3C3.7 21.4 7.6 24 12 24z"/><path fill="#FBBC05" d="M5.6 14.6a7 7 0 0 1 0-4.6V7H1.8a12 12 0 0 0 0 10.8l3.8-3.2z"/><path fill="#EA4335" d="M12 4.7c1.7 0 3.2.6 4.4 1.7l3.3-3.3A11.5 11.5 0 0 0 12 0C7.6 0 3.7 2.6 1.8 7L5.6 10c.9-2.8 3.4-5.3 6.4-5.3z"/></svg>',
  sun:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M2 12h2M20 12h2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"/></svg>',
  moon:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"><path d="M20 14.5A8.5 8.5 0 0 1 9.5 4a8.5 8.5 0 1 0 10.5 10.5z"/></svg>',
  coffee:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M4 8h13v6a5 5 0 0 1-5 5H9a5 5 0 0 1-5-5z"/><path d="M17 10h2a2 2 0 0 1 0 4h-2M7 3v2M11 3v2"/></svg>',
  cal:'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="5" width="18" height="16" rx="3"/><path d="M3 10h18M8 3v4M16 3v4"/></svg>'
};

/* ---------- the two-coin mark (brand) ---------- */
function logo(size){return `<svg width="${size}" height="${size}" viewBox="0 0 1024 1024" aria-label="Paevos logo"><rect x="348" y="340" width="443" height="147" rx="73.5" fill="#53C6A2"/><rect class="logo-bottom" x="233" y="537" width="443" height="147" rx="73.5" fill="#FFFDFC"/></svg>`}
function cash(){return `<svg class="cash-hero" viewBox="0 0 320 210" aria-label="A waving American one-dollar bill"><defs><filter id="flagRipple" x="-15%" y="-20%" width="130%" height="140%"><feTurbulence type="fractalNoise" baseFrequency="0.012 0.002" numOctaves="1" seed="4" result="waves"><animate attributeName="baseFrequency" values="0.012 0.002;0.018 0.002;0.012 0.002" dur="3s" repeatCount="indefinite"/></feTurbulence><feDisplacementMap in="SourceGraphic" in2="waves" scale="12" xChannelSelector="R" yChannelSelector="G"/></filter></defs><g class="bill-waving" filter="url(#flagRipple)"><image href="dollar-softened.png" x="5" y="38" width="310" height="134" preserveAspectRatio="xMidYMid meet"/></g></svg>`}
function metalCard(name,cls){return `<div class="metal ${cls||''}" aria-label="Paevos card"><div class="metal-face"><div class="metal-top">${logo(30)}<span>PAEVOS</span></div><div class="metal-chip"></div><div class="metal-name">${esc(name||'')}</div><div class="metal-mask">•••• ••••</div></div></div>`}
function appShot(tab){const light=root&&root.classList.contains('light');return `<div class="appshot"><span class="appshot-tag">Example</span><iframe data-simulation="${tab}" tabindex="-1" aria-hidden="true" src="../paevos-connected/premium/index.html?embed&bare&tourdemo&tab=${tab}&theme=${light?'light':'dark'}&dark=accent"></iframe></div>`}
function financeScene(){return `<div class="finance-scene" aria-label="Illustration of banks, financial apps and cash"><div class="finance-orbit fo-one"></div><div class="finance-orbit fo-two"></div><div class="finance-orbit fo-three"></div><div class="finance-item f-chase"><img src="brand-assets/chase-app.jpg" alt="Chase"></div><div class="finance-item f-amex"><img src="brand-assets/americanexpress-app.jpg" alt="American Express"></div><div class="finance-item f-venmo"><img src="brand-assets/venmo-app.jpg" alt="Venmo"></div><div class="finance-item f-cash"><img src="brand-assets/cashapp-app.jpg" alt="Cash App"></div><div class="finance-item f-capital"><img src="brand-assets/capitalone-app.jpg" alt="Capital One"></div><div class="finance-item f-paypal"><img src="brand-assets/paypal-app.jpg" alt="PayPal"></div><div class="welcome-mark">${logo(110)}</div></div>`}
function warp(loop){
  let s='';
  for(let k=0;k<72;k++){const a=(k/72)*Math.PI*2+(Math.random()-.5)*.06,r=360,cx=200,cy=200,r0=70+Math.random()*50;
    s+=`<line x1="${(cx+Math.cos(a)*r0).toFixed(1)}" y1="${(cy+Math.sin(a)*r0*.8).toFixed(1)}" x2="${(cx+Math.cos(a)*r).toFixed(1)}" y2="${(cy+Math.sin(a)*r).toFixed(1)}" stroke-width="${(.8+Math.random()*1.6).toFixed(1)}" style="animation-delay:${(-Math.random()*2.8).toFixed(2)}s;animation-duration:${(2.2+Math.random()*1.4).toFixed(2)}s"/>`}
  return `<svg class="warp ${loop?'loop':''}" viewBox="0 0 400 400" preserveAspectRatio="xMidYMid slice"><defs><radialGradient id="wg" cx=".5" cy=".5" r=".5"><stop offset="0" stop-color="#53C6A2" stop-opacity=".55"/><stop offset=".6" stop-color="#1F8A68" stop-opacity=".12"/><stop offset="1" stop-color="#000" stop-opacity="0"/></radialGradient></defs><circle cx="200" cy="200" r="190" fill="url(#wg)"/>${s}</svg>`;
}
/* ---------- content ---------- */
const GOALS=[
  {id:'see',ic:'eye',t:'See where my money goes',s:'Every dollar, sorted and explained'},
  {id:'save',ic:'target',t:'Save for something big',s:'A trip, a car, a first home'},
  {id:'debt',ic:'card',t:'Pay down what I owe',s:'Cards, loans, a clear finish line'},
  {id:'steady',ic:'wave',t:'Stop living paycheck to paycheck',s:'Smooth out the month'},
  {id:'grow',ic:'trend',t:'Build wealth steadily',s:'Grow savings on autopilot'}
];
const HELP={
  'Everyday':[['🧾','Budgeting'],['🔁','Bills & subscriptions'],['⚡','Spending alerts'],['🛒','Groceries & dining'],['🚗','Transport']],
  'Saving':[['🏝️','Travel fund'],['🛟','Emergency fund'],['🏠','Big purchase'],['🎁','Gifts & events']],
  'Debt':[['💳','Credit cards'],['🎓','Student loans'],['🚙','Car loan'],['👥','Money owed to friends']]
};
const PAY=['Weekly','Every 2 weeks','Twice a month','Monthly','It varies'];
const ACCTS=[['Checking','Day-to-day spending'],['Savings','Where money rests'],['Credit card','One or more cards'],['Cash','Envelope or wallet'],['Investments','Brokerage, 401(k), IRA']];
const CHECKINS=[
  {id:'morning',ic:'coffee',t:'Morning coffee',s:'A 30-second look before the day starts'},
  {id:'lunch',ic:'sun',t:'Lunch break',s:'A midday glance at what moved'},
  {id:'evening',ic:'moon',t:'Evening wind-down',s:'Close the day with a clear picture'},
  {id:'sunday',ic:'cal',t:'Sunday reset',s:'One weekly sit-down with your money'}
];
const BANKS=[['Chase','chase.png',1],['Bank of America','bofa.png',1],['Wells Fargo','wells.png',0],['Capital One','capone.png',1],['Ally','ally.png',0],['Chime','chime.png',0]];
const QUESTIONS=['name','goal','help','pay','income','accounts','checkin'];

/* ---------- state ---------- */
const fresh=()=>({step:'splash',method:null,email:'',phone:'',code:'',name:'',goal:null,help:new Set(),pay:null,income:'',accounts:new Set(),checkin:null,notif:null,face:null,bank:null,sheet:false,plan:'base',billing:'monthly',reviewIndex:0,reviewChoices:[],reviewCustom:[],reviewAdding:false,dir:'fwd'});
let S=fresh();
const ORDER=['splash','welcome','tour_home','tour_budget','tour_goals','tour_ask','method','contact','code','name','goal','help','pay','income','accounts','checkin','notifications','faceid','paywall','connect','building','review','ready'];
function next(){const i=ORDER.indexOf(S.step);go(ORDER[Math.min(i+1,ORDER.length-1)],'fwd')}
function back(){const i=ORDER.indexOf(S.step);let p=ORDER[Math.max(i-1,0)];if(['google','apple'].includes(S.method)&&(S.step==='name'))p='method';if(S.method==='google'&&S.step==='code')p='method';go(p,'back')}

let root=null,timers=[];
function clearTimers(){timers.forEach(clearTimeout);timers=[]}
function later(fn,ms){timers.push(setTimeout(fn,ms))}
function go(step,dir){clearTimers();S.dir=dir||'fwd';const v=root.querySelector('.view');if(v&&!v.classList.contains('splash')){v.classList.add(dir==='back'?'exit-back':'exit');later(()=>{S.step=step;render()},200)}else if(v&&v.classList.contains('splash')){v.classList.add('leaving');later(()=>{S.step=step;render()},520)}else{S.step=step;render()}}

/* ---------- render ---------- */
const stg=(i)=>`data-stagger style="--i:${i}"`;
function status(light){return `<div class="status"><span>9:41</span><span class="glyphs"><svg viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx=".8"/><rect x="5" y="5.5" width="3" height="6.5" rx=".8"/><rect x="10" y="3" width="3" height="9" rx=".8"/><rect x="15" y="0" width="3" height="12" rx=".8"/></svg><svg viewBox="0 0 16 12"><path d="M8 11.5a1.4 1.4 0 1 0 0-2.8 1.4 1.4 0 0 0 0 2.8zM4.6 7.4a4.8 4.8 0 0 1 6.8 0l1.3-1.3a6.6 6.6 0 0 0-9.4 0zM1.6 4.4a9 9 0 0 1 12.8 0L15.7 3a10.8 10.8 0 0 0-15.4 0z"/></svg><svg viewBox="0 0 27 12"><rect x=".5" y=".5" width="22" height="11" rx="3" fill="none" stroke="#fff" stroke-opacity=".5"/><rect x="2" y="2" width="19" height="8" rx="1.8"/><path d="M24.5 4v4a2 2 0 0 0 0-4z" fill-opacity=".5"/></svg></span></div><div class="island"></div><div class="home-bar"></div>`}
function topbar(opts){opts=opts||{};return `<div class="topbar" ${stg(0)}>${opts.noback?'<span></span>':`<button class="circle" data-act="back" aria-label="Back">${I.back}</button>`}${opts.right||'<span></span>'}</div>`}
function progress(step){const i=QUESTIONS.indexOf(step);if(i<0)return'';return `<div class="progress" ${stg(0)}><i style="width:${((i+1)/QUESTIONS.length*100).toFixed(0)}%"></i></div>`}
function numpad(opts){opts=opts||{};const k=(n,l)=>`<button data-key="${n}">${n}${l?`<small>${l}</small>`:''}</button>`;
  return `<div class="numpad ${opts.plain?'plain':''}">${k(1,'')}${k(2,'ABC')}${k(3,'DEF')}${k(4,'GHI')}${k(5,'JKL')}${k(6,'MNO')}${k(7,'PQRS')}${k(8,'TUV')}${k(9,'WXYZ')}${opts.left?`<button class="util" data-key="${opts.left}">${opts.left}</button>`:'<span></span>'}${k(0,'')}<button class="util" data-key="del">${I.del}</button></div>`}

function tour(num,title,subtitle,art,destination){return `<div class="view glow-soft"><div class="safe tour-screen">${topbar({right:'<button class="link" data-act="tour-skip">Skip</button>'})}<div class="tour-heading" ${stg(1)}><span class="tour-index">A LOOK INSIDE · ${num} / 04</span><h1 class="title">${title}</h1><p class="sub">${subtitle}</p></div><div class="tour-stage" ${stg(2)}>${art}</div><div class="tour-pagination" aria-label="Screen ${parseInt(num)} of 4">${[1,2,3,4].map(i=>`<i class="${i===parseInt(num)?'active':''}"></i>`).join('')}</div><div class="actions" ${stg(3)}><button class="btn primary" data-tour="${destination}">${destination==='method'?'Get started':'Continue'}</button></div></div></div>`}
const V={
  splash(){return `<div class="view splash"><div class="wordmark"><span class="mark-drop" style="opacity:0">${logo(54)}</span><span>paevos</span></div></div>`},
  welcome(){return `<div class="view glow"><div class="safe" style="padding-bottom:0">
    <div class="hero-eyebrow" ${stg(0)}>${logo(22)} Welcome to Paevos</div>
    <div class="hero-copy" ${stg(1)}><h1>Feel good about<br>your money.</h1></div>
    <div class="hero welcome-graph"><div class="welcome-balance"><small>TOTAL CASH · EXAMPLE</small><strong>$5,106<span>.32</span></strong><em>Example balance</em></div><svg viewBox="0 0 320 245" preserveAspectRatio="none" aria-label="Illustrative animated graph"><defs><linearGradient id="welcomeFade" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#a5cdbb" stop-opacity=".12"/><stop offset="1" stop-color="#a5cdbb" stop-opacity="0"/></linearGradient></defs><path class="welcome-area" d="M-10 164 C22 165 35 127 66 133 S104 158 130 135 S163 82 190 99 S223 112 247 81 S288 63 330 58 L330 245 L-10 245 Z"/><path class="welcome-line" d="M-10 164 C22 165 35 127 66 133 S104 158 130 135 S163 82 190 99 S223 112 247 81 S288 63 330 58"/></svg></div>
    <div class="actions" ${stg(3)}><button class="btn primary" data-act="next">Create account</button><button class="btn secondary" data-act="login">Log in</button></div></div></div>`},
  tour_home(){return tour('01','Your money,<br>all together.','See your accounts, balances and upcoming bills in one clear view.',appShot('home'),'tour_budget')},
  tour_budget(){return tour('02','A budget that<br>moves with you.','See your month at a glance, then adjust each category to fit your life.',appShot('budget'),'tour_goals')},
  tour_goals(){return tour('03','Make room for<br>what matters.','Keep savings goals and debt payoff in view, with a clear path forward.',appShot('goals'),'tour_ask')},
  tour_ask(){return tour('04','A little clarity,<br>on demand.','Ask about a purchase, upcoming bills, or the goals you’re working toward.',appShot('ask'),'method')},
  method(){return `<div class="view glow-soft"><div class="safe privacy-signin">${topbar()}
    <div class="privacy-intro" ${stg(1)}><h1>Let’s get you started.</h1><p>Choose how you’d like to create your Paevos account.</p></div>
    <div class="account-scene" ${stg(2)}><div class="account-orbit"></div><div class="account-illustration"><div class="account-mark">${logo(38)}</div><div class="account-line"></div><div class="account-line short"></div><div class="account-bars"><i></i><i></i><i></i><i></i><i></i></div></div><div class="account-float float-card">${I.card}</div><div class="account-float float-trend">${I.trend}</div></div>
    <div class="privacy-bottom signin-options" ${stg(3)}><button class="btn primary signin-google" data-method="apple"><svg class="apple-symbol" viewBox="0 0 24 24" aria-hidden="true" fill="currentColor"><path d="M17.1 12.5c0-2.4 2-3.6 2.1-3.7-1.1-1.6-2.8-1.8-3.4-1.8-1.4-.2-2.8.8-3.5.8-.7 0-1.9-.8-3.1-.8-1.6 0-3.1.9-3.9 2.3-1.7 2.9-.4 7.2 1.2 9.5.8 1.1 1.7 2.3 2.9 2.3 1.2 0 1.6-.7 3-.7 1.4 0 1.8.7 3 .7 1.3 0 2.1-1.1 2.9-2.2.9-1.3 1.3-2.5 1.3-2.6-.1 0-2.5-1-2.5-3.8ZM14.9 5.5c.7-.9 1.2-2.1 1.1-3.3-1.1.1-2.4.8-3.2 1.7-.7.8-1.3 2.1-1.1 3.2 1.2.1 2.4-.7 3.2-1.6Z"/></svg> Continue with Apple</button><button class="btn secondary signin-google" data-method="google">${I.google} Continue with Google</button><div class="signin-alternatives"><button data-method="email">Use email</button><span>·</span><button data-method="phone">Use phone number</button></div><p class="privacy-terms">Terms of Service &nbsp;·&nbsp; Privacy Policy <small> · Preview</small></p></div></div>
    ${S.sheet?`<div class="sheet-dim" data-act="sheet-close"></div><div class="sheet"><div class="grab"></div><h2>Continue with ${S.method==='apple'?'Apple':'Google'}</h2><p>Preview the sign-in step</p><button class="acct" data-act="google-pick"><span class="av">H</span><span><strong>Continue as Hamza</strong><small>Preview account</small></span></button><p class="fine">Preview only. No account is created.</p></div>`:''}</div>`},
  contact(){
    if(S.method==='phone'){const digits=S.phone,fmt=digits.length?`(${digits.slice(0,3)}${digits.length>3?') '+digits.slice(3,6):''}${digits.length>6?'-'+digits.slice(6,10):''}`:'';
      return `<div class="view glow-soft"><div class="safe" style="padding-bottom:0">${topbar()}
      <h1 class="title" ${stg(1)}>Your phone number</h1><p class="sub" ${stg(2)}>We’ll text a confirmation code to this number.</p>
      <div class="phone-row" ${stg(3)}><span class="country"><span class="flag">🇺🇸</span>+1</span><div class="field focus"><div class="value ${fmt?'':'empty'}">${fmt||'Enter your phone'}<span class="caret"></span></div></div></div>
      <p class="helper" ${stg(4)}>Already have an account? <b>Log in</b></p>
      <div class="actions" style="padding-bottom:12px" ${stg(5)}><button class="btn primary" data-act="next" ${digits.length<10?'disabled':''}>Continue</button></div>
      ${numpad({left:'+*#'})}</div></div>`}
    return `<div class="view glow-soft"><div class="safe">${topbar()}
      <h1 class="title" ${stg(1)}>What’s your email?</h1><p class="sub" ${stg(2)}>We’ll send a 6-digit code so there’s no password to forget.</p>
      <div class="field ${S.email?'focus':''}" ${stg(3)}><label>Email address</label><input type="email" data-field="email" value="${esc(S.email)}" placeholder="you@example.com" autocomplete="off" spellcheck="false"></div>
      <p class="helper" ${stg(4)}>Already have an account? <b>Log in</b></p>
      <div class="actions" ${stg(5)}><button class="btn primary" data-act="next" ${/^\S+@\S+\.\S+$/.test(S.email)?'':'disabled'}>Continue</button></div></div></div>`},
  code(){const to=S.method==='phone'?`+1 ••• ••• ${S.phone.slice(6)||'••••'}`:(S.email||'your email');const c=S.code;
    return `<div class="view glow-soft"><div class="safe" style="padding-bottom:0">${topbar()}
    <h1 class="title" ${stg(1)}>6-digit code</h1><p class="sub" ${stg(2)}>Enter the code sent to ${esc(to)}</p>
    <div class="code" ${stg(3)}>${[0,1,2].map(i=>`<span class="box ${c[i]?'filled':''} ${c.length===i?'active':''}">${c[i]||''}</span>`).join('')}<span class="dash"></span>${[3,4,5].map(i=>`<span class="box ${c[i]?'filled':''} ${c.length===i?'active':''}">${c[i]||''}</span>`).join('')}</div>
    <p class="helper muted" ${stg(4)}>Resend code in 0:29</p>
    <div class="actions" style="padding-bottom:12px" ${stg(5)}><p class="helper muted" style="font-size:12px;text-align:center;margin:0">Preview: any 6 digits will work.</p></div>
    ${numpad({})}</div></div>`},
  name(){return `<div class="view glow-soft"><div class="safe">${topbar()}${progress('name')}
    <h1 class="title" ${stg(1)}>What should we call you?</h1><p class="sub" ${stg(2)}>Just a first name. Paevos talks to you, not at you.</p>
    <div class="field ${S.name?'focus':''}" ${stg(3)}><label>First name</label><input type="text" data-field="name" value="${esc(S.name)}" placeholder="Your first name" autocomplete="off"></div>
    <div class="actions" ${stg(4)}><button class="btn primary" data-act="next" ${S.name.trim()?'':'disabled'}>Continue</button></div></div></div>`},
  goal(){return `<div class="view glow-soft"><div class="safe">${topbar()}${progress('goal')}
    <h1 class="title" ${stg(1)}>What brings you here, ${esc(S.name||'friend')}?</h1><p class="sub" ${stg(2)}>Pick the one that matters most right now. You can change it later.</p>
    <div class="cards phantom-cards">${GOALS.map((g,i)=>`<button class="card ${S.goal===g.id?'on':''}" data-goal="${g.id}" ${stg(3+i)}><span class="ic">${I[g.ic]}</span><span><strong>${g.t}</strong></span></button>`).join('')}</div>
    <div class="actions" ${stg(9)}><button class="btn primary" data-act="next" ${S.goal?'':'disabled'}>Continue</button></div></div></div>`},
  help(){let i=2;return `<div class="view glow-soft"><div class="safe">${topbar()}${progress('help')}
    <h1 class="title" ${stg(1)}>What should Paevos help with?</h1><p class="sub" ${stg(2)} style="margin-bottom:6px">Choose everything that applies.</p>
    <div class="scroll">${Object.entries(HELP).map(([g,items])=>`<div class="group-label" ${stg(++i)}>${g}</div><div class="chips" ${stg(++i)}>${items.map(([em,t])=>`<button class="chip ${S.help.has(t)?'on':''}" data-help="${esc(t)}"><span class="em">${em}</span>${t}</button>`).join('')}</div>`).join('')}</div>
    <div class="actions" ${stg(i+1)}><button class="btn primary" data-act="next" ${S.help.size?'':'disabled'}>Continue${S.help.size?` · ${S.help.size}`:''}</button></div></div></div>`},
  pay(){return `<div class="view glow-soft"><div class="safe">${topbar()}${progress('pay')}
    <h1 class="title" ${stg(1)}>How often do you get paid?</h1><p class="sub" ${stg(2)}>Paevos plans your month around your real pay rhythm.</p>
    <div class="chips" ${stg(3)}>${PAY.map(p=>`<button class="chip ${S.pay===p?'on':''}" data-pay="${p}">${p}</button>`).join('')}</div>
    <div class="actions" ${stg(4)}><button class="btn primary" data-act="next" ${S.pay?'':'disabled'}>Continue</button></div></div></div>`},
  income(){const v=S.income;const shown=v?Number(v).toLocaleString('en-US'):'0';
    return `<div class="view glow-soft"><div class="safe" style="padding-bottom:0">${topbar({right:'<button class="link" data-act="next">Skip</button>'})}${progress('income')}
    <h1 class="title" ${stg(1)}>Monthly take-home</h1><p class="sub" ${stg(2)}>After tax, roughly. Type the exact amount, or skip and connect a bank instead.</p>
    <div class="amount ${v?'':'empty'}" ${stg(3)}><small>$</small>${shown}<span class="caret"></span></div>
    <p class="amount-hint" ${stg(4)}>${v?`About ${PAY.includes(S.pay)&&S.pay!=='It varies'?'$'+Math.round(Number(v)/({Weekly:4.33,'Every 2 weeks':2.17,'Twice a month':2,Monthly:1}[S.pay])).toLocaleString('en-US')+' per paycheck':'this each month'}`:'Only you see this number'}</p>
    <div class="quick" ${stg(5)}>${[2500,4000,6000].map(a=>`<button data-amount="${a}">$${a.toLocaleString('en-US')}</button>`).join('')}</div>
    <div class="actions" style="padding:0 0 12px" ${stg(6)}><button class="btn primary" data-act="next" ${v?'':'disabled'}>Continue</button></div>
    ${numpad({left:'.'})}</div></div>`},
  accounts(){return `<div class="view glow-soft"><div class="safe">${topbar()}${progress('accounts')}
    <h1 class="title" ${stg(1)}>What do you use day to day?</h1><p class="sub" ${stg(2)}>We’ll shape Home around these.</p>
    <div class="cards">${ACCTS.map(([t,s],i)=>`<button class="card compact ${S.accounts.has(t)?'on':''}" data-account="${t}" ${stg(3+i)}><span><strong>${t}</strong><small>${s}</small></span><span class="check">${I.check}</span></button>`).join('')}</div>
    <div class="actions" ${stg(9)}><button class="btn primary" data-act="next" ${S.accounts.size?'':'disabled'}>Continue</button></div></div></div>`},
  checkin(){return `<div class="view glow-soft"><div class="safe">${topbar()}${progress('checkin')}
    <h1 class="title" ${stg(1)}>When do you like to check in?</h1><p class="sub" ${stg(2)}>Paevos gets a fresh read on your money ready for that moment.</p>
    <div class="cards phantom-cards">${CHECKINS.map((c,i)=>`<button class="card ${S.checkin===c.id?'on':''}" data-checkin="${c.id}" ${stg(3+i)}><span class="ic">${I[c.ic]}</span><span><strong>${c.t}</strong></span></button>`).join('')}</div>
    <div class="actions" ${stg(8)}><button class="btn primary" data-act="next" ${S.checkin?'':'disabled'}>Continue</button></div></div></div>`},
  notifications(){const on=S.notif===true;return `<div class="view glow"><div class="safe">${topbar({noback:true})}
    <div class="moment"><div class="glyph" ${stg(1)}><div class="toggle ${on?'on':''} ${on?'':'pulse'}" data-act="toggle-notif"><i></i></div></div>
    <h1 class="title shout" ${stg(2)}>Know before<br>you overspend</h1>
    <p class="sub center" ${stg(3)}>A heads-up when a bill is due, a subscription jumps, or a category is running hot. Only what you asked for, never noise.</p>
    <div class="preview-card" ${stg(4)}><span class="app">${logo(26)}</span><span><strong>Paevos</strong><small>Netflix went from $15.49 to $17.99 this month.</small></span><time>now</time></div></div>
    <div class="actions" ${stg(5)}><button class="btn primary" data-act="allow-notif">Allow notifications</button><button class="btn secondary" data-act="skip-notif">Not now</button></div></div></div>`},
  faceid(){return `<div class="view glow"><div class="safe">${topbar({noback:true})}
    <div class="moment"><div class="glyph" ${stg(1)}>${I.face}</div>
    <h1 class="title shout" ${stg(2)}>Unlock with<br>a look</h1>
    <p class="sub center" ${stg(3)}>Use Face ID to quickly unlock Paevos on this device.</p></div>
    <div class="actions" ${stg(4)}><button class="btn primary" data-act="face-on">Enable Face ID</button><button class="btn secondary" data-act="face-off">Not now</button></div></div></div>`},
  paywall(){const annual=S.billing==='yearly',pro=S.plan==='pro',price=pro?(annual?'79.99':'9.99'):(annual?'49.99':'5.99'),period=annual?'year':'month';return `<div class="view glow-soft"><div class="safe reference-paywall">${topbar()}
    <div class="paywall-intro"><span class="paywall-overline">PAEVOS MEMBERSHIP</span><h1 class="title">Feel good about<br>your money.</h1><p>Your money, moving in the right direction.</p></div>
    <div class="reference-benefits"><div>${I.check}<span>All your accounts in one place</span></div><div>${I.check}<span>Budgets and goals that fit your life</span></div><div>${I.check}<span>Know what you can afford</span></div><div>${I.check}<span>Ask questions about your money</span></div></div>
    <div class="billing-toggle" role="group" aria-label="Billing period"><button data-billing="monthly" aria-pressed="${!annual}">Monthly</button><button data-billing="yearly" aria-pressed="${annual}">Yearly</button></div>
    <div class="reference-plans"><button class="reference-plan ${!pro?'selected':''}" data-plan="base" aria-pressed="${!pro}"><span class="plan-radio">${!pro?I.check:''}</span><span class="plan-main"><strong>Base</strong><small>Up to 3 bank connections</small></span><span class="plan-price"><b>$${annual?'49.99':'5.99'}</b><small> / ${period}</small></span></button><button class="reference-plan ${pro?'selected':''}" data-plan="pro" aria-pressed="${pro}"><span class="plan-radio">${pro?I.check:''}</span><span class="plan-main"><strong>Pro</strong><small>More connections, debt planning & investments</small></span><span class="plan-price"><b>$${annual?'79.99':'9.99'}</b><small> / ${period}</small></span></button></div>
    <p class="tier-note">Pro connection limit to be confirmed.</p><div class="actions reference-actions"><p class="paywall-cancel">Billed $${price} today, then ${annual?'yearly':'monthly'}. Cancel anytime.</p><button class="btn primary" data-act="subscribe">Continue with ${pro?'Pro':'Base'}</button><p class="fine">Preview only · no purchase will be made</p><button class="link" data-act="restore">Restore purchases</button></div></div></div>`},
  connect(){return `<div class="view glow-soft"><div class="safe">${topbar({right:'<button class="link" data-act="next">Later</button>'})}
    <h1 class="title" ${stg(1)}>Connect your bank</h1><p class="sub" ${stg(2)}>Read-only through Plaid. Paevos can see transactions, never move money.</p>
    <div class="cards">${BANKS.map(([n,f,pad],i)=>`<button class="card compact ${S.bank===n?'on':''}" data-bank="${n}" ${stg(3+i)}><span class="monogram banklogo ${pad?'pad':''}"><img src="brand-assets/banks/${f}" alt=""></span><span><strong>${n}</strong></span><span class="chev">${I.chev}</span></button>`).join('')}
    <button class="card compact" ${stg(9)} data-act="next"><span class="monogram" style="background:#ffffff14">${I.bank}</span><span><strong>Search 12,000+ banks</strong></span><span class="chev">${I.chev}</span></button></div>
    <div class="actions" ${stg(10)}><p class="helper muted" style="display:flex;gap:8px;align-items:center;justify-content:center;font-size:12px;margin:0"><span style="width:14px;height:14px;display:inline-grid">${I.lock}</span>Bank-level encryption · Disconnect any time</p></div></div></div>`},
  building(){const steps=['Creating your space',`Shaping a budget around ${S.pay?S.pay.toLowerCase()+' pay':'your pay'}`,S.goal?`Setting up “${GOALS.find(g=>g.id===S.goal).t}”`:'Setting your first goal',S.checkin?`Preparing your ${CHECKINS.find(c=>c.id===S.checkin).t.toLowerCase()} read`:'Preparing your daily read'];
    return `<div class="view glow-low"><div class="safe"><div class="build">
    <div class="ring" ${stg(0)}><svg viewBox="0 0 120 120"><circle class="base" cx="60" cy="60" r="54"/><circle class="val" cx="60" cy="60" r="54"/></svg><b>0%</b></div>
    <h1 class="title" style="text-align:center" ${stg(1)}>Setting up Paevos<br>for ${esc(S.name||'you')}</h1>
    <div class="build-steps" ${stg(2)}>${steps.map(s=>`<div><i>${I.check}</i><span>${s}</span></div>`).join('')}</div></div></div></div>`},
  review(){const examples=[{merchant:'Metro pass',date:'Thursday, Nov 12',amount:'−$46.00',logo:'metro.png'}, {merchant:'Blue Bottle',date:'Thursday, Nov 12',amount:'−$4.00',logo:'bluebottle.svg'}, {merchant:'Sweetgreen',date:'Wednesday, Nov 11',amount:'−$18.00',logo:'sweetgreen.png'}],i=S.reviewIndex||0,item=examples[i],choice=S.reviewChoices[i]||'';return `<div class="view setup-review"><div class="safe">${topbar({right:'<button class="link" data-act="review-later">Later</button>'})}
    <div class="setup-review-head"><h1>Review</h1><span>EXAMPLE DATA</span></div><p class="setup-review-sub">Help us categorize a few transactions.</p>
    <div class="setup-review-steps" aria-label="Transaction ${i+1} of ${examples.length}">${examples.map((_,n)=>`<i class="${n<=i?'on':''}"></i>`).join('')}</div>
    <div class="setup-review-card"><span class="setup-review-logo"><img src="../paevos-connected/mint/logos/${item.logo}" alt=""></span><strong>${item.merchant}</strong><small>${item.date}</small><div class="setup-review-money">${item.amount}</div></div>
    <div class="setup-review-label">What was this?</div><div class="setup-review-options">${[['Groceries','#8fbfa6'],['Dining & coffee','#d6b27c'],['Transport','#8fa8cc'],['Shopping','#b7a79b'],['Entertainment','#a39fac'],['Health','#a1b3b0'],['Personal care','#bba9a2'],['Other','#b6a2c8'],...S.reviewCustom.map(c=>[c,'#a1b7aa'])].map(([c,color])=>`<button data-review-category="${esc(c)}" class="${choice===c?'on':''}" aria-pressed="${choice===c}"><i style="background:${color}"></i>${esc(c)}</button>`).join('')}<button data-act="review-add">+ Add category</button></div>${S.reviewAdding?'<div class="setup-review-add"><input data-review-input aria-label="Category name" maxlength="40" placeholder="Category name"><button data-act="review-save-category">Add</button></div>':''}
    <div class="actions setup-review-actions"><button class="btn primary" data-act="review-next" ${choice?'':'disabled'}>${choice?'Confirm '+choice:'Choose a category'}</button><button class="btn secondary" data-act="review-skip">Skip for now</button></div></div></div>`},
  ready(){const picks=[S.goal&&GOALS.find(g=>g.id===S.goal).t,S.pay&&'Paid '+S.pay.toLowerCase(),S.checkin&&CHECKINS.find(c=>c.id===S.checkin).t,S.notif===true&&'Alerts on',S.face===true&&'Face ID'].filter(Boolean);
    return `<div class="view ready-screen"><div class="safe" style="padding-bottom:0">
    <div class="hero ready-hero" style="min-height:280px"><div class="ready-mark">${logo(150)}</div></div>
    <div class="ready-name" ${stg(1)}>${esc(S.name||'Welcome')}</div>
    <h1 class="title shout" ${stg(2)}>You’re all set</h1>
    <p class="sub center" ${stg(3)}>Your plan is built from what you told us, not guesses. Open Paevos and take your first look.</p>
    <div class="summary" ${stg(4)}>${picks.map(p=>`<span>${esc(p)}</span>`).join('')}</div>
    <div class="actions" ${stg(5)}><button class="btn primary" data-act="restart">Open Paevos</button></div></div></div>`}
};
function esc(s){return String(s).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]))}

function render(){
  const light=true;
  root.innerHTML=V[S.step]()+status(light);
  startTourSimulation();
  const v=root.querySelector('.view');if(S.dir==='back')v.classList.add('enter-back');
  const inp=root.querySelector('input[data-field]');if(inp&&!root.dataset.static){inp.focus();try{inp.setSelectionRange(inp.value.length,inp.value.length)}catch(e){}}
  if(root.dataset.static){if(S.step==='building'){const it=[...root.querySelectorAll('.build-steps div')];it[0].classList.add('done');it[1].classList.add('done');it[2].classList.add('now');root.querySelector('.ring .val').style.strokeDashoffset=339-339*.62;root.querySelector('.ring b').textContent='62%'}return}
  if(S.step==='splash')later(()=>go('welcome','fwd'),1900);
  if(S.step==='building'){const items=[...root.querySelectorAll('.build-steps div')],ring=root.querySelector('.ring .val'),pct=root.querySelector('.ring b');
    items.forEach((el,i)=>{later(()=>{items.forEach(x=>x.classList.remove('now'));el.classList.add('now');const p=Math.round((i+.5)/items.length*100);ring.style.strokeDashoffset=339-339*p/100;pct.textContent=p+'%'},i*700+200);later(()=>{el.classList.remove('now');el.classList.add('done');const p=Math.round((i+1)/items.length*100);ring.style.strokeDashoffset=339-339*p/100;pct.textContent=p+'%'},i*700+750)});
    later(()=>go(S.bank?'review':'ready','fwd'),items.length*700+1150)}
}

/* A short, read-only demonstration inside the real app preview. */
function startTourSimulation(){
  const frame=root.querySelector('iframe[data-simulation]');if(!frame||matchMedia('(prefers-reduced-motion: reduce)').matches)return;
  const run=()=>{if(!frame.isConnected)return;let doc;try{doc=frame.contentDocument}catch(_){return}if(!doc)return;
    const tab=frame.dataset.simulation,base=doc.querySelector('#base');if(!base)return;
    const after=(delay,fn)=>setTimeout(()=>{if(frame.isConnected)fn()},delay);
    const tap=selector=>{const el=doc.querySelector(selector);if(!el)return;el.scrollIntoView({behavior:'smooth',block:'center'});after(350,()=>{if(el.isConnected)el.click()})};
    if(tab==='home'){
      after(800,()=>{const rail=doc.querySelector('[data-rail]');if(rail)rail.scrollBy({left:260,behavior:'smooth'})});
      after(2100,()=>base.scrollTo({top:390,behavior:'smooth'}));
    }else if(tab==='budget'){
      after(800,()=>base.scrollTo({top:400,behavior:'smooth'}));
      after(1800,()=>tap('[data-act="limit"]'));
      after(3500,()=>{const button=doc.querySelector('[data-act="lim-step"][data-d="25"]');if(button)button.click()});
    }else if(tab==='goals'){
      after(800,()=>base.scrollTo({top:350,behavior:'smooth'}));
      after(1800,()=>tap('[data-act="goal"]'));
    }else if(tab==='ask'){
      after(900,()=>tap('[data-act="ask-q"]'));
    }
  };
  frame.addEventListener('load',run,{once:true});
}

/* ---------- events ---------- */
function bind(){
  root.addEventListener('click',e=>{
    const t=e.target.closest('[data-act],[data-method],[data-key],[data-goal],[data-help],[data-pay],[data-amount],[data-account],[data-checkin],[data-bank],[data-tour],[data-plan],[data-billing],[data-review-category]');if(!t)return;
    const d=t.dataset;
    if(d.reviewCategory){S.reviewChoices[S.reviewIndex]=d.reviewCategory;S.reviewAdding=false;return render()}
    if(d.act==='review-add'){S.reviewAdding=true;render();root.querySelector('[data-review-input]')?.focus();return}
    if(d.act==='review-save-category'){const name=(root.querySelector('[data-review-input]')?.value||'').trim();if(!name)return;const defaults=['Groceries','Dining & coffee','Transport','Shopping','Entertainment','Health','Personal care','Other',...S.reviewCustom];const existing=defaults.find(c=>c.toLowerCase()===name.toLowerCase());if(!existing)S.reviewCustom.push(name);S.reviewChoices[S.reviewIndex]=existing||name;S.reviewAdding=false;return render()}
    if(d.act==='review-later')return go('ready','fwd');
    if(d.act==='review-next'||d.act==='review-skip'){if(d.act==='review-next'&&!S.reviewChoices[S.reviewIndex])return;if(S.reviewIndex<2){S.reviewIndex++;return render()}return go('ready','fwd')}
    if(d.plan){S.plan=d.plan;return render()}
    if(d.billing){S.billing=d.billing;return render()}
    if(d.act==='back')return back();
    if(d.act==='next')return next();
    if(d.act==='upgrade-close')return go('ready','back');
    if(d.act==='upgrade-plans')return go('paywall','fwd');
    if(d.act==='subscribe')return go('connect','fwd');
    if(d.act==='tour-skip')return go('method','fwd');
    if(d.tour)return go(d.tour,'fwd');
    if(d.act==='restore')return;
    if(d.act==='login')return go('method','fwd');
    if(d.act==='restart'){S=fresh();return render()}
    if(d.method){S.method=d.method;if(['google','apple'].includes(d.method)){S.sheet=true;return render()}return go('contact','fwd')}
    if(d.act==='sheet-close'){S.sheet=false;return render()}
    if(d.act==='google-pick'){S.sheet=false;S.name=S.name||'';return go('name','fwd')}
    if(d.key!==undefined){
      if(S.step==='contact'){if(d.key==='del')S.phone=S.phone.slice(0,-1);else if(/\d/.test(d.key)&&S.phone.length<10)S.phone+=d.key;return render()}
      if(S.step==='code'){if(d.key==='del')S.code=S.code.slice(0,-1);else if(/\d/.test(d.key)&&S.code.length<6)S.code+=d.key;render();if(S.code.length===6)later(()=>go(S.method==='google'?'name':'name','fwd'),350);return}
      if(S.step==='income'){if(d.key==='del')S.income=S.income.slice(0,-1);else if(/\d/.test(d.key)&&S.income.length<7)S.income=(S.income+d.key).replace(/^0+(?=\d)/,'');return render()}
    }
    if(d.goal){S.goal=d.goal;render();return later(()=>go('help','fwd'),260)}
    if(d.help){S.help.has(d.help)?S.help.delete(d.help):S.help.add(d.help);return patchChips()}
    if(d.pay){S.pay=d.pay;return render()}
    if(d.amount){S.income=d.amount;return render()}
    if(d.account){S.accounts.has(d.account)?S.accounts.delete(d.account):S.accounts.add(d.account);return patchCards()}
    if(d.checkin){S.checkin=d.checkin;render();return later(()=>go('notifications','fwd'),260)}
    if(d.act==='toggle-notif'){S.notif=S.notif===true?null:true;return render()}
    if(d.act==='allow-notif'){S.notif=true;root.querySelector('.toggle').classList.add('on');return later(()=>go('faceid','fwd'),420)}
    if(d.act==='skip-notif'){S.notif=false;return go('faceid','fwd')}
    if(d.act==='face-on'){S.face=true;return go('paywall','fwd')}
    if(d.act==='face-off'){S.face=false;return go('paywall','fwd')}
    if(d.bank){S.bank=d.bank;render();return later(()=>go('building','fwd'),300)}
  });
  root.addEventListener('input',e=>{const f=e.target.dataset.field;if(!f)return;S[f]=e.target.value;const btn=root.querySelector('.actions .btn.primary');const ok=f==='email'?/^\S+@\S+\.\S+$/.test(S.email):!!S.name.trim();if(btn)btn.disabled=!ok;e.target.closest('.field').classList.toggle('focus',true)});
  root.addEventListener('keydown',e=>{if(e.key==='Enter'&&e.target.dataset.field){const btn=root.querySelector('.actions .btn.primary');if(btn&&!btn.disabled)next()}});
}
function patchChips(){root.querySelectorAll('[data-help]').forEach(c=>c.classList.toggle('on',S.help.has(c.dataset.help)));const b=root.querySelector('.actions .btn.primary');b.disabled=!S.help.size;b.textContent='Continue'+(S.help.size?' · '+S.help.size:'')}
function patchCards(){root.querySelectorAll('[data-account]').forEach(c=>c.classList.toggle('on',S.accounts.has(c.dataset.account)));root.querySelector('.actions .btn.primary').disabled=!S.accounts.size}

/* ---------- autoplay (for the recorded walkthrough) ---------- */
function autoplay(){const q=[];const step=(fn,ms)=>q.push([fn,ms]);const click=sel=>()=>{const el=root.querySelector(sel);if(el)el.click()};const NAV=900;
  step(()=>{},2600);step(click('.actions [data-act=next]'),1800);step(click('[data-tour=tour_budget]'),1600);step(click('[data-tour=tour_goals]'),1600);step(click('[data-tour=tour_ask]'),1600);step(click('[data-tour=method]'),1600);step(click('[data-method=phone]'),1600);
  '4155550199'.split('').forEach((k,i)=>step(click(`[data-key="${k}"]`),i?120:NAV));step(click('.actions [data-act=next]'),900);
  '482913'.split('').forEach((k,i)=>step(click(`[data-key="${k}"]`),i?170:NAV));
  step(()=>{const i=root.querySelector('input[data-field=name]');if(i){i.value='Hamza';i.dispatchEvent(new Event('input',{bubbles:true}))}},NAV+600);step(click('.actions [data-act=next]'),900);
  step(click('[data-goal=save]'),NAV+500);step(click('[data-help="Budgeting"]'),NAV+300);step(click('[data-help="Bills & subscriptions"]'),400);step(click('[data-help="Travel fund"]'),400);step(click('.actions [data-act=next]'),900);
  step(click('[data-pay="Every 2 weeks"]'),NAV+200);step(click('.actions [data-act=next]'),800);
  '4200'.split('').forEach((k,i)=>step(click(`[data-key="${k}"]`),i?190:NAV));step(click('.actions [data-act=next]'),1100);
  step(click('[data-account=Checking]'),NAV+100);step(click('[data-account=Savings]'),350);step(click('[data-account="Credit card"]'),350);step(click('.actions [data-act=next]'),800);
  step(click('[data-checkin=morning]'),NAV+400);step(click('[data-act=allow-notif]'),NAV+1500);step(click('[data-act=face-on]'),NAV+1300);step(click('[data-act=subscribe]'),NAV+1600);step(click('[data-bank=Chase]'),NAV+800);step(()=>{},5400);step(click('[data-act=review-later]'),1600);step(()=>{},3200);
  let t=0;q.forEach(([fn,ms])=>{t+=ms;setTimeout(fn,t)});return t+1500}

window.PaevosOnboarding={
  mount(el,opts){root=el;opts=opts||{};if(opts.state){S=Object.assign(fresh(),opts.state);if(opts.state.help)S.help=new Set(opts.state.help);if(opts.state.accounts)S.accounts=new Set(opts.state.accounts)}if(opts.static)el.dataset.static='1';render();if(!opts.static)bind();return{autoplay,restart(){S=fresh();render()},state:()=>S,go}}
};
})();
