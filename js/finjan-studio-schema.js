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
const HOME_ORDER=['hero','videos','archive','articles'];
const HOME_LABELS=[['hero','العرض المميز','Hero'],['videos','الفيديوهات وفنجان في دقيقة','Videos & shorts'],['archive','ذاكرة الفنجان','Archive'],['articles','المقالات','Articles']];
const home=(key,ar,en,type,selector,extra={})=>fields.push({module:'home',key,ar,en,type,page:'index.html',selector,managed:true,...extra});
home('home_order','ترتيب أقسام الرئيسية','Homepage section order','homeorder','#content',{default:HOME_ORDER});
home('home_live_hide','إخفاء إعلانات البث من الرئيسية','Hide live announcements','bool','#finjan-live-hero,#finjan-live-banner');
home('home_hero_hide','إخفاء العرض المميز','Hide hero','bool','#editorial-hero');
home('home_hero_rows','إدارة شرائح العرض المميز','Hero slides','homerows','#editorial-hero',{group:'hero',preferred:true});
home('home_video_rows','اختيار وتحرير بطاقات الفيديو','Video cards','homerows','#lv-track',{group:'videos',preferred:true});
home('home_archive_rows','محتوى ذاكرة الفنجان','Archive feature','homerows','#archive-video',{group:'archive',preferred:true});
home('home_article_rows','اختيار المقالات وأغلفتها','Select articles & covers','homerows','#la-list',{group:'articles',preferred:true});
const homeNumbers=[
 ['hero','height','ارتفاع العرض — الكمبيوتر','Desktop height',350,1100,700],['hero','tablet','ارتفاع العرض — التابلت','Tablet height',300,900,540],['hero','mobile','ارتفاع العرض — الهاتف (0 تلقائي)','Mobile height (0 auto)',0,1000,0],['hero','image','عرض الصورة (%)','Image width (%)',35,70,55],['hero','title','حجم العنوان','Title size',32,100,72],['hero','gradient','التدرج (%)','Gradient (%)',0,100,85],['hero','transition','مدة الانتقال (ms)','Transition (ms)',0,2000,900],
 ['videos','long','عدد الفيديوهات الطويلة','Long videos',0,4,2],['videos','short','عدد المقاطع القصيرة','Short videos',0,2,2],['videos','gap','المسافة بين البطاقات','Card gap',8,40,22],['videos','radius','استدارة البطاقات','Card radius',0,24,8],
 ['archive','height','ارتفاع الأرشيف','Archive height',200,1000,450],['archive','media','عرض صورة الأرشيف (%)','Archive media width (%)',30,75,60],['archive','title','حجم عنوان الأرشيف','Archive title size',24,80,44],
 ['articles','count','عدد المقالات','Article count',1,12,3],['articles','columns','عدد الأعمدة','Columns',1,4,3],['articles','gap','المسافة بين المقالات','Article gap',8,64,28],['articles','radius','استدارة الغلاف','Cover radius',0,24,8]];
const HS={hero:'#editorial-hero',videos:'#latest-videos',archive:'#finjan-archive',articles:'#latest-articles'};
for(const [g,k,ar,en,min,max,def] of homeNumbers)home('home_'+g+'_'+k,ar,en,'number',HS[g],{group:g,min,max,default:def});
for(const [g,k,ar,en] of [['hero','pause','إيقاف التنقل التلقائي','Disable auto slideshow'],['hero','no_loop','إيقاف تكرار الشرائح','Disable slideshow loop'],['hero','no_video_loop','إيقاف تكرار الفيديو','Disable video loop'],['hero','no_dots','إخفاء نقاط التنقل','Hide slide dots'],['videos','no_preview','إيقاف معاينة الفيديو','Disable video previews'],['videos','no_samples','إخفاء النماذج','Hide samples'],['archive','no_autoplay','إيقاف التشغيل التلقائي','Disable autoplay'],['archive','no_loop','إيقاف تكرار المقتطف','Disable excerpt loop'],['articles','no_samples','إخفاء المقالات النموذجية','Hide sample articles']])home('home_'+g+'_'+k,ar,en,'bool',HS[g],{group:g});
for(const [g,k,ar,en] of [['hero','bg','خلفية العرض','Hero background'],['hero','ink','لون عنوان العرض','Hero title color'],['hero','accent','لون التمييز','Hero accent'],['archive','bg','خلفية الأرشيف','Archive background'],['videos','accent','لون تمييز الفيديوهات','Video accent'],['articles','accent','لون تمييز المقالات','Article accent']])home('home_'+g+'_'+k,ar,en,'color',HS[g],{group:g});
home('home_hero_effect','حركة الانتقال بين الشرائح','Slide transition','choice',HS.hero,{group:'hero',options:[['zoom-fade','تقريب وتلاشي','Zoom fade'],['fade','تلاشي','Fade'],['slide-fade','انزلاق','Slide'],['none','بدون حركة','None']],default:'zoom-fade'});
for(const [g,sel] of Object.entries(HS))home('home_'+g+'_space','المسافة بعد القسم','Space after section','number',sel,{group:g,min:0,max:100,default:24});
for(const [g,sel] of Object.entries(HS)){
 home('home_'+g+'_font','نوع الخط','Font family','choice',sel,{group:g,options:[['inherit','خط الموقع','Site font'],['Cairo','Cairo','Cairo'],['Tahoma','Tahoma','Tahoma'],['Arial','Arial','Arial'],['IBM Plex Sans Arabic','IBM Plex Sans Arabic','IBM Plex Sans Arabic']],default:'inherit'});
 home('home_'+g+'_align','محاذاة النص','Text alignment','choice',sel,{group:g,options:[['start','البداية','Start'],['center','الوسط','Center'],['end','النهاية','End']],default:'start'});
 home('home_'+g+'_text_color','لون العنوان','Title color','color',sel,{group:g});
 home('home_'+g+'_desc_color','لون الوصف','Description color','color',sel,{group:g});
 home('home_'+g+'_desc_size','حجم الوصف','Description size','number',sel,{group:g,min:12,max:36,default:16});
 if(g==='videos'||g==='articles')home('home_'+g+'_heading_size','حجم عنوان البطاقة','Card title size','number',sel,{group:g,min:14,max:48,default:24});
 home('home_'+g+'_no_label','إخفاء التصنيف أو الشارة','Hide category or label','bool',sel,{group:g});
}
home('home_hero_no_samples','إخفاء الشرائح النموذجية','Hide sample slides','bool',HS.hero,{group:'hero'});
home('home_archive_no_samples','إخفاء المادة النموذجية','Hide sample archive','bool',HS.archive,{group:'archive'});
const HOME_ROW_KEYS=['ref','type','title','titleEn','description','descriptionEn','category','categoryEn','image','video','href','seconds','fit','sample'];
function homeRows(v){if(!Array.isArray(v)||v.length>12)return undefined;const out=[];for(const r of v){if(!r||typeof r!=='object'||Array.isArray(r))return undefined;const q={};for(const k of HOME_ROW_KEYS){if(typeof r[k]!=='string')return undefined;q[k]=r[k].trim();}if(!/^[A-Za-z0-9_-]{0,80}$/.test(q.ref)||!['image','video','short','article'].includes(q.type)||!['cover','contain'].includes(q.fit)||!['yes','no'].includes(q.sample)||!/^([1-9]|[1-5][0-9]|60)$/.test(q.seconds))return undefined;
 if((!q.title&&!q.titleEn&&!q.ref)||[q.title,q.titleEn,q.category,q.categoryEn].some(x=>x.length>160)||[q.description,q.descriptionEn].some(x=>x.length>500))return undefined;
 if(q.image&&!safeURL(q.image,true)||q.href&&!safeURL(q.href)||q.video&&!(safeURL(q.video,true)&&/\.(mp4|webm)(?:[?#]|$)/i.test(q.video)||/^assets\/[A-Za-z0-9_./%-]+\.(mp4|webm)$/i.test(q.video)&&!q.video.includes('..')))return undefined;
 out.push(q);}return out;}
function safeURL(v,logo=false){if(typeof v!=='string'||v.length>400)return '';v=v.trim();if(!v||/[\x00-\x20\\<>"']/u.test(v))return '';try{if(/^https:\/\/[A-Za-z0-9.-]+(?::[0-9]{1,5})?(?:[/?#][^\s\\<>"']*)?$/u.test(v)){const u=new URL(v);if(u.protocol==='https:'&&!u.username&&!u.password)return v}if(logo&&/^assets\/[A-Za-z0-9_./%-]+\.(?:webp|png|jpe?g|avif|svg)$/i.test(v)&&!v.includes('..'))return v;if(!logo&&/^(?:[A-Za-z0-9_-]+\.html)(?:[?#][^\s\\<>"']*)?$/u.test(v))return v}catch{}return ''}
const txt=(v,max=160)=>typeof v==='string'&&v.trim()&&v.trim().length<=max?v.trim():undefined;
function date(v){if(v===undefined||v==='')return '';if(typeof v!=='string'||!/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{3}Z$/.test(v))return null;try{return new Date(v).toISOString()===v?v:null}catch{return null}}
function rows(v,type){if(!Array.isArray(v)||v.length>12)return undefined;const out=[];for(const r of v){if(!r||typeof r!=='object'||Array.isArray(r))return undefined;const ar=txt(r.ar,160)||'',en=txt(r.en,160)||'',url=r.url?safeURL(r.url):'';if((!ar&&!en)||(r.url&&!url))return undefined;if(type==='submenus'){if(!NAV.includes(r.parent)||!url)return undefined;out.push({parent:r.parent,ar,en,url})}else{const start=date(r.start),end=date(r.end);if(start===null||end===null||(start&&end&&start>=end))return undefined;out.push({ar,en,url,start,end})}}return out}
function valueFor(f,v){switch(f.type){case'bool':return typeof v==='boolean'?v:undefined;case'text':case'localized':return txt(v);case'number':return Number.isInteger(v)&&v>=f.min&&v<=f.max?v:undefined;case'color':return typeof v==='string'&&/^#[0-9a-fA-F]{6}$/.test(v)?v:undefined;case'url':return safeURL(v,f.logo)||undefined;case'choice':return f.options.some(x=>x[0]===v)?v:undefined;case'order':case'toolorder':{const keys=f.type==='order'?NAV:TOOLS;return Array.isArray(v)&&v.length===keys.length&&new Set(v).size===keys.length&&v.every(k=>keys.includes(k))?[...v]:undefined;}case'homeorder':return Array.isArray(v)&&v.length===HOME_ORDER.length&&new Set(v).size===v.length&&v.every(k=>HOME_ORDER.includes(k))?[...v]:undefined;case'homerows':return homeRows(v);case'items':case'submenus':return rows(v,f.type);default:return undefined}}
function clean(v){const out={};if(!v||typeof v!=='object'||Array.isArray(v))return out;for(const f of fields){const x=valueFor(f,v[f.key]);if(x!==undefined)out[f.key]=x}return out}
globalThis.FinjanStudioSchema={fields,clean,valueFor,safeURL,NAV,NAV_LABELS,TOOLS,TOOL_LABELS,HOME_ORDER,HOME_LABELS,HOME_ROW_KEYS};
})();
