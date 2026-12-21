(()=>{'use strict';
const S=window.FinjanStudioSchema;if(!S||location.pathname.endsWith('/editorial.html'))return;
const params=new URLSearchParams(location.search),isPreview=params.get('finjan-studio-preview')==='1'&&parent!==window,token=params.get('studio-token')||'';
const original=new WeakMap();let current={},theme=null,queued=false,selected='',selectMode=true,lastInventory='',scrollKey='';
const style=document.createElement('style');style.textContent='[data-finjan-studio-hide="1"]{display:none!important}'+(isPreview?'[data-fs-pick]{cursor:crosshair!important}[data-fs-pick]:hover{outline:2px dashed #c49a60!important;outline-offset:2px!important}[data-fs-selected]{outline:3px solid #c49a60!important;outline-offset:3px!important}iframe{pointer-events:none!important}':'');document.head.append(style);
const emit=(type,extra={})=>{if(isPreview)parent.postMessage({type,token,...extra},location.origin)};
function apply(){
 queued=false;const lang=document.documentElement.lang==='en'?'en':'ar';if(theme&&document.documentElement.dataset.theme!==theme)document.documentElement.dataset.theme=theme;
 let errors={};if(document.body.dataset.page==='index'){try{if(!window.FinjanHomeManager)errors.home='renderer unavailable';else{window.FinjanHomeManager.apply(current);errors=window.FinjanHomeManager.errors?.()||{}}}catch(e){errors.home=e.message||'render failed';console.warn('Finjan homepage settings unavailable',e)}}
 const inventory={};let selectedNode=null;const priority=new WeakMap();try{window.FinjanHeaderManager?.apply(current,lang,document.documentElement.dataset.theme==='light'?'light':'dark')}catch(e){console.warn('Finjan header settings unavailable',e)}
 if(isPreview){document.querySelectorAll('[data-fs-pick],[data-fs-selected]').forEach(n=>{n.removeAttribute('data-fs-pick');n.removeAttribute('data-fs-selected')})}
 for(const f of S.fields){
  if(f.module==='home'&&document.body.dataset.page!=='index')continue;
  if(f.type==='text'&&!f.key.endsWith('_'+lang))continue;if(f.lang&&f.lang!==lang)continue;if(f.theme&&f.theme!==document.documentElement.dataset.theme)continue;
  const nodes=[...document.querySelectorAll(f.selector)];
  for(const n of nodes){
   if(f.managed){/* Header manager handles these fields without rewriting DOM text. */}
   else if(f.type==='bool'){
    if(current[f.key]===true)n.setAttribute('data-finjan-studio-hide','1');else n.removeAttribute('data-finjan-studio-hide');
   }else{
    if(!original.has(n))original.set(n,{text:n.textContent,last:null});
    const state=original.get(n);if(state.last!==null&&n.textContent!==state.last)state.text=n.textContent;
    const next=current[f.key]||state.text;if(n.textContent!==next)n.textContent=next;state.last=next;
   }
   if(isPreview&&selectMode){const rank=f.preferred?3:f.managed?1:2;if(!priority.has(n)||rank>priority.get(n)){n.setAttribute('data-fs-pick',f.key);priority.set(n,rank)}if(selected===f.key){n.setAttribute('data-fs-selected','1');selectedNode=n}}
  }
  if(isPreview){const n=nodes[0];inventory[f.key]={count:nodes.length,visible:!!n&&n.getClientRects().length>0,original:f.type==='text'&&n?(original.get(n)?.text||'').slice(0,500):null}}
 }
 if(scrollKey){if(selectedNode&&selected===scrollKey&&selectedNode.getClientRects().length)selectedNode.scrollIntoView({block:'center',inline:'nearest',behavior:'auto'});scrollKey=''}
 if(isPreview){const json=JSON.stringify({inventory,errors});if(json!==lastInventory){lastInventory=json;emit('finjan-studio-inventory',{fields:inventory,errors,lang,page:document.body.dataset.page||''})}}
}
function schedule(){if(!queued){queued=true;requestAnimationFrame(apply)}}
function set(data){current=S.clean(data);schedule()}
window.addEventListener('resize',schedule,{passive:true});setInterval(()=>{if(current.breaking_items?.length||current.updates_items?.length)schedule()},30000);
const observer=new MutationObserver(schedule);observer.observe(document.body,{childList:true,subtree:true,characterData:true});observer.observe(document.documentElement,{attributes:true,attributeFilter:['data-theme','lang']});
if(isPreview){
 window.addEventListener('message',e=>{if(e.origin!==location.origin||e.source!==parent||e.data?.token!==token||e.data?.type!=='finjan-studio-draft')return;const msg=e.data;theme=['dark','light'].includes(msg.theme)?msg.theme:null;selected=S.fields.some(f=>f.key===msg.selected)?msg.selected:'';selectMode=msg.selectMode!==false;if(msg.reveal===true)scrollKey=selected;set(msg.data)});
 document.addEventListener('click',e=>{
  const target=e.target instanceof Element?e.target:null;if(!target)return;
  if(target.closest('site-header button.menu,site-header .fs-submenu summary'))return;
  e.preventDefault();e.stopImmediatePropagation();
  if(!selectMode)return;
  const pick=target.closest('[data-fs-pick]');
  if(pick)emit('finjan-studio-pick',{key:pick.getAttribute('data-fs-pick')});
 },true);
 document.addEventListener('submit',e=>{e.preventDefault();e.stopImmediatePropagation()},true);
 document.addEventListener('keydown',e=>{if((e.key==='Enter'||e.key===' ')&&e.target instanceof Element&&e.target.closest('a,button,input,textarea,select,form')){e.preventDefault();e.stopImmediatePropagation()}},true);
 emit('finjan-studio-ready');schedule();return
}
(async()=>{for(let i=0;i<100&&!window.FinjanAuth;i++)await new Promise(r=>setTimeout(r,150));const A=window.FinjanAuth;if(!A)return;await A.ready;try{const {data,error}=await A.client.rpc('finjan_studio_public');if(!error)set(data)}catch{/* Retain public defaults if unavailable. */}})();
})();

