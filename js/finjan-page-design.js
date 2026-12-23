(()=>{'use strict';
const E=(tag,cls,txt)=>{const n=document.createElement(tag);if(cls)n.className=cls;if(txt!==undefined)n.textContent=txt;return n};
const paths={hero:'M3 4h18v16H3z M3 9h18 M7 14h4 M7 17h8',grid:'M3 3h8v8H3z M13 3h8v8h-8z M3 13h8v8H3z M13 13h8v8h-8z',text:'M4 5h16 M12 5v14 M8 19h8',palette:'M12 3a9 9 0 1 0 0 18h1a2 2 0 0 0 2-2c0-1-1-2 0-3s2 0 3 0a3 3 0 0 0 3-3 9 9 0 0 0-9-10z M7 10h.01 M10 6h.01 M15 7h.01 M18 11h.01',image:'M3 3h18v18H3z M3 17l6-6 4 4 3-3 5 5 M15 7h.01',eye:'M2 12s4-7 10-7 10 7 10 7-4 7-10 7-10-7-10-7z M12 9a3 3 0 1 0 0 6 3 3 0 0 0 0-6',list:'M8 6h13 M8 12h13 M8 18h13 M3 6h.01 M3 12h.01 M3 18h.01',book:'M12 6c-3-3-7-3-10-2v16c4-1 7-1 10 2 3-3 6-3 10-2V4c-3-1-7-1-10 2z M12 6v16',link:'M10 13a4 4 0 0 0 6 0l4-4a4 4 0 0 0-6-6l-2 2 M14 11a4 4 0 0 0-6 0l-4 4a4 4 0 0 0 6 6l2-2',play:'M4 4h16v16H4z M10 8l6 4-6 4z',stack:'M4 4h14v12H4z M8 20h12V8',phone:'M7 2h10v20H7z M11 18h2',tablet:'M5 2h14v20H5z M11 19h2',desktop:'M2 3h20v14H2z M12 17v4 M8 21h8',order:'M8 6h13 M8 12h13 M8 18h13 M3 4v16 M1 6l2-2 2 2 M1 18l2 2 2-2',space:'M4 3v18 M20 3v18 M7 12h10 M10 9l-3 3 3 3 M14 9l3 3-3 3',expand:'M3 9V3h6 M15 3h6v6 M21 15v6h-6 M9 21H3v-6',check:'M5 12l4 4L19 6'};
function icon(name){if(!document.createElementNS)return E('span','pd-icon-fallback','◆');const ns='http://www.w3.org/2000/svg',svg=document.createElementNS(ns,'svg'),p=document.createElementNS(ns,'path');svg.setAttribute('viewBox','0 0 24 24');svg.setAttribute('width','21');svg.setAttribute('height','21');svg.setAttribute('fill','none');svg.setAttribute('stroke','currentColor');svg.setAttribute('stroke-width','1.65');svg.setAttribute('stroke-linecap','round');svg.setAttribute('stroke-linejoin','round');svg.setAttribute('aria-hidden','true');p.setAttribute('d',paths[name]||paths.grid);svg.append(p);return svg}
function button(name,label,fn,active=false,field=false){
 const b=E('button',field?'ve-field-item'+(active?' ve-selected':''):'ve-choice'+(active?' ve-active':''));
 b.type='button';b.title=label;b.setAttribute('aria-label',label);b.setAttribute('aria-pressed',String(active));b.append(icon(name),E('span',field?'ve-field-title':'',label));b.onclick=fn;return b
}
function decorate(parent){
 const children=Array.from(parent.children),nav=children.find(n=>n.classList.contains('ve-fields'));if(!nav)return;
 const head=E('div','ve-panel-head'),scroll=E('div','ve-inspector-scroll'),details=E('div','ve-details');
 const heading=children.find(n=>n.tagName.toLowerCase()==='h2');if(heading)head.append(heading);
 const selected=nav.children.length&&Array.from(nav.children).find(n=>n.classList.contains('ve-selected'));
 if(selected)details.append(E('h3','',selected.title));
 for(const child of children)if(child!==heading&&child!==nav)details.append(child);
 scroll.append(nav,details);parent.append(head,scroll);parent.classList.toggle('ve-inspector',true);
 for(const label of parent.querySelectorAll?.('label.vcm-field')||[]){
  label.classList.toggle('ve-property-label',true);
  const first=label.firstChild;if(!first||first.nodeType!==3||!first.textContent.trim())continue;
  const input=label.querySelector('input,select,textarea'),type=input?.type;
  const glyph=type==='color'?'palette':type==='checkbox'?'eye':type==='number'?'space':input?.tagName==='SELECT'?'list':'text';
  const row=E('span','pd-field-label');row.append(icon(glyph),document.createTextNode(first.textContent));label.replaceChild(row,first)
 }
}
function tabs(parent,items,active,change){const nav=E('nav','ve-fields pd-tabs');nav.setAttribute('aria-label','Page design tools');for(const [id,label,glyph] of items)nav.append(button(glyph,label,()=>change(id),active===id,true));parent.append(nav);return nav}
const sizes={desktop:[1440,900],tablet:[768,1024],phone:[390,844]};
function preview(parent,frame,opts={}){
 const toolbar=E('div','ve-toolbar pd-devices'),stage=E('div','pd-stage'),canvas=E('div','pd-canvas'),meta=E('small','ve-frame-caption'),toggle=E('div','ve-control-group');
 const tr=opts.t||((a,b)=>a);let mode='desktop',on=false,ro,expanded=false,fitMode=true;
 const expand=button('expand',tr('توسيع المعاينة','Expand preview'),()=>{expanded=!expanded;opts.root?.classList.toggle('pd-expanded',expanded);expand.setAttribute('aria-pressed',String(expanded));const label=expand.querySelector?.('span');if(label)label.textContent=expanded?tr('إظهار الأدوات','Show tools'):tr('توسيع المعاينة','Expand preview');fit()});
 const fitButton=button('space',tr('ملاءمة العرض','Fit width'),()=>{fitMode=!fitMode;fitButton.setAttribute('aria-pressed',String(fitMode));fitButton.classList.toggle('ve-active',fitMode);fit()},true);
 toolbar.append(toggle,fitButton,meta);if(opts.root)toolbar.append(expand);stage.append(canvas);parent.append(stage);canvas.append(frame);(opts.root||parent).append(toolbar);toolbar.hidden=true;
 function fit(){if(!on)return;const [w,h]=sizes[mode],width=stage.clientWidth||w, scale=fitMode?Math.min(1,Math.max(.01,(width-24)/w)):1;frame.style.width=w+'px';frame.style.height=h+'px';frame.style.transform='scale('+scale+')';frame.style.transformOrigin='top left';canvas.style.width=Math.ceil(w*scale)+'px';canvas.style.height=Math.ceil(h*scale)+'px';meta.textContent=w+' × '+h+' · '+Math.round(scale*100)+'%'}
 function paint(){toggle.replaceChildren();for(const [k,label] of [['desktop',tr('كمبيوتر','Desktop')],['tablet',tr('تابلت','Tablet')],['phone',tr('هاتف','Phone')]])toggle.append(button(k,label,()=>{mode=k;paint();fit()},mode===k));fit()}
 function enable(active){if(on===active)return;on=active;if(!active){expanded=false;opts.root?.classList.toggle('pd-expanded',false);expand.setAttribute('aria-pressed','false');const label=expand.querySelector?.('span');if(label)label.textContent=tr('توسيع المعاينة','Expand preview')}
 toolbar.hidden=!active;stage.classList.toggle('ve-stage',active);canvas.classList.toggle('ve-canvas',active);parent.classList.toggle('ve-browser',active);Array.from(parent.children).filter(n=>n!==stage).forEach(n=>n.classList.toggle('ve-frame-top',active));if(opts.sizeSelect)opts.sizeSelect.hidden=active;frame.classList.toggle('ve-frame',active);frame.classList.toggle('pd-frame-active',active);
 if(active){paint();if(typeof ResizeObserver!=='undefined'){ro=new ResizeObserver(fit);ro.observe(stage)}typeof requestAnimationFrame!=='undefined'&&requestAnimationFrame(fit)}else{ro?.disconnect();ro=null;frame.style.transform='';frame.style.transformOrigin='';frame.style.height='';frame.style.width=opts.sizeSelect?.value||'100%';canvas.style.width='';canvas.style.height=''}}
 return {enable,resize:fit,destroy(){ro?.disconnect();ro=null}};
}
window.FinjanPageDesign={icon,button,tabs,preview,decorate};
})();
