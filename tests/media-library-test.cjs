const assert=require('node:assert/strict'),vm=require('node:vm'),fs=require('node:fs'),path=require('node:path');
class Elem{
 constructor(tag){this.tagName=tag;this.children=[];this.className='';this.value='';this.handlers={};this.attrs={};this.classList={toggle:(c,on)=>{}}}
 append(...nodes){for(const x of nodes){x.parent=this;this.children.push(x);if(this.tagName==='select'&&this.children.length===1)this.value=x.value}}
 replaceChildren(...nodes){this.children=[];this.append(...nodes)}
 setAttribute(k,v){this.attrs[k]=v}
 addEventListener(k,v){this.handlers[k]=v}
 remove(){if(this.parent)this.parent.children=this.parent.children.filter(x=>x!==this)}
 get options(){return this.children}
 showModal(){this.open=true}
 close(){this.open=false}
}
const root=new Elem('main'),body=new Elem('body'),files=[],edits=[],path1='11111111-1111-4111-8111-111111111111.png',path2='22222222-2222-4222-8222-222222222222.mp4';
const A={user:{id:'manager'},client:{storage:{from:b=>{assert.equal(b,'finjan-studio-media');return {getPublicUrl:p=>({data:{publicUrl:'https://example.supabase.co/storage/v1/object/public/'+b+'/'+p}}),upload:async(p,f,o)=>{assert.equal(o.upsert,false);files.push({path:p,title:'',archived:false,bytes:f.size,created_at:new Date().toISOString()});return {data:{path:p}}}}}},rpc:async(fn,a)=>{
 if(fn==='finjan_studio_media_list')return {data:files.map(x=>({...x}))};
 if(fn==='finjan_studio_media_edit'){edits.push(a);const f=files.find(x=>x.path===a.p_path);Object.assign(f,{title:a.p_title,alt:a.p_alt,category:a.p_category,source:a.p_source,rights:a.p_rights,archived:a.p_archived});return {data:null}}
 throw Error(fn)
}}};
const ctx={window:null,document:{createElement:t=>new Elem(t),body},FinjanAuth:A,URL,Blob,crypto:{randomUUID:()=>path1.slice(0,-4)},setTimeout,clearTimeout,confirm:()=>true,console};ctx.window=ctx;ctx.globalThis=ctx;vm.createContext(ctx);
for(const p of ['fixtures/finjan-studio-schema.js','../js/finjan-media-library.js'])vm.runInContext(fs.readFileSync(path.join(__dirname,p),'utf8'),ctx);
const M=ctx.FinjanMediaLibrary;
const all=(n,p)=>[...(p(n)?[n]:[]),...n.children.flatMap(x=>all(x,p))],find=(n,p)=>all(n,p)[0],wait=()=>new Promise(r=>setTimeout(r,10));
(async()=>{
 assert.equal(M.fileType({name:'logo.SVG',type:''}),'image/svg+xml');assert.equal(M.allowedPath('../bad.png'),false);assert.equal(M.allowedPath(path1),true);
 await assert.rejects(M.prepare({name:'x.html',size:1,type:'text/html'}));await assert.rejects(M.prepare({name:'x.png',size:7*1024*1024,type:'image/png'}));
 let picked;const lib=M.pick({lang:'ar',onSelect:u=>picked=u});await wait();
 const upload=find(body,n=>n.tagName==='input'&&n.type==='file');assert.ok(upload);
 upload.files=[{name:'شعار.png',size:100,type:'image/png'}];await upload.onchange();await wait();
 assert.equal(files[0].title,'شعار');assert.equal(files[0].path,path1);
 const use=find(body,n=>n.tagName==='button'&&n.textContent==='استخدام هذه الصورة');assert.ok(use&&!use.disabled);use.onclick();assert.match(picked,/11111111.*\.png$/);assert.equal(body.children.length,0);
 files.push({path:path2,title:'video',bytes:100,archived:false});const screen=M.mount({host:root,lang:'ar'});await wait();assert.equal(all(root,n=>n.className.startsWith('ml-tile')).length,2);
 find(root,n=>n.className.startsWith('ml-tile')).onclick();const archive=find(root,n=>n.textContent==='نقل إلى سلة المحذوفات');await archive.onclick();
 assert.equal(edits.at(-1).p_archived,true);assert.equal(all(root,n=>n.className.startsWith('ml-tile')).length,1);
 const kind=find(root,n=>n.attrs['aria-label']==='نوع الوسائط');kind.value='archive';kind.handlers.change();assert.equal(all(root,n=>n.className.startsWith('ml-tile')).length,1);
 find(root,n=>n.className.startsWith('ml-tile')).onclick();await find(root,n=>n.textContent==='استعادة').onclick();assert.equal(edits.at(-1).p_archived,false);
 screen.destroy();assert.equal(root.children.length,0);
 console.log('PASS: upload, metadata, picker, validated URL, archive/restore, limits and cleanup (mocked backend).');
})().catch(e=>{console.error(e);process.exitCode=1})
