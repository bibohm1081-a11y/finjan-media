(()=>{'use strict';
const fields=[
 ['home','videos_ar','عنوان أحدث الفيديوهات','Latest videos · Arabic','text','index.html','#lv-title'],
 ['home','videos_en','عنوان الفيديوهات بالإنجليزية','Latest videos · English','text','index.html','#lv-title'],
 ['home','articles_ar','عنوان أحدث المقالات','Latest articles · Arabic','text','index.html','#la-title'],
 ['home','articles_en','عنوان المقالات بالإنجليزية','Latest articles · English','text','index.html','#la-title'],
 ['home','archive_ar','عنوان ذاكرة الفنجان','Archive · Arabic','text','index.html','#archive-title'],
 ['home','archive_en','عنوان الذاكرة بالإنجليزية','Archive · English','text','index.html','#archive-title'],
 ['home','videos_hide','إخفاء أحدث الفيديوهات','Hide latest videos','bool','index.html','#latest-videos'],
 ['home','articles_hide','إخفاء أحدث المقالات','Hide latest articles','bool','index.html','#latest-articles'],
 ['home','archive_hide','إخفاء ذاكرة الفنجان','Hide archive','bool','index.html','#finjan-archive'],
 ['footer','tagline_ar','عبارة الفوتر بالعربية','Footer tagline · Arabic','text','index.html','.ff-tagline'],
 ['footer','tagline_en','عبارة الفوتر بالإنجليزية','Footer tagline · English','text','index.html','.ff-tagline'],
 ...[['index','الرئيسية','Home'],['videos','الفيديوهات','Videos'],['articles','المقالات','Articles'],['beyond','ما لا نراه','Investigations'],['live','البث المباشر','Live'],['about','عن محمد','About'],['contact','التواصل','Contact']].flatMap(([id,ar,en])=>['ar','en'].map(l=>['header','nav_'+id+'_'+l,'اسم '+ar+(l==='en'?' بالإنجليزية':''),en+' label · '+l,'text','index.html','site-header #navigation a[href="'+id+'.html"]']))
].map(([module,key,ar,en,type,page,selector])=>({module,key,ar,en,type,page,selector}));
function clean(value){const out={};if(!value||typeof value!=='object'||Array.isArray(value))return out;for(const f of fields){const v=value[f.key];if(f.type==='bool'&&typeof v==='boolean')out[f.key]=v;else if(f.type==='text'&&typeof v==='string'&&v.trim()&&v.length<=160)out[f.key]=v.trim()}return out}
globalThis.FinjanStudioSchema={fields,clean};
})();

