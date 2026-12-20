// Lightweight DOM/protocol test; no live account or database, nor visual rendering.
const assert=require('node:assert/strict'),vm=require('node:vm'),fs=require('node:fs'),path=require('node:path');
class Element{
 constructor(tag){this.tagName=tag;this.children=[];this.attrs={};this.style={};this.dataset={};this.handlers={};this.className='';this.textContent='';this.clientWidth=760;this.value='';this.classList={toggle:(c,on)=>{const x=new Set(this.className.split(/\s+/).filter(Boolean));on??=!x.has(c);on?x.add(c):x.delete(c);this.className=[...x].join(' ')},remove:c=>this.classList.toggle(c,false)};if(tag==='iframe'){this.contentWindow={messages:[],postMessage:(msg,origin)=>this.contentWindow.messages.push({msg,origin})}}}
 append(...items){for(const item of items){item.parent=this;this.children.push(item)}}replaceChildren(...items){this.children=[];this.append(...items)}get lastChild(){return this.children.at(-1)}
 setAttribute(k,v){this.attrs[k]=v}addEventListener(n,f){this.handlers[n]=f}dispatch(n){this.handlers[n]?.({target:this})}focus(){}scrollIntoView(){}remove(){if(this.parent)this.parent.children=this.parent.children.filter(x=>x!==this)}
}
const body=new Element('body'),html=new Element('html');html.dataset.theme='dark';const listeners={};
const ctx={document:{documentElement:html,createElement:t=>new Element(t)},location:{href:'https://example.test/finjan/editorial.html',origin:'https://example.test'},URL,structuredClone,crypto:{randomUUID:()=>String(Math.random())},setTimeout,clearTimeout,ResizeObserver:class{observe(){}disconnect(){}},console,addEventListener:(n,f)=>listeners[n]=f,removeEventListener:(n)=>delete listeners[n]};ctx.window=ctx;ctx.globalThis=ctx;vm.createContext(ctx);
const schema=path.resolve(__dirname,'../../current/js/finjan-studio-schema.js');
const fallback=path.resolve(__dirname,'fixtures/finjan-studio-schema.js');
vm.runInContext(fs.readFileSync(fs.existsSync(fallback)?fallback:schema,'utf8'),ctx);vm.runInContext(fs.readFileSync(path.resolve(__dirname,'../js/finjan-visual-editor.js'),'utf8'),ctx);
let draft={videos_ar:'مسودة'},published={videos_ar:'منشور'},changes=[];
const editor=ctx.FinjanVisualEditor.mount({host:body,initialModule:'home',lang:'ar',getDraft:()=>draft,getPublished:()=>published,getRevision:()=>({draft:2,published:1}),status:new Element('p'),onSave(){},onPublish(){},onChange(key,v){changes.push([key,v]);if(v===undefined)delete draft[key];else draft[key]=v;editor.refresh()}});
function all(n,p){return [...(p(n)?[n]:[]),...n.children.flatMap(c=>all(c,p))]}
const find=p=>all(body,p)[0],iframe=()=>find(n=>n.tagName==='iframe'),control=label=>find(n=>n.attrs['aria-label']===label);
function event(type,data,frame=iframe(),token=new URL(frame.src).searchParams.get('studio-token'),origin=ctx.location.origin){listeners.message({origin,source:frame.contentWindow,data:{type,token,...data}})}
let f=iframe();assert.equal(new URL(f.src).pathname,'/finjan/index.html');
event('finjan-studio-ready',{},f,'wrong-token');assert.equal(f.contentWindow.messages.length,0);
event('finjan-studio-ready',{},f);assert.equal(f.contentWindow.messages.at(-1).msg.data.videos_ar,'مسودة');
event('finjan-studio-pick',{key:'videos_ar'},f);
let inp=find(n=>n.id==='field-videos_ar');assert.equal(inp.value,'مسودة');inp.value='تجربة';inp.dispatch('input');assert.equal(draft.videos_ar,'تجربة');assert.equal(f.contentWindow.messages.at(-1).msg.data.videos_ar,'تجربة');
const mode=control('نسخة المعاينة');mode.value='published';mode.dispatch('change');assert.equal(f.contentWindow.messages.at(-1).msg.data.videos_ar,'منشور');assert.equal(find(n=>n.id==='field-videos_ar').disabled,true);
mode.value='original';mode.dispatch('change');assert.equal(Object.keys(f.contentWindow.messages.at(-1).msg.data).length,0);
mode.value='draft';mode.dispatch('change');assert.equal(f.contentWindow.messages.at(-1).msg.data.videos_ar,'تجربة');
find(n=>n.tagName==='button'&&n.textContent==='هاتف').dispatch('click');assert.equal(f.style.width,'390px');assert.equal(f.style.height,'844px');
const page=control('صفحة المعاينة');page.value='contact.html';page.dispatch('change');const next=iframe();assert.notEqual(next,f);assert.equal(new URL(next.src).pathname,'/finjan/contact.html');event('finjan-studio-ready',{},f);assert.equal(next.contentWindow.messages.length,0);event('finjan-studio-ready',{},next);assert.equal(next.contentWindow.messages.at(-1).msg.data.videos_ar,'تجربة');
event('finjan-studio-pick',{key:'tagline_ar'},next);assert.ok(find(n=>n.id==='field-tagline_ar'));editor.destroy();assert.equal(body.children.length,0);assert.equal(listeners.message,undefined);
console.log('PASS: preview handshake/token, draft editing, published/original isolation, phone size, page switch, cross-module selection, cleanup.');
