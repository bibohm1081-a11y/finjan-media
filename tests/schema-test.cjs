const assert=require('node:assert/strict');require('../js/finjan-studio-schema.js');const S=globalThis.FinjanStudioSchema;
assert.equal(S.fields.length,25);
assert.deepEqual(S.clean({videos_ar:'  عنوان  ',videos_hide:true,articles_hide:'yes',secret:'private'}),{videos_ar:'عنوان',videos_hide:true});
assert.deepEqual(S.clean({videos_ar:'x'.repeat(161),nav_index_en:'',tagline_ar:null}),{});
assert.deepEqual(S.clean(JSON.parse('{"__proto__":{"polluted":true},"videos_hide":false}')),{videos_hide:false});
assert.equal(Object.prototype.polluted,undefined);
console.log('PASS: field count, allowlist, type validation, lengths, prototype protection');
