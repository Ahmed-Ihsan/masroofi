import fs from 'fs';
export const I=JSON.parse(fs.readFileSync(new URL('./icons.json',import.meta.url)));
export const T={
 dark:{n:'dark',sfx:'',bg:'#141612',glow:'#3B4C1C',s1:'#1F231B',s2:'#2C3126',line:'#30362A',ink:'#F4F6EE',ink2:'#B4BBA9',lime:'#C2F03C',onLime:'#17200A',accent:'#C2F03C',income:'#7FE08A',warn:'#FFB84D',danger:'#FF8573',pill:'#F4F6EE',onPill:'#171B12',nav:'#262B20',
  heroBg:'#C2F03C',heroInk:'#17200A',heroInk2:'#36461A',heroBar:'#2A3A0F',heroTrack:'#A3CF27',heroFill:'#17200A',heroDot:'#93BC1F',shadow:'0 12px 32px rgba(0,0,0,.45)',
  c:{blue:'#338ced',orange:'#e76624',aqua:'#00a888',yellow:'#d28e05',pink:'#e24d8b',green:'#0aac23',violet:'#9887ef',red:'#eb6263',gray:'#8A9180'}},
 light:{n:'light',sfx:'Light',bg:'#EFF2E9',glow:'#D3E8A6',s1:'#FFFFFF',s2:'#E2E8D8',line:'#E3E8DB',ink:'#171C12',ink2:'#566049',lime:'#BDEB3A',onLime:'#17200A',accent:'#3F6212',income:'#1A6E2D',warn:'#8C5200',danger:'#B02E1C',pill:'#1F2D14',onPill:'#F4F6EE',nav:'#FFFFFF',
  heroBg:'#1F2D14',heroInk:'#F4F8E9',heroInk2:'#BFCCA9',heroBar:'#C2F03C',heroTrack:'#41552B',heroFill:'#C2F03C',heroDot:'#54693B',shadow:'0 12px 32px rgba(40,56,20,.16)',
  c:{blue:'#257de0',orange:'#f47230',aqua:'#00b894',yellow:'#f2a600',pink:'#ee7fac',green:'#3aa64a',violet:'#8f78ee',red:'#ec5a5b',gray:'#98A08C'}}};
export const G={lime:['ليموني','#BFE85E','#84C23F','#14210A'],sky:['سماوي','#D3E5FF','#9BBFF8','#0E1E3A'],coal:['فحمي','#4C5446','#2B3027','#F6F8F0'],coral:['مرجاني','#FFC9B8','#FF9D86','#3A120A'],violet:['بنفسجي','#E0D2FF','#B99FF6','#21123F'],sand:['رملي','#FBE6B0','#EFC563','#33230A']};
export const CAT={groc:['بقالة','cart','orange'],food:['مطاعم وقهوة','food','aqua'],car:['مواصلات','car','yellow'],rent:['سكن','house2','blue'],bill:['فواتير واتصالات','bill','pink'],health:['صحة','health','red'],shop:['تسوق','bag','violet'],edu:['تعليم','book','green'],fun:['ترفيه','game','blue'],gift:['عائلة وهدايا','gift','pink'],sub:['اشتراكات','repeat','violet'],other:['أخرى','dots','gray'],salary:['راتب','salary','green'],free:['عمل حر','laptop','aqua']};
export const ic=(k,s=22,sw=1.9,st='')=>`<svg aria-hidden="true" width="${s}" height="${s}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="${sw}" stroke-linecap="round" stroke-linejoin="round" style="flex:none;${st}">${I[k]||''}</svg>`;
export const f=n=>Math.abs(n).toString().replace(/\B(?=(\d{3})+(?!\d))/g,',');
export const num=(n,sign='')=>`<span dir="ltr" style="unicode-bidi:isolate;font-variant-numeric:tabular-nums">${sign}${typeof n==='number'?f(n):n}</span>`;
export const href=(t,p)=>`${p}${t.sfx}.dc.html`;
export const disk=(t,c,s=42)=>{const [,i,col]=CAT[c];return `<span style="width:${s}px;height:${s}px;border-radius:${Math.round(s*.36)}px;background:${t.c[col]};color:#10140B;display:flex;align-items:center;justify-content:center;flex:none">${ic(i,Math.round(s*.5),2)}</span>`};
export const circ=(t,icon,label,to,o={})=>{const st=`position:relative;width:48px;height:48px;border-radius:24px;background:${o.bg||t.s2};color:${o.col||t.ink};display:flex;align-items:center;justify-content:center;flex:none`;const dot=o.dot?`<span style="position:absolute;top:11px;left:11px;width:9px;height:9px;border-radius:5px;background:${t.accent};border:2px solid ${t.s2}"></span>`:'';
 return to?`<a href="${href(t,to)}" aria-label="${label}" style="${st}">${ic(icon)}${dot}</a>`:`<button type="button" aria-label="${label}" style="${st}">${ic(icon)}${dot}</button>`};
export const head=(t,title,sub,btn='')=>`<header style="display:flex;align-items:center;justify-content:space-between;gap:16px"><div style="display:flex;flex-direction:column;gap:2px"><h1 style="margin:0;font-size:28px;line-height:38px;font-weight:600">${title}</h1><p style="margin:0;font-size:14px;line-height:22px;color:${t.ink2}">${sub}</p></div>${btn}</header>`;
export const sub=(t,title,back,btn='',icon='back')=>`<header style="display:flex;align-items:center;gap:14px">${circ(t,icon,icon==='x'?'إغلاق':'رجوع',back)}<h1 style="margin:0;flex:1;font-size:20px;line-height:30px;font-weight:600">${title}</h1>${btn}</header>`;
export const btn=(t,label,to,o={})=>{if(o.off)return `<button type="button" disabled style="width:100%;min-height:56px;border-radius:20px;background:${t.s2};color:${t.ink2};font-size:17px;font-weight:600;cursor:default">${label}</button>`;const st=`width:${o.w||'100%'};box-sizing:border-box;min-height:${o.h||56}px;border-radius:${o.r||20}px;padding:0 20px;background:${o.bg||t.lime};color:${o.col||t.onLime};display:flex;align-items:center;justify-content:center;gap:10px;font-size:${o.fs||17}px;font-weight:600;${o.st||''}`;const inn=(o.icon?ic(o.icon,20,2.1):'')+label;return to?`<a href="${href(t,to)}" style="${st}">${inn}</a>`:`<button type="button" style="${st}">${inn}</button>`};
export const seg=(t,items,on,ab)=>`<div role="group" aria-label="${ab}" style="display:flex;gap:4px;padding:4px;border-radius:22px;background:${t.s1}">${items.map((x,i)=>`<button type="button" aria-pressed="${i===on}" style="flex:1;min-height:44px;border-radius:18px;font-size:15px;font-weight:${i===on?600:500};background:${i===on?t.lime:'transparent'};color:${i===on?t.onLime:t.ink2}">${x}</button>`).join('')}</div>`;
export const card=(t,inner,st='')=>`<div style="background:${t.s1};border-radius:24px;${st}">${inner}</div>`;
export const h2=(t,x,link='')=>`<div style="display:flex;align-items:center;justify-content:space-between;min-height:32px"><h2 style="margin:0;font-size:17px;line-height:26px;font-weight:600">${x}</h2>${link}</div>`;
export const tx=(t,c,note,amt,type='e',last=false,to='EditTransaction')=>{const isT=type==='t';const name=isT?'تحويل':CAT[c][0];const col=type==='i'?t.income:isT?t.ink2:t.ink;const sign=type==='i'?'+':isT?'':'−';
 const d=isT?`<span style="width:42px;height:42px;border-radius:15px;background:${t.s2};display:flex;align-items:center;justify-content:center;flex:none">${ic('swap',21,2)}</span>`:disk(t,c);
 return `<a href="${href(t,to)}" style="display:flex;align-items:center;gap:12px;min-height:66px;${last?'':`border-bottom:1px solid ${t.line};`}">${d}<span style="flex:1;min-width:0;display:flex;flex-direction:column"><span style="font-size:15px;line-height:23px;font-weight:500">${name}</span><span style="font-size:13px;line-height:20px;color:${t.ink2};white-space:nowrap;overflow:hidden;text-overflow:ellipsis">${note}</span></span><span style="font-size:16px;font-weight:600;color:${col}">${num(amt,sign)}</span></a>`};
export const nav=(t,on)=>{const it=[['home','الرئيسية','Main'],['list','الحركات','Activity'],['pie','الإحصائيات','Stats'],['wallet','المحافظ','Wallets']];
 return `<div style="position:absolute;right:0;left:0;bottom:0;padding:36px 16px 20px;display:flex;align-items:center;justify-content:space-between;gap:10px;background:linear-gradient(to top,${t.bg} 55%,${t.bg}00)"><nav aria-label="التنقل" style="flex:1;display:flex;align-items:center;justify-content:space-between;padding:6px;border-radius:32px;background:${t.nav};box-shadow:${t.shadow}">${it.map(([i,l,p],k)=>k===on?`<a href="${href(t,p)}" aria-current="page" style="height:52px;padding:0 18px;border-radius:26px;background:${t.pill};color:${t.onPill};display:flex;align-items:center;gap:8px;font-size:14px;font-weight:600">${ic(i,21,2.1)}${l}</a>`:`<a href="${href(t,p)}" aria-label="${l}" style="width:50px;height:52px;border-radius:26px;color:${t.ink2};display:flex;align-items:center;justify-content:center">${ic(i)}</a>`).join('')}</nav><a href="${href(t,'AddEmpty')}" aria-label="إضافة حركة" style="width:64px;height:64px;border-radius:32px;background:${t.lime};color:${t.onLime};display:flex;align-items:center;justify-content:center;flex:none;box-shadow:${t.shadow}">${ic('plus',28,2.3)}</a></div>`};
export const bar=(t,p,col,h=8)=>`<span style="display:block;height:${h}px;border-radius:${h/2}px;background:${t.s2};overflow:hidden"><span style="display:block;width:${Math.min(p,100)}%;height:100%;border-radius:${h/2}px;background:${col}"></span></span>`;
export const screen=(t,h,inner,o={})=>`<div dir="rtl" style="width:390px;height:${h}px;box-sizing:border-box;position:relative;overflow:hidden;display:flex;flex-direction:column;gap:${o.gap??20}px;padding:${o.pt??32}px 20px ${o.pb??(o.nav!=null?128:24)}px;background:radial-gradient(130% 260px at 50% -60px,${t.glow} 0%,${t.bg} 100%) no-repeat ${t.bg};background-size:100% 260px;color:${t.ink};font-family:'IBM Plex Sans Arabic',sans-serif">${inner}${o.nav!=null?nav(t,o.nav):''}${o.over||''}</div>`;
export const doc=(title,body,w,h,ph='#B4BBA9')=>`<!doctype html>
<html lang="ar">
<head>
<meta charset="utf-8">
<title>${title}</title>
<script src="./support.js"></script>
</head>
<body>
<x-dc>
<helmet>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans+Arabic:wght@400;500;600;700&display=swap">
<style>
body{margin:0}
a{color:inherit;text-decoration:none}a:hover{color:inherit}
button,input{font:inherit;color:inherit;border:0;background:none;padding:0;margin:0}
button{cursor:pointer}
input::placeholder{color:${ph};opacity:1}
a:focus-visible,button:focus-visible,input:focus-visible{outline:3px solid #6FA8FF;outline-offset:2px}
</style>
</helmet>
${body}
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{"$preview":{"width":${w},"height":${h}}}'>
class Component extends DCLogic {
renderVals() { return {}; }
}
</script>
</body>
</html>
`;
