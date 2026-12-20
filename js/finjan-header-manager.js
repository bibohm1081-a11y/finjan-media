(()=>{'use strict';
const S=globalThis.FinjanStudioSchema;if(!S)return;
const defaults={breaking:{enabled:true,speed:50,items:[]},updates:{enabled:true,speed:30,items:[]},order:'breaking'};
function tickerConfig(data,lang,now=Date.now()){
 const c={order:data.header_ticker_order||'breaking'};
 for(const k of ['breaking','updates']){
  c[k]={enabled:data[k+'_hide']!==true,speed:data[k+'_speed']||defaults[k].speed,label:data[k+'_label_'+lang]||'',items:(data[k+'_items']||[]).filter(r=>(!r.start||Date.parse(r.start)<=now)&&(!r.end||Date.parse(r.end)>now)).map(r=>({title:r[lang]||r.ar||r.en,url:r.url||''}))};
 }
 return c;
}
function screen(w){return w<=600?'phone':w<=1050?'tablet':'desktop'}
const remembered=new WeakMap();
function apply(data,lang,theme){
 const host=document.querySelector('site-header');if(!host)return;
 const safe=S.clean(data);let state=remembered.get(host);if(!state){state={navs:new Map(),logo:null,signature:null,subSignature:null,css:null};remembered.set(host,state)}
 const h=host.querySelector('.header'),nav=host.querySelector('#navigation'),img=host.querySelector('.brand img');
 if(img){if(!state.logo||state.logo.node!==img)state.logo={node:img,src:img.getAttribute('src'),last:null};const r=state.logo;if(r.last!==null&&img.getAttribute('src')!==r.last)r.src=img.getAttribute('src');const src=safe['header_logo_'+theme]||r.src;if(src&&img.getAttribute('src')!==src)img.setAttribute('src',src);r.last=src}
 if(nav){
  for(const key of S.NAV){const a=nav.querySelector('a[data-finjan-nav="'+key+'"]')||nav.querySelector('a[href="'+key+'.html"]');if(a){a.dataset.finjanNav=key;state.navs.set(key,a)}}
  const subs=safe.header_submenus||[],signature=JSON.stringify([subs,lang]);if(state.subSignature!==signature){
   for(const wrapper of nav.querySelectorAll('.fs-nav-group')){const a=wrapper.querySelector('a[data-finjan-nav]');if(a)wrapper.replaceWith(a);else wrapper.remove()}
   for(const key of S.NAV){const a=state.navs.get(key),rows=subs.filter(x=>x.parent===key);if(!a||!rows.length||!a.isConnected)continue;const box=document.createElement('div');box.className='fs-nav-group';box.dataset.navGroup=key;a.replaceWith(box);box.append(a);const drop=document.createElement('details');drop.className='fs-submenu';const summary=document.createElement('summary');summary.textContent='▾';summary.setAttribute('aria-label',lang==='ar'?'قائمة فرعية':'Submenu');const list=document.createElement('div');list.className='fs-submenu-list';for(const r of rows){const sub=document.createElement('a');sub.textContent=r[lang]||r.ar||r.en;sub.href=r.url;sub.rel='noopener noreferrer';list.append(sub)}drop.append(summary,list);box.append(drop);summary.addEventListener('click',e=>e.stopPropagation());}
   state.subSignature=signature;
  }
  const order=safe['header_nav_'+screen(window.innerWidth)]||S.NAV;
  for(const [i,k] of order.entries()){const a=state.navs.get(k);if(!a||!a.isConnected)continue;const href=safe['header_link_'+k]||k+'.html';if(a.getAttribute('href')!==href)a.setAttribute('href',href);const target=a.closest('.fs-nav-group')||a;if(target.style.order!==String(i))target.style.order=String(i)}
  const editorial=nav.querySelector('[data-finjan-editorial-nav]');if(editorial&&editorial.style.order!=='99')editorial.style.order='99';
 }
 const tools=host.querySelector('.header-tools'),toolOrder=safe['header_tools_'+screen(window.innerWidth)];if(tools){for(const [key,sel] of [['search','.search-toggle'],['language','.language-toggle'],['theme','.theme-toggle'],['notifications','.fh-bell'],['profile','.profile-toggle'],['menu','.menu']]){const node=tools.querySelector(sel);if(node){const rank=toolOrder?String(toolOrder.indexOf(key)*2):'';if(node.style.order!==rank)node.style.order=rank}}const divider=tools.querySelector('.tools-divider');if(divider){const rank=toolOrder?String(toolOrder.indexOf('language')*2+1):'';if(divider.style.order!==rank)divider.style.order=rank}}
 const ticker=tickerConfig(safe,lang);const sig=JSON.stringify(ticker);
 if(state.signature!==sig&&typeof host.finjanSetNews==='function'){host.finjanSetNews(ticker);state.signature=sig}
 if(!state.css){const style=document.createElement('style');style.id='finjan-header-custom';document.head.append(style);state.css=style}
 let css='site-header .news-item[href]{color:inherit;text-decoration:none}site-header .news-item[href]:hover{text-decoration:underline}site-header .fs-nav-group{display:flex;align-items:center;gap:3px;position:relative}site-header .fs-submenu{position:relative}site-header .fs-submenu summary{cursor:pointer;list-style:none;color:inherit;padding:3px}site-header .fs-submenu-list{position:absolute;inset-inline-end:0;top:100%;z-index:50;background:var(--panel-bg,#16212d);color:var(--page-ink,#fff);padding:8px;border:1px solid var(--line,#46525d);border-radius:8px;min-width:160px;box-shadow:0 8px 20px #0005}site-header .fs-submenu-list a{display:block;padding:8px 10px;white-space:normal}@media(max-width:1050px){site-header .fs-nav-group{justify-content:center;flex-wrap:wrap}site-header .fs-submenu-list{position:static}}';
 const rule=(sel,props)=>{if(props.length)css+=sel+'{'+props.join(';')+'}'};const prop=(k,property,unit='')=>safe[k]!==undefined?property+':'+safe[k]+unit+'!important':null;
 for(const [device,query] of [['desktop','(min-width:1051px)'],['tablet','(min-width:601px) and (max-width:1050px)'],['phone','(max-width:600px)']]){if(safe['header_logo_'+device])css+='@media '+query+'{site-header .brand img{width:'+safe['header_logo_'+device]+'px!important;max-width:100%!important}}'}
 if(safe.header_logo_align)rule('site-header .brand',['justify-self:'+safe.header_logo_align+'!important']);
 const dimensions=[prop('header_gap','gap','px'),prop('header_height','min-height','px')].filter(Boolean);rule('site-header .header-inner',dimensions);
 if(safe.header_unsticky)rule('site-header',['position:relative!important']);
 if(safe.header_no_motion)rule('site-header .header,site-header .news-tickers',['transition:none!important']);
 if(safe.header_solid_scroll){for(const [t,def] of [['dark','#13100E'],['light','#FFFCF8']])rule('html[data-theme="'+t+'"] site-header.header-moving .header',['background:'+(safe['header_color_'+t]||def)+'!important','backdrop-filter:none!important'])}
 for(const t of ['dark','light'])if(safe['header_color_'+t])rule('html[data-theme="'+t+'"] site-header .header',['background:'+safe['header_color_'+t]+'!important']);
 if(safe.header_color_border)rule('site-header .header',[prop('header_color_border','border-bottom-color')]);
 for(const key of ['search','language','theme'])if(safe['header_hide_'+key])rule('site-header .header-tools .'+key+'-toggle',['display:none!important']);
 if(safe.header_hide_notifications)rule('site-header .header-tools .fh-bell',['display:none!important']);
 for(const k of ['breaking','updates']){
  const bar='site-header .news-bar.'+k;rule(bar,[prop(k+'_background','background'),prop(k+'_foreground','color')].filter(Boolean));rule(bar+' .news-label',[prop(k+'_label_bg','background'),prop(k+'_label_fg','color')].filter(Boolean));if(safe[k+'_paused'])rule(bar+' .news-track',['animation-play-state:paused!important']);
 }
 if(state.css.textContent!==css)state.css.textContent=css;
}
globalThis.FinjanHeaderManager={apply,tickerConfig,screen};
})();
