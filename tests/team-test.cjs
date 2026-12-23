const vm=require('vm'),fs=require('fs'),assert=require('assert/strict');
let focus=null;
class El{
 constructor(tag){this.tagName=tag;this.children=[];this.style={setProperty(k,v){this[k]=v}};this.dataset={};this.attrs={};this.className='';this.textContent='';this.events={};this._value='';this.classList={contains:c=>this.className.split(' ').includes(c),toggle:(c,on)=>{const s=new Set(this.className.split(' '));on??=!s.has(c);on?s.add(c):s.delete(c);this.className=[...s].join(' ')},add:c=>this.classList.toggle(c,true),remove:c=>this.classList.toggle(c,false)}}
 get firstChild(){return this.children[0]}get firstElementChild(){return this.children[0]}get lastChild(){return this.children.at(-1)}get lastElementChild(){return this.children.at(-1)}get value(){return this._value}set value(v){this._value=v}get isConnected(){return true}
 append(...ns){for(const n of ns){if(n.tagName==='fragment'){this.append(...n.children);continue}if(n.parent)n.parent.children=n.parent.children.filter(c=>c!==n);this.children.push(n);n.parent=this}}
 prepend(n){this.append(n);this.children.unshift(this.children.pop())}replaceChildren(...ns){for(const n of this.children)n.parent=null;this.children=[];this.append(...ns)}
 addEventListener(n,f){this.events[n]=f}setAttribute(k,v){this.attrs[k]=v}focus(){focus=this}scrollIntoView(){}showModal(){this.open=true}close(){this.open=false;this.events.close?.()}remove(){if(this.parent)this.parent.children=this.parent.children.filter(x=>x!==this)}contains(n){return n===this||this.children.some(c=>c.contains(n))}
 matches(s){if(s.startsWith('.'))return this.classList.contains(s.slice(1));const m=s.match(/^\[data-([a-z-]+)(?:="([^"]+)")?\]$/);if(m){const k=m[1].replace(/-([a-z])/g,(_,x)=>x.toUpperCase());return m[2]===undefined?this.dataset[k]!==undefined:String(this.dataset[k])===m[2]}return this.tagName===s}
 closest(s){return this.matches(s)?this:this.parent?.closest(s)}querySelectorAll(s){return this.children.flatMap(n=>[...(s.split(',').some(q=>n.matches(q.trim()))?[n]:[]),...n.querySelectorAll(s)])}querySelector(s){return this.querySelectorAll(s)[0]||null}getBoundingClientRect(){return {height:100,width:600}}
}

const stored=new Map();
async function run(role){
 const host=new El('main'),calls=[],users=[{id:'owner',email:'owner@example.com',role:'owner'}];
 const context={document:{documentElement:{lang:'ar',dataset:{}},getElementById:()=>host,createElement:t=>new El(t)},localStorage:{getItem:k=>stored.get(k)||null,setItem:(k,v)=>stored.set(k,v)},confirm:()=>true,alert:()=>{},setTimeout,clearTimeout,addEventListener(){},FinjanStudioSchema:{clean:x=>x||{},fields:[]}};
 context.window=context;El.prototype.checkValidity=function(){return this.value.includes('@')};
 context.FinjanAuth={ready:Promise.resolve(),user:{id:role,email:role+'@example.com'},client:{auth:{onAuthStateChange(){}},async rpc(fn,args){calls.push(fn);let data=null;
 if(fn==='finjan_site_manager_check')data=role!=='visitor';
 if(fn==='finjan_editorial_owner_check')data=role==='owner';
 if(fn==='finjan_studio_read')data={draft:{},published:{},revision:0,published_revision:0};
 if(fn==='finjan_editorial_team_list')data=structuredClone(users);
 if(fn==='finjan_editorial_team_grant'){users.push({id:'editor',email:args.p_email,role:'editor'});data=structuredClone(users)}
 if(fn==='finjan_editorial_team_revoke'){assert.equal(args.p_user_id,'editor');users.splice(1);data=structuredClone(users)}
 return {data,error:null}}}};
 vm.createContext(context);vm.runInContext(fs.readFileSync('v981/js/finjan-studio.js','utf8'),context);
 const wait=()=>new Promise(r=>setTimeout(r,0));await wait();await wait();
 const button=host.querySelector('[data-module="accounts"]');
 if(role==='owner'){assert(button);button.onclick();await wait();const f=host.querySelector('form');assert(f);f.querySelector('input').value='test@example.com';await f.onsubmit({preventDefault(){}});assert(host.querySelector('.team-revoke'));assert(calls.includes('finjan_editorial_team_grant'));await host.querySelector('.team-revoke').onclick();assert(!host.querySelector('.team-revoke'));assert(calls.includes('finjan_editorial_team_revoke'))}
 else {assert(!button);assert(!calls.includes('finjan_editorial_team_list'));if(role==='editor'){for(const m of ['articles','videos','header','home','footer','publish','history','library'])assert(host.querySelector('[data-module="'+m+'"]'),m)}else assert(host.querySelector('.gate'))}
}
(async()=>{for(const role of ['owner','editor','visitor'])await run(role);console.log('PASS owner add/revoke, editor all ordinary modules, visitor denied (mock RPC + DOM)')})().catch(e=>{console.error(e);process.exitCode=1});
