import fs from 'fs';import {T,doc} from './lib.mjs';import {ROWS} from './screens.mjs';import {system,SYS} from './system.mjs';
fs.mkdirSync('project',{recursive:true});
const boards={},order=[],notes={};const names=[];
for(const [th,page] of [['dark','dark'],['light','light']]){const t=T[th];let y=0;const maxN=6,W=maxN*390+(maxN-1)*80;
 ROWS.forEach(([title,scr],r)=>{notes[`${th}-r${r}`]={x:W-Math.max(390,title.length*36),y,text:title,kind:"title1",maxW:Math.max(390,title.length*36),page};y+=230;let mh=0;
  scr.forEach(([n,tt,h,fn],i)=>{const file=`${n}${t.sfx}.dc.html`;fs.writeFileSync('project/'+file,doc(tt,fn(t),390,h,t.ink2));names.push(n+t.sfx);boards[file]={x:W-390-i*470,y,w:390,h,title:tt,page,is_interactive:true};order.push(file);mh=Math.max(mh,h)});y+=mh+140;});}
fs.writeFileSync('project/System.dc.html',doc('نظام التصميم',system(),...SYS));names.push('System');boards['System.dc.html']={x:0,y:0,w:SYS[0],h:SYS[1],title:'نظام التصميم',page:'system'};order.push('System.dc.html');
order.sort((a,b)=>(b==='Main.dc.html')-(a==='Main.dc.html'));
fs.writeFileSync('names.json',JSON.stringify(names));
const old=fs.existsSync('project/canvas.json')?JSON.parse(fs.readFileSync('project/canvas.json')):{createdOnFiles:{v:1,at:new Date().toISOString().slice(0,19)+'Z'},title:'مصروفي: تصميم التطبيق'};
fs.writeFileSync('project/canvas.json',JSON.stringify({v:3,createdOnFiles:old.createdOnFiles,title:old.title,launch:{view:'canvas',page:'dark'},pages:[{id:'dark',name:'الوضع الداكن'},{id:'light',name:'الوضع الفاتح'},{id:'system',name:'نظام التصميم'}],boards,order,notes,designSystems:[]},null,1));
// link + content checks
for(const n of names){const s=fs.readFileSync(`project/${n}.dc.html`,'utf8');for(const m of s.matchAll(/href="([^"#:]+\.dc\.html)"/g))if(!fs.existsSync('project/'+m[1]))console.log('broken',n,m[1]);if(/undefined|NaN|\{\{/.test(s))console.log('bad value',n);}
console.log(names.length,'screens');
