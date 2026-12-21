(()=>{'use strict';
const w=globalThis,S=w.FinjanStudioSchema;
const fonts=['inherit','Cairo','Tahoma','Arial','IBM Plex Sans Arabic'],types=['long','short','episode','clip','design','replay'],statuses=['draft','published','archived','sample'];
const idrx=/^[A-Za-z0-9_-]{1,80}$/,hex=/^#[0-9a-f]{6}$/i;
const str=(v,n=160)=>typeof v==='string'&&v.length<=n;
const youtubeId=u=>{try{const x=new URL(u);if(x.protocol!=='https:'||x.username||x.password)return '';let id=x.hostname==='youtu.be'?x.pathname.split('/')[1]:['youtube.com','www.youtube.com','m.youtube.com'].includes(x.hostname)?x.pathname==='/watch'?x.searchParams.get('v'):/^\/(shorts|live)\//.test(x.pathname)?x.pathname.split('/')[2]:null:null;return /^[\w-]{11}$/.test(id||'')?id:''}catch{return ''}};
const image=v=>v===''||!!S?.safeURL(v,true),clip=v=>v===''||typeof v==='string'&&v.length<=400&&(/^(assets\/[A-Za-z0-9_./%-]+)\.(mp4|webm)$/i.test(v)&&!v.includes('..')||S?.safeURL(v,true)&&/\.(mp4|webm)(?:[?#]|$)/i.test(v)),watch=v=>v===''||!!youtubeId(v)||clip(v);
const defaults={showSamples:true,showCategory:true,showDuration:true,showDescription:true,showEditorChoice:true,showHeroLabel:true,showHeroTitle:true,showHeroTagline:true,heroEnabled:true,heroAutoplay:true,heroLoop:true,heroMobile:true,standaloneEnabled:true,playlistsEnabled:true,shortsEnabled:true,heroVideo:'assets/video-hero/loop.mp4',heroPoster:'assets/video-hero/poster.webp',heroTitle:'ما وراء الخبر',heroTitleEn:'Beyond the headlines',heroTagline:'لأن وراء كل خبر حكاية',heroTaglineEn:'Because every headline has a story',heroLabel:'FINJAN MEDIA',heroLabelEn:'FINJAN MEDIA',heroCTA:'استكشف الفيديوهات',heroCTAEn:'Explore videos',font:'inherit',titleColor:'',descriptionColor:'',accent:'#C49A60',titleSize:22,descriptionSize:15,align:'start',gap:24,heroHeight:480,heroWidth:65,standaloneCount:3,standaloneStep:3,standaloneColumns:3,playlistsCount:3,playlistsStep:3,playlistsColumns:3,shortsCount:5,shortsStep:5,shortsColumns:5,order:['hero','standalone','playlists','shorts'],standaloneMode:'latest',playlistsMode:'latest',shortsMode:'latest',standaloneIds:[],playlistsIds:[],shortsIds:[]};
const blankRecord=()=>({id:'v-'+crypto.randomUUID(),type:'long',status:'draft',title:'',titleEn:'',description:'',descriptionEn:'',category:'',categoryEn:'',image:'',watch:'',preview:'',date:'',duration:'',parentId:'',keywords:'',seoTitle:'',seoDescription:'',source:'',font:'inherit',titleColor:'',descriptionColor:'',titleSize:0,align:'inherit',home:true,standalone:true,shorts:true,playlist:true});
const blankGroup=()=>({id:'p-'+crypto.randomUUID(),status:'draft',model:'playlist',originalId:'',title:'',titleEn:'',description:'',descriptionEn:'',image:'',videoIds:[],chapters:[]});
const text=(x,k,l='ar')=>typeof x[k]==='object'?x[k]?.[l]||'':x[k+(l==='en'?'En':'')]||'';
function seed(model){const records=model.records.map(v=>({...blankRecord(),id:v.id,type:v.type==='short'?'short':v.parentId?'clip':model.groups.some(g=>g.originalId===v.id)?'episode':'long',status:v.sample?'sample':'published',title:text(v,'title'),titleEn:text(v,'title','en'),description:text(v,'description'),descriptionEn:text(v,'description','en'),category:text(v,'category'),categoryEn:text(v,'category','en'),image:v.customImage||v.image||'',watch:v.youtube||v.href||'',preview:v.previewUrl||'',date:v.date||'',duration:v.duration||'',parentId:v.parentId||'',home:v.placements?.home!==false,standalone:v.placements?.standalone!==false,shorts:v.placements?.shorts!==false,playlist:v.placements?.playlist!==false}));
 const groups=model.groups.map(g=>({...blankGroup(),id:g.id,status:g.sample?'sample':'published',model:g.model==='episode'?'episode':'playlist',originalId:g.originalId||'',title:text(g,'title'),titleEn:text(g,'title','en'),description:text(g,'description'),descriptionEn:text(g,'description','en'),image:g.image||'',videoIds:g.videoIds||[],chapters:[]}));
 return {records,groups,settings:structuredClone(defaults)}}
const uniqueIds=a=>Array.isArray(a)&&a.length<=2000&&a.every(x=>typeof x==='string'&&idrx.test(x))&&new Set(a).size===a.length;
const exact=(v,template)=>v&&typeof v==='object'&&!Array.isArray(v)&&Object.keys(v).length===Object.keys(template).length&&Object.keys(template).every(k=>Object.hasOwn(v,k));
const int=(x,min,max)=>Number.isInteger(x)&&x>=min&&x<=max;
const ctext=(r,ks,n)=>ks.every(k=>str(r[k],n));
// Optional duration accepts Arabic digits and common separators, while preserving invalid input for feedback.
function normalizeDuration(value){
 if(typeof value!=='string'||/^(?:\d+:)?\d{1,3}:[0-5]\d$/.test(value))return value;
 const x=value.trim().replace(/[٠-٩۰-۹]/g,ch=>String(ch.charCodeAt(0)-(ch<='٩'?0x660:0x6f0))).replace(/[：٫]/g,':').replace(/\s*:\s*/g,':');
 if(!x)return '';
 const m=x.match(/^(\d{1,3})(?:\s*دقيقة|\s*دقائق|\s*د|\s*min)?$/i);
 if(m)return Number(m[1])+':00';
 const sec=x.match(/^(\d{1,2})\s*(?:ثانية|ثواني|ث)$/);
 if(sec&&Number(sec[1])<60)return '0:'+sec[1].padStart(2,'0');
 const parts=x.split(':');if((parts.length===2||parts.length===3)&&parts.every(v=>/^\d+$/.test(v))&&parts[0].length<=3&&parts.slice(1).every(v=>v.length<=2&&Number(v)<60))return parts.map((v,i)=>i?v.padStart(2,'0'):String(Number(v))).join(':');
 return x;
}
function recordProblem(r,parentIds,lang='en'){
 const ar=lang==='ar',t=(a,b)=>ar?a:b;
 const fail=(a,b)=>t(a,b)+': '+(r?.title||r?.titleEn||r?.id||t('بدون عنوان','Untitled'));
 if(!exact(r,blankRecord()))return fail('حقول الفيديو غير مكتملة تقنيًا','Invalid video fields');
 if(!types.includes(r.type))return fail('نوع الفيديو غير صحيح','Invalid video type');
 if(!statuses.includes(r.status))return fail('حالة الفيديو غير صحيحة','Invalid video status');
 for(const [keys,max] of [[['title','titleEn','category','categoryEn','seoTitle'],160],[['description','descriptionEn'],3000],[['seoDescription','source','keywords'],500]]){
  const labels={title:'العنوان العربي',titleEn:'العنوان الإنجليزي',category:'التصنيف العربي',categoryEn:'التصنيف الإنجليزي',seoTitle:'عنوان SEO',description:'الوصف العربي',descriptionEn:'الوصف الإنجليزي',seoDescription:'وصف SEO',source:'المصدر',keywords:'الكلمات المفتاحية'};
  for(const k of keys)if(!str(r[k],max))return fail('راجع خانة '+labels[k]+' (الحد '+max+' حرفًا)','Invalid video '+k+' (max '+max+' characters)');
 }
 if(!image(r.image))return fail('رابط صورة الغلاف غير صالح؛ يمكنك حذف الغلاف','Invalid cover URL');
 if(!watch(r.watch)||r.watch.length>400)return fail('رابط مصدر الفيديو غير صالح؛ استخدم يوتيوب أو MP4 / WebM','Invalid video source URL');
 if(!clip(r.preview))return fail('رابط المقتطف غير صالح؛ يمكنك تركه فارغًا','Invalid teaser URL');
 if(!str(r.date,10)||r.date&&!/^\d{4}-\d{2}-\d{2}$/.test(r.date))return fail('تاريخ النشر غير صحيح؛ اتركه فارغًا أو اختر تاريخًا','Invalid publication date');
 if(!str(r.duration,12)||r.duration&&!/^(?:\d+:)?\d{1,3}:[0-5]\d$/.test(r.duration))return fail('مدة الفيديو غير صحيحة؛ اكتب مثل 12:30 أو اتركها فارغة','Invalid duration');
 if(!str(r.parentId,80)||r.parentId&&(!parentIds.has(r.parentId)||r.parentId===r.id))return fail('اختيار الحلقة الأصلية غير صحيح؛ يمكنك اختيار بدون','Invalid parent episode');
 if(!fonts.includes(r.font))return fail('نوع الخط غير صحيح؛ اختر خط الموقع','Invalid font');
 if(!['inherit','start','center','end'].includes(r.align))return fail('محاذاة النص غير صحيحة','Invalid alignment');
 if(!int(r.titleSize,0,72))return fail('حجم العنوان يجب أن يكون من 0 إلى 72؛ صفر يعني حجم الموقع','Invalid title size (0–72)');
 if(![r.titleColor,r.descriptionColor].every(x=>x===''||hex.test(x)))return fail('لون العنوان أو الوصف غير صحيح؛ اختر الأصل','Invalid text color');
 if(!['home','standalone','shorts','playlist'].every(k=>typeof r[k]==='boolean'))return fail('إعدادات أماكن الظهور غير صحيحة','Invalid placements');
 if(r.status==='published'&&(!r.title.trim()&&!r.titleEn.trim()||!r.watch&&!r.preview))return fail('النشر يحتاج عنوانًا واحدًا ومصدر فيديو فقط','Published video needs a title and playable source');
 return '';
}
function check(c,lang='en'){
 if(!exact(c,{records:[],groups:[],settings:{}})||!Array.isArray(c.records)||c.records.length>2000||!Array.isArray(c.groups)||c.groups.length>400||!uniqueIds(c.records.map(r=>r?.id))||!uniqueIds(c.groups.map(r=>r?.id)))return 'Invalid catalog or duplicate record IDs';
 const recordIds=new Set(c.records.map(r=>r.id)),parentIds=new Set(c.records.filter(r=>r.type==='episode').map(r=>r.id)),yt=new Set();
 for(const r of c.records){const problem=recordProblem(r,parentIds,lang);if(problem)return problem;
 const y=youtubeId(r.watch);if(y&&yt.has(y))return (lang==='ar'?'رابط يوتيوب مكرر في المكتبة: ':'Duplicate YouTube video: ')+r.title;if(y)yt.add(y)}
 for(const g of c.groups){if(!exact(g,blankGroup())||!statuses.includes(g.status)||!['episode','playlist'].includes(g.model)||!ctext(g,['title','titleEn'],160)||!ctext(g,['description','descriptionEn'],3000)||!image(g.image)||!uniqueIds(g.videoIds)||g.videoIds.some(x=>!recordIds.has(x))||!str(g.originalId,80)||g.originalId&&!parentIds.has(g.originalId)||g.status==='published'&&(!g.title.trim()&&!g.titleEn.trim()||g.model==='episode'&&!g.originalId||g.model==='playlist'&&!g.videoIds.length)||!Array.isArray(g.chapters)||g.chapters.length>100||g.chapters.some(ch=>!exact(ch,{seconds:0,title:'',titleEn:''})||!int(ch.seconds,0,86400)||!ctext(ch,['title','titleEn'],160)||!ch.title&&!ch.titleEn))return 'Invalid playlist: '+g?.title;}
 const s=c.settings;if(!exact(s,defaults))return 'Invalid page settings';for(const [k,v] of Object.entries(defaults)){const a=s[k];if(typeof v==='boolean'&&typeof a!=='boolean')return 'Invalid '+k;if(typeof v==='number'&&!int(a,0,1000))return 'Invalid '+k;if(typeof v==='string'&&!str(a,400))return 'Invalid '+k;}
 if(!fonts.includes(s.font)||!['start','center','end'].includes(s.align)||![s.titleColor,s.descriptionColor,s.accent].every(x=>x===''||hex.test(x))||!image(s.heroPoster)||!clip(s.heroVideo)||!Array.isArray(s.order)||s.order.length!==4||new Set(s.order).size!==4||s.order.some(x=>!defaults.order.includes(x)))return 'Invalid design';
 for(const k of ['standalone','playlists','shorts'])if(!['latest','manual'].includes(s[k+'Mode'])||!uniqueIds(s[k+'Ids'])||!int(s[k+'Count'],1,30)||!int(s[k+'Step'],1,30)||!int(s[k+'Columns'],1,6))return 'Invalid '+k+' layout';if(!int(s.titleSize,14,72)||!int(s.descriptionSize,10,40)||!int(s.heroWidth,40,80)||!int(s.heroHeight,240,800)||!int(s.gap,12,40))return 'Invalid dimensions';
 return '';
}
const local=(r,k)=>({ar:r[k],en:r[k+'En']});
function convert(c){const s=c.settings,records=c.records.filter(r=>r.status==='published'||r.status==='sample').map(r=>({...r,type:r.type==='short'?'short':'long',title:local(r,'title'),description:local(r,'description'),category:local(r,'category'),youtube:r.watch||r.preview,href:r.watch||r.preview,previewUrl:r.preview,customImage:r.image,youtubeId:youtubeId(r.watch),image:r.image,keywords:r.keywords.split(',').map(x=>x.trim()).filter(Boolean),published:true,sample:r.status==='sample',placements:{home:r.home,standalone:r.standalone,shorts:r.shorts,playlist:r.playlist},parentId:r.parentId||null}));const ids=new Set(records.map(r=>r.id));const groups=c.groups.filter(g=>(g.status==='published'||g.status==='sample')&&(g.model!=='episode'||ids.has(g.originalId))).map(g=>({...g,title:local(g,'title'),description:local(g,'description'),videoIds:g.videoIds.filter(id=>ids.has(id)),chapters:g.chapters.map(ch=>({...ch,title:local(ch,'title')})),sample:g.status==='sample',published:true,href:'episode.html?id='+encodeURIComponent(g.id)}));const settings={...s,bronze:s.accent,hero:{enabled:s.heroEnabled},};for(const k of ['standalone','playlists','shorts'])settings[k]={enabled:s[k+'Enabled'],count:s[k+'Count'],step:s[k+'Step'],columns:s[k+'Columns'],mode:s[k+'Mode'],ids:s[k+'Ids']};const hero={enabled:s.heroEnabled,video:s.heroVideo,poster:s.heroPoster,title:local(s,'heroTitle'),tagline:local(s,'heroTagline'),label:local(s,'heroLabel'),cta:local(s,'heroCTA'),showTitle:s.showHeroTitle,showTagline:s.showHeroTagline,showLabel:s.showHeroLabel,autoplay:s.heroAutoplay,loop:s.heroLoop,mobile:s.heroMobile,width:s.heroWidth,height:s.heroHeight};return {records,groups,settings,hero}}
function styleText(n,r,s,kind){const font=r?.font&&r.font!=='inherit'?r.font:s.font;if(fonts.includes(font)&&font!=='inherit')n.style.fontFamily=font+', sans-serif';const color=kind==='title'?r?.titleColor||s.titleColor:r?.descriptionColor||s.descriptionColor;if(hex.test(color||''))n.style.color=color;if(kind==='title')n.style.fontSize=(r?.titleSize||s.titleSize)+'px';else n.style.fontSize=s.descriptionSize+'px';n.style.textAlign=r?.align&&r.align!=='inherit'?r.align:s.align;n.style.width='100%';}
w.FinjanVideoCatalog={defaults,blankRecord,blankGroup,seed,check,convert,youtubeId,image,clip,watch,fonts,types,statuses,styleText,normalizeDuration};
})();
