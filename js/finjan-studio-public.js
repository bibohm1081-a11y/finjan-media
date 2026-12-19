(()=>{'use strict';
const S=window.FinjanStudioSchema;if(!S||location.pathname.endsWith('/editorial.html'))return;
const isPreview=new URLSearchParams(location.search).get('finjan-studio-preview')==='1'&&parent!==window;
const original=new WeakMap();let current={},theme=null,observer,queued=false;
const style=document.createElement('style');style.textContent='[data-finjan-studio-hide="1"]{display:none!important}';document.head.append(style);
function apply(){queued=false;const lang=document.documentElement.lang==='en'?'en':'ar';if(theme&&document.documentElement.dataset.theme!==theme)document.documentElement.dataset.theme=theme;
for(const f of S.fields){if(f.module==='home'&&document.body.dataset.page!=='index')continue;if(f.type==='text'&&!f.key.endsWith('_'+lang))continue;
for(const n of document.querySelectorAll(f.selector)){if(f.type==='bool'){if(current[f.key]===true)n.setAttribute('data-finjan-studio-hide','1');else n.removeAttribute('data-finjan-studio-hide');continue}const before=original.get(n);if(!before)original.set(n,{text:n.textContent,last:null});const state=original.get(n);if(state.last!==null&&n.textContent!==state.last)state.text=n.textContent;
const next=current[f.key]||state.text;if(n.textContent!==next)n.textContent=next;state.last=next;}}
}
function schedule(){if(!queued){queued=true;requestAnimationFrame(apply)}}
function set(data){current=S.clean(data);schedule()}
observer=new MutationObserver(schedule);observer.observe(document.body,{childList:true,subtree:true,characterData:true});observer.observe(document.documentElement,{attributes:true,attributeFilter:['data-theme','lang']});
if(isPreview){window.addEventListener('message',e=>{if(e.origin!==location.origin||e.source!==parent||e.data?.type!=='finjan-studio-draft')return;theme=['dark','light'].includes(e.data.theme)?e.data.theme:null;set(e.data.data)});document.addEventListener('click',e=>{if(e.target.closest('a,button,input,textarea,select,form')){e.preventDefault();e.stopImmediatePropagation()}for(const f of S.fields){if(f.type==='text'&&f.key.endsWith('_'+document.documentElement.lang)&&e.target.closest(f.selector)){parent.postMessage({type:'finjan-studio-pick',key:f.key},location.origin);break}}},true);document.addEventListener('submit',e=>e.preventDefault(),true);parent.postMessage({type:'finjan-studio-ready'},location.origin);return}
(async()=>{for(let i=0;i<100&&!window.FinjanAuth;i++)await new Promise(r=>setTimeout(r,150));const A=window.FinjanAuth;if(!A)return;await A.ready;try{const {data,error}=await A.client.rpc('finjan_studio_public');if(!error)set(data)}catch{/* Fail safely to existing site defaults. */}})();
})();
