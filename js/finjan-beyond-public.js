(()=>{'use strict';
const M=window.FinjanBeyondModel,initial=window.FINJAN_INVESTIGATIVE,root=document.getElementById('finjan-investigative'),story=document.getElementById('story-root');if(!M||!initial||!root&&!story)return;
const q=new URLSearchParams(location.search),preview=q.get('beyond-preview')==='1'&&parent!==window,token=q.get('beyond-token')||'';
const E=(tag,cls,txt)=>{const e=document.createElement(tag);if(cls)e.className=cls;if(txt!==undefined)e.textContent=txt;return e};
const en=()=>document.documentElement.lang==='en',t=(ar,b)=>en()?b:ar,bi=v=>v?.[en()?'en':'ar']||v?.ar||v?.en||'';
let latest=null,archive;
function drawLibrary(c){if(!root)return;if(!archive){archive=E('section','fi-library');archive.id='finjan-investigative-library';root.after(archive)}archive.replaceChildren();archive.hidden=!c.settings.enabled||!c.files.length;if(archive.hidden)return;
 const header=E('div','fi-library-head'),h=E('h2','',t('جميع الملفات الصحفية','All investigations')),search=E('input');search.type='search';search.placeholder=t('ابحث في الملفات','Search investigations');search.setAttribute('aria-label',search.placeholder);header.append(h,search);const grid=E('div','fi-library-grid');archive.append(header,grid);
 const render=()=>{grid.replaceChildren();const term=search.value.trim().toLowerCase();const rows=c.files.filter(f=>!term||[f.title.ar,f.title.en,f.classification.ar,f.classification.en,f.description.ar,f.description.en].some(v=>v.toLowerCase().includes(term)));for(const f of rows){const card=E('article','fi-library-card'),a=E('a','','');a.href='investigation.html?id='+encodeURIComponent(f.id);if(f.cover){const im=E('img');im.src=f.cover;im.alt=bi(f.title);im.loading='lazy';a.append(im)}const copy=E('div','fi-library-copy');copy.append(E('small','',bi(f.classification)),E('h3','',bi(f.title)),E('p','',bi(f.description)));a.append(copy);card.append(a);grid.append(card)}if(!rows.length)grid.append(E('p','',t('لا توجد نتائج.','No matching investigations.')))};search.oninput=render;render();
}
function apply(c){if(!c||M.check(c))return false;latest=c;const data=M.convert(c,preview);window.FINJAN_INVESTIGATIVE=data;window.FinjanBeyondPreview=preview;if(root){let display=data;
 if(preview&&data.settings.enabled){
  const selector=window.FinjanInvestigativeModel?.select;
  const db={videos:[],articles:[],playlists:[],documents:[],charts:[],...window.FinjanInvestigativeModel?.read?.(),files:data.files,documents:data.documents||[],charts:data.charts||[]};
  const items=selector?selector(db,data.settings,true):data.files;
  if(!items.length){
   if(data.files.length&&(!selector||selector(db,{...data.settings,selection:'A'},true).length)){display={...data,settings:{...data.settings,selection:'A',ids:[],featuredId:''}}}
   else if(initial.previewFallback?.files?.length){
    const fallback=initial.previewFallback;
    display={...data,files:structuredClone(fallback.files),settings:{...data.settings,selection:'B',ids:[...fallback.settings.ids],featuredId:''}};
   }
  }
 }
 if(preview){window.FINJAN_INVESTIGATIVE=display;window.FINJAN_INVESTIGATIVE_PREVIEW=true}window.FinjanInvestigative?.render(root,display,preview);drawLibrary({...c,files:data.files})}if(story)window.FinjanStoryRefresh?.();return true}
if(preview){window.FinjanBeyondPreview=true;const lang=q.get('beyond-lang');if(['ar','en'].includes(lang)){document.documentElement.lang=lang;document.documentElement.dir=lang==='en'?'ltr':'rtl'}document.addEventListener('click',e=>{if(e.target.closest?.('a'))e.preventDefault()},true);window.addEventListener('message',e=>{if(e.origin!==location.origin||e.source!==parent||e.data?.type!=='finjan-beyond-draft'||e.data.token!==token||!token)return;apply(e.data.data)});parent.postMessage({type:'finjan-beyond-ready',token},location.origin);return}
(async()=>{for(let i=0;i<100&&!window.FinjanAuth;i++)await new Promise(r=>setTimeout(r,150));try{const A=window.FinjanAuth;if(!A)return;await A.ready;const {data,error}=await A.client.rpc('finjan_beyond_public');if(!error&&data)apply(data)}catch{}})();
new MutationObserver(()=>{if(latest&&root)drawLibrary({...latest,files:M.convert(latest).files})}).observe(document.documentElement,{attributes:true,attributeFilter:['lang']});
})();
