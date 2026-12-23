(()=>{'use strict';
const M=window.FinjanAboutModel,root=document.getElementById('finjan-story'),story=document.getElementById('story');if(!M||!root||!story)return;
const q=new URLSearchParams(location.search),token=q.get('about-token'),preview=q.get('about-preview')==='1'&&parent!==window&&!!token;
const defaults=M.defaults(),initialLang=document.documentElement.lang==='en'?'en':'ar';let latest,lang=initialLang;
const text=v=>v?.[lang]||v?.[lang==='ar'?'en':'ar']||'',E=(tag,cls)=>{const n=document.createElement(tag);if(cls)n.className=cls;return n};
const nodes=new Map([...story.querySelectorAll('.stage')].map(n=>[n.id,n]));
function put(el,value){if(el)el.textContent=text(value)}
function maybeText(parent,selector,value,tag='p',before=null){let n=parent.querySelector(selector);if(!n&&text(value)){n=E(tag);if(selector[0]==='.')n.className=selector.slice(1);if(before)parent.insertBefore(n,before);else parent.append(n)}if(n){put(n,value);n.hidden=!text(value)}return n}
function apply(c,language,chapter){if(!c||M.check(c))return false;latest=c;lang=preview&&['ar','en'].includes(language)?language:document.documentElement.lang==='en'?'en':'ar';if(preview){document.documentElement.lang=lang;document.documentElement.dir=lang==='en'?'ltr':'rtl'}root.dir=lang==='en'?'ltr':'rtl';root.style.direction=root.dir;root.classList.add('about-managed');
 const order=[...story.querySelectorAll('.stage')].map(s=>s.id).join(',');if(order!==c.chapters.map(x=>x.id).join(','))for(const x of c.chapters)story.append(nodes.get(x.id));
 for(const x of c.chapters){const s=nodes.get(x.id);if(!s)continue;s.hidden=!x.enabled;s.dataset.title=text(x.nav);s.dataset.enTitle=x.nav.en;const copy=s.querySelector('.copy');put(s.querySelector('.kicker'),x.kicker);
  const h=copy.querySelector(':scope > h1,:scope > h2');if(h&&x.id==='s8'){h.replaceChildren(document.createTextNode(text(x.headline)));const accent=E('span');put(accent,x.accent);if(text(x.accent))h.append(accent)}else if(h)put(h,x.headline);
  const old=[...copy.querySelectorAll(':scope > p:not(.note)')];const anchor=copy.querySelector('.roles,.stats,.value-stack,.note,.endline');for(let i=0;i<2;i++){const value=x['body'+(i+1)];let n=old[i];if(!n&&text(value)){n=E('p');copy.insertBefore(n,anchor||null)}if(n){put(n,value);n.hidden=!text(value)}}
  const img=s.querySelector('img');if(img){if(x.image){img.src=x.image;img.hidden=false}else{img.removeAttribute('src');img.hidden=true}img.alt=text(x.alt);img.style.objectFit=x.fit==='original'?'':x.fit;img.style.objectPosition=x.customFocus?x.focusX+'% '+x.focusY+'%':''}
  put(s.querySelector('.giant'),x.giant);put(s.querySelector('.scrollcue'),x.cue);
  s.classList.toggle('paper',x.theme==='paper'||x.theme==='original'&&['s2','s3','s5'].includes(x.id));s.classList.toggle('dark',x.theme==='dark'||x.theme==='original'&&!['s2','s3','s5'].includes(x.id));
  if(x.duration)s.style.setProperty('--about-desktop-duration',x.duration+'svh');else s.style.removeProperty('--about-desktop-duration');if(x.mobileDuration)s.style.setProperty('--about-mobile-duration',x.mobileDuration+'svh');else s.style.removeProperty('--about-mobile-duration')
 }
 const roles=root.querySelector('.roles');roles.replaceChildren();for(const r of c.roles){const n=E('div','role');put(n,r);roles.append(n)}
 const stats=root.querySelector('.stats');stats.replaceChildren();for(const r of c.stats){const n=E('div','stat'),strong=E('strong'),small=E('small');strong.dataset.n=String(r.value);strong.textContent=r.year?String(r.value):new Intl.NumberFormat('en-US').format(r.value);if(r.year)strong.setAttribute('data-year','');put(small,r.label);n.append(strong,small);stats.append(n)}
 const values=root.querySelector('.value-stack');values.replaceChildren();for(const r of c.values){const n=E('div','value'),h=E('h2'),p=E('p');put(h,r.title);put(p,r.text);n.append(h,p);values.append(n)}
 put(root.querySelector('.note'),c.note);const link=root.querySelector('.endline');put(link,c.endLabel);link.href=c.endLink;link.setAttribute('aria-label',text(c.endLabel));
 const s=c.settings;root.classList.toggle('about-custom-colors',s.customColors);for(const [k,v] of Object.entries({accent:s.accent,'paper-text':s.paperText,'dark-text':s.darkText,'paper-top':s.paperTop,'paper-bottom':s.paperBottom,'dark-top':s.darkTop,'dark-bottom':s.darkBottom}))root.style.setProperty('--about-'+k,v);root.classList.toggle('about-no-grain',!s.grain);root.classList.toggle('about-no-nav',!s.showNav);root.classList.toggle('about-no-controls',!s.showControls);root.classList.toggle('about-no-progress',!s.showProgress);
 window.FinjanAboutMotion?.refresh(s);if(preview&&chapter&&nodes.get(chapter)&&!nodes.get(chapter).hidden)nodes.get(chapter).scrollIntoView({behavior:'instant'});return true
}
if(preview){document.addEventListener('click',e=>{if(e.target.closest?.('a'))e.preventDefault()},true);window.addEventListener('message',e=>{if(e.origin===location.origin&&e.source===parent&&e.data?.token===token&&e.data.type==='finjan-about-draft')apply(e.data.data,e.data.lang,e.data.reveal)});parent.postMessage({type:'finjan-about-ready',token},location.origin);return}
(async()=>{for(let i=0;i<100&&!window.FinjanAuth;i++)await new Promise(r=>setTimeout(r,150));try{const A=window.FinjanAuth;if(!A)return;await A.ready;const {data,error}=await A.client.rpc('finjan_about_public');if(!error&&data)apply(data)}catch{}})();
new MutationObserver(()=>{if(latest)apply(latest)}).observe(document.documentElement,{attributes:true,attributeFilter:['lang']});
})();
