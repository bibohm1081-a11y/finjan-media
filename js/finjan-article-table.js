(()=>{'use strict';
const limits={rows:41,cols:9,length:12000};
const clean=x=>String(x??'').replace(/[\t\r\n]+/g,' ');
function parse(s){const rows=String(s||'').replace(/\r\n?/g,'\n').split('\n').filter(x=>x.includes('\t')||x.trim()).map(x=>x.split('\t'));if(!rows.length)return Array.from({length:3},()=>Array(3).fill(''));return rows}
function encode(rows){return rows.map(r=>r.map(clean).join('\t')).join('\n')}
function create(n,m){return Array.from({length:Math.max(2,Math.min(limits.rows,n))},()=>Array(Math.max(2,Math.min(limits.cols,m))).fill(''))}
function edit(rows,action,ri=0,ci=0){const r=rows.map(x=>[...x]);if(action==='add-row'&&r.length<limits.rows)r.splice(Math.max(1,ri+1),0,Array(r[0].length).fill(''));if(action==='delete-row'&&r.length>2&&ri>0)r.splice(ri,1);if(action==='add-col'&&r[0].length<limits.cols)r.forEach(x=>x.splice(ci+1,0,''));if(action==='delete-col'&&r[0].length>2)r.forEach(x=>x.splice(ci,1));return r}
window.FinjanArticleTable={parse,encode,create,edit,limits};
})();
