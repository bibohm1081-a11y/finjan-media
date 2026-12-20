(()=>{'use strict';
const TOOLS=['search','language','theme','notifications','profile','menu'];
const TOOL_LABELS=[['search','البحث','Search'],['language','اللغة','Language'],['theme','المظهر','Theme'],['notifications','الإشعارات','Notifications'],['profile','الحساب','Account'],['menu','القائمة','Menu']];
const NAV=['index','videos','articles','beyond','live','about','contact'];
const NAV_LABELS=[['index','الرئيسية','Home'],['videos','الفيديوهات','Videos'],['articles','المقالات','Articles'],['beyond','ما لا نراه','Investigations'],['live','البث المباشر','Live'],['about','عن محمد','About'],['contact','التواصل','Contact']];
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
 ...NAV_LABELS.flatMap(([id,ar,en])=>['ar','en'].map(l=>['header','nav_'+id+'_'+l,'اسم '+ar+(l==='en'?' بالإنجليزية':''),en+' label · '+l,'text','index.html','site-header #navigation a[data-finjan-nav="'+id+'"]']))
].map(([module,key,ar,en,type,page,selector])=>({module,key,ar,en,type,page,selector}));
const add=(key,ar,en,type,selector,extra={})=>fields.push({module:'header',key,ar,en,type,page:'index.html',selector,managed:true,...extra});
const root='site-header',header=root+' .header',nav=root+' #navigation',brand=root+' .brand img';
add('header_logo_dark','شعار الوضع الداكن','Dark logo','url',brand,{logo:true,theme:'dark',preferred:true});
add('header_logo_light','شعار الوضع المضيء','Light logo','url',brand,{logo:true,theme:'light',preferred:true});
for(const [d,ar,en,min,max,def] of [['desktop','الكمبيوتر','Desktop',100,230,180],['tablet','التابلت','Tablet',70,170,135],['phone','الهاتف','Phone',55,130,82]]){
 add('header_logo_'+d,'حجم الشعار — '+ar,en+' logo width','number',brand,{min,max,default:def,unit:'px'});
 add('header_nav_'+d,'ترتيب الأقسام — '+ar,en+' navigation order','order',nav,{default:NAV});
 add('header_tools_'+d,'ترتيب أدوات الهيدر — '+ar,en+' tool order','toolorder',root+' .header-tools',{default:TOOLS});
}
add('header_logo_align','محاذاة الشعار','Logo alignment','choice',brand,{options:[['start','البداية','Start'],['center','المنتصف','Center'],['end','النهاية','End']],default:'start'});
add('header_gap','مسافة عناصر الهيدر','Header gap','number',header,{min:2,max:32,default:14,unit:'px'});
add('header_height','الحد الأدنى لارتفاع الهيدر','Header minimum height','number',header,{min:72,max:130,default:94,unit:'px'});
add('header_unsticky','إلغاء تثبيت الهيدر','Disable sticky header','bool',root);
add('header_no_motion','تقليل انتقالات الهيدر','Reduce header transitions','bool',header);
add('header_solid_scroll','إلغاء شفافية الهيدر أثناء التمرير','Solid header on scroll','bool',header);
for(const [key,ar,en,sel] of [['search','البحث','Search','.search-toggle'],['language','اللغة','Language','.language-toggle'],['theme','المظهر','Theme','.theme-toggle']])add('header_hide_'+key,'إخفاء '+ar,'Hide '+en,'bool',root+' '+sel);
add('header_hide_notifications','إخفاء أيقونة الإشعارات','Hide notification icon','bool',root+' .fh-bell');
for(const [key,ar,en,sel] of [['dark','خلفية داكنة','Dark background',header],['light','خلفية مضيئة','Light background',header],['border','لون الحد السفلي','Border color',header]])add('header_color_'+key,ar,en,'color',sel);
add('header_submenus','القوائم الفرعية للأقسام','Navigation submenus','submenus',nav,{preferred:true});
for(const [id,ar,en] of NAV_LABELS)add('header_link_'+id,'رابط '+ar,en+' link','url',nav+' a[data-finjan-nav="'+id+'"]');
for(const [key,ar,en] of [['breaking','العاجل','Breaking'],['updates','آخر المستجدات','Updates']]){
 const bar=root+' .news-bar.'+key;
 add(key+'_hide','إخفاء شريط '+ar,'Hide '+en+' ticker','bool',bar);
 add(key+'_items','محتوى شريط '+ar,en+' ticker items','items',bar,{preferred:true});
 add(key+'_label_ar','اسم شريط '+ar+' بالعربية',en+' label · Arabic','localized',bar+' .news-label',{lang:'ar'});
 add(key+'_label_en','اسم شريط '+ar+' بالإنجليزية',en+' label · English','localized',bar+' .news-label',{lang:'en'});
 add(key+'_speed','سرعة حركة '+ar,en+' speed','number',bar,{min:10,max:120,default:key==='breaking'?50:30,unit:'px/s'});
 add(key+'_paused','إيقاف حركة '+ar,'Pause '+en,'bool',bar);
 add(key+'_background','خلفية شريط '+ar,en+' background','color',bar);
 add(key+'_foreground','لون نص '+ar,en+' text color','color',bar);
 add(key+'_label_bg','خلفية اسم '+ar,en+' label background','color',bar+' .news-label');
 add(key+'_label_fg','لون اسم '+ar,en+' label text','color',bar+' .news-label');
}
add('header_ticker_order','ترتيب شريطي الأخبار','Ticker order','choice',root+' .news-tickers',{options:[['breaking','العاجل أولًا','Breaking first'],['updates','المستجدات أولًا','Updates first']],default:'breaking'});
function safeURL(v,logo=false){if(typeof v!=='string'||v.length>400)return '';v=v.trim();if(!v||/[\x00-\x20\\<>"']/u.test(v))return '';try{if(/^https:\/\/[A-Za-z0-9.-]+(?::[0-9]{1,5})?(?:[/?#][^\s\\<>"']*)?$/u.test(v)){const u=new URL(v);if(u.protocol==='https:'&&!u.username&&!u.password)return v}if(logo&&/^assets\/[A-Za-z0-9_./%-]+\.(?:webp|png|jpe?g|avif|svg)$/i.test(v)&&!v.includes('..'))return v;if(!logo&&/^(?:[A-Za-z0-9_-]+\.html)(?:[?#][^\s\\<>"']*)?$/u.test(v))return v}catch{}return ''}
const txt=(v,max=160)=>typeof v==='string'&&v.trim()&&v.trim().length<=max?v.trim():undefined;
function date(v){if(v===undefined||v==='')return '';if(typeof v!=='string'||!/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{3}Z$/.test(v))return null;try{return new Date(v).toISOString()===v?v:null}catch{return null}}
function rows(v,type){if(!Array.isArray(v)||v.length>12)return undefined;const out=[];for(const r of v){if(!r||typeof r!=='object'||Array.isArray(r))return undefined;const ar=txt(r.ar,160)||'',en=txt(r.en,160)||'',url=r.url?safeURL(r.url):'';if((!ar&&!en)||(r.url&&!url))return undefined;if(type==='submenus'){if(!NAV.includes(r.parent)||!url)return undefined;out.push({parent:r.parent,ar,en,url})}else{const start=date(r.start),end=date(r.end);if(start===null||end===null||(start&&end&&start>=end))return undefined;out.push({ar,en,url,start,end})}}return out}
function valueFor(f,v){switch(f.type){case'bool':return typeof v==='boolean'?v:undefined;case'text':case'localized':return txt(v);case'number':return Number.isInteger(v)&&v>=f.min&&v<=f.max?v:undefined;case'color':return typeof v==='string'&&/^#[0-9a-fA-F]{6}$/.test(v)?v:undefined;case'url':return safeURL(v,f.logo)||undefined;case'choice':return f.options.some(x=>x[0]===v)?v:undefined;case'order':case'toolorder':{const keys=f.type==='order'?NAV:TOOLS;return Array.isArray(v)&&v.length===keys.length&&new Set(v).size===keys.length&&v.every(k=>keys.includes(k))?[...v]:undefined;}case'items':case'submenus':return rows(v,f.type);default:return undefined}}
function clean(v){const out={};if(!v||typeof v!=='object'||Array.isArray(v))return out;for(const f of fields){const x=valueFor(f,v[f.key]);if(x!==undefined)out[f.key]=x}return out}
globalThis.FinjanStudioSchema={fields,clean,valueFor,safeURL,NAV,NAV_LABELS,TOOLS,TOOL_LABELS};
})();
