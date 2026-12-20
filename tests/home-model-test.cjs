const assert=require('node:assert/strict'),fs=require('fs'),vm=require('vm'),path=require('path');
const ctx={URL,console};ctx.window=ctx;ctx.globalThis=ctx;vm.createContext(ctx);
for(const p of ['finjan-studio-schema','hero-data','videos-data','archive-data','articles-data','home-articles-config','finjan-home-model']) {
 const local=path.join(__dirname,'../js',p+'.js'),fixture=path.join(__dirname,'fixtures',p+'.js');vm.runInContext(fs.readFileSync(fs.existsSync(local)?local:fixture,'utf8'),ctx)
}
const S=ctx.FinjanStudioSchema,M=ctx.FinjanHomeModel;
for(const g of ['hero','videos','archive','articles']){const f=S.fields.find(x=>x.type==='homerows'&&x.group===g);const def=M.defaults(g);assert.ok(def.length);assert.ok(S.valueFor(f,def),g+' defaults rejected');const clean=S.clean({[f.key]:def});assert.ok(clean[f.key]);if(g==='articles'){const c=M.articleConfig(def);assert.equal(c.manualIds.length,3)}else{const list=M.resolve(g,def);assert.equal(list.length,def.length);if(g==='hero')assert.ok(list[0].author);if(g==='archive')assert.ok(list[0].previewUrl.includes('demo-clip'))}}
const f=S.fields.find(x=>x.key==='home_hero_rows'),r={...M.blank('hero'),title:'new',image:'https://example.com/cover.png',video:'https://example.com/clip.mp4',href:'https://youtu.be/example',type:'video'};
assert.ok(S.valueFor(f,[r]));assert.equal(S.valueFor(f,[{...r,image:'javascript:alert(1)'}]),undefined);assert.equal(S.valueFor(f,[{...r,video:'https://example.com/x.html'}]),undefined);assert.equal(S.valueFor(f,[{...r,seconds:'61'}]),undefined);
assert.equal(S.clean({home_order:['hero','hero','videos','archive']}).home_order,undefined);assert.ok(S.clean({home_order:['articles','hero','videos','archive']}).home_order);
console.log('PASS: original lists, references, archive preview, safe links, timing and order.');
