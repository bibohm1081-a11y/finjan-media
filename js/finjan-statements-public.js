(()=>{'use strict';
const M=window.FinjanStatementsModel,R=window.FinjanStatements,root=document.getElementById('statement-detail')||document.getElementById('statement-tracker');if(!M||!R||!root)return;
const q=new URLSearchParams(location.search),token=q.get('statement-token'),preview=q.get('statement-preview')==='1'&&parent!==window&&!!token;
let first=true;
function apply(c){if(!c||M.check(c))return;let data=M.convert(c,preview);
 if(preview&&root.id==='statement-tracker'&&data.settings.enabled!==false&&!R.choose(data,true).length&&R.demo){const demo=R.demo();data={...data,records:demo.records,people:demo.people,settings:{...data.settings,selection:'B',ids:['demo']}}}
 window.FINJAN_STATEMENTS=data;window.FINJAN_STATEMENT_PREVIEW=preview;R.render(root,data,preview);
 if(first&&preview&&root.id==='statement-tracker')root.scrollIntoView?.({block:'start'});first=false
}
if(preview){window.FINJAN_STATEMENT_PREVIEW=true;document.addEventListener('click',e=>{if(e.target.closest?.('a'))e.preventDefault()},true);window.addEventListener('message',e=>{if(e.origin===location.origin&&e.source===parent&&e.data?.type==='finjan-statements-draft'&&e.data.token===token)apply(e.data.data)});parent.postMessage({type:'finjan-statements-ready',token},location.origin);return}
(async()=>{for(let i=0;i<100&&!window.FinjanAuth;i++)await new Promise(r=>setTimeout(r,150));try{const A=window.FinjanAuth;if(!A)return;await A.ready;const {data,error}=await A.client.rpc('finjan_statements_public');if(!error&&data)apply(data)}catch{}})();
})();
