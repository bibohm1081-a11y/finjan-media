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
let draft={}, published={}, changes=[],picker;
ctx.FinjanMediaLibrary={pick(o){picker=o;return {destroy(){}}}};
const editor=ctx.FinjanVisualEditor.mount({host:body,initialModule:'header',fixedModule:true,lang:'ar',getDraft:()=>draft,getPublished:()=>published,getRevision:()=>({draft:2,published:1}),status:new Element('p'),onSave(){},onPublish(){},onChange(key,v){changes.push([key,v]);if(v===undefined)delete draft[key];else draft[key]=v;editor.refresh()}});
function all(n,p){return [...(p(n)?[n]:[]),...n.children.flatMap(c=>all(c,p))]}
const find=p=>all(body,p)[0];
const choose=find(n=>n.textContent==='رفع أو اختيار شعار');assert.ok(choose);choose.dispatch('click');assert.ok(picker);
picker.onSelect('https://example.test/new.png');assert.equal(draft.header_logo_dark,'https://example.test/new.png');
const mode=find(n=>n.attrs['aria-label']==='نسخة المعاينة');mode.value='published';mode.dispatch('change');assert.equal(find(n=>n.textContent==='رفع أو اختيار شعار').disabled,true);
assert.equal(all(body,n=>n.className.startsWith('ve-choice')&&n.textContent==='الرئيسية').length,0);
editor.destroy();console.log('PASS: dedicated header editor starts on logo; media selection changes draft only and published mode is read-only.');
