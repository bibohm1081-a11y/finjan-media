const assert=require('node:assert/strict'),vm=require('vm'),fs=require('fs'),path=require('path'),crypto=require('node:crypto');
const ctx={URL,structuredClone,crypto:crypto.webcrypto,console};ctx.globalThis=ctx;ctx.window=ctx;vm.createContext(ctx);
for(const name of ['finjan-studio-schema','episodes-data','video-center-config','video-center-model','finjan-video-catalog']){const p=path.join(__dirname,'../js',name+'.js'),f=path.join(__dirname,'fixtures',name+'.js');vm.runInContext(fs.readFileSync(fs.existsSync(p)?p:f,'utf8'),ctx)}
const C=ctx.FinjanVideoCatalog,M=ctx.FinjanVideoCenter;
const d=C.seed(M);assert.equal(C.check(d),'');assert.ok(d.records.length>=5);assert.ok(d.groups.length>=1);
const v={...C.blankRecord(),title:'New episode',status:'published',type:'episode',watch:'https://www.youtube.com/watch?v=12345678901',image:'https://example.com/a.png'};
const child={...C.blankRecord(),title:'Clip',type:'clip',status:'published',parentId:v.id,preview:'https://example.com/clip.mp4'};
const draft={...C.blankRecord(),title:'Private draft',status:'draft'};
const p={...C.blankGroup(),title:'Playlist',status:'published',model:'episode',originalId:v.id,videoIds:[child.id],chapters:[{seconds:30,title:'chapter',titleEn:''}]};
d.records.push(v,child,draft);d.groups.push(p);assert.equal(C.check(d),'');const live=C.convert(d);assert.equal(live.records.find(x=>x.id===draft.id),undefined);assert.equal(live.groups.find(x=>x.id===p.id).videoIds[0],child.id);assert.equal(live.records.find(x=>x.id===child.id).href,child.preview);
const duplicate={...v,id:'another'};d.records.push(duplicate);assert.match(C.check(d),/Duplicate/);d.records.pop();
v.image='javascript:alert(1)';assert.match(C.check(d),/Invalid/);v.image='https://example.com/a.png';
child.parentId='missing';assert.match(C.check(d),/Invalid/);child.parentId=v.id;
M.setCatalog(d);assert.equal(M.records.find(x=>x.id===v.id).title.ar,v.title);assert.equal(M.count(M.groups.find(x=>x.id===p.id)),2);M.setCatalog(null);assert.equal(M.records.find(x=>x.id===v.id),undefined);
console.log('PASS: seed, validation, duplicates, parent/playlist references, preview-only records, direct source and restore originals.');
