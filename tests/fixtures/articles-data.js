/* Replace demo entries with published content; future CMS supplies this same schema.
   date: ISO date, readingMinutes: number, href: actual article URL, image: cover URL,
   published: false hides entry, pinned: true prioritizes entry. */
window.FINJAN_ARTICLES = [
 {id:'sample-1',title:'مصر بين الواقع والمستقبل',titleEn:'Egypt: Present and future',description:'قراءة في التحولات الاقتصادية والاجتماعية وأثرها على المواطن.',descriptionEn:'A look at economic and social change and its impact on citizens.',category:'سياسة واقتصاد',categoryEn:'Politics and economy',sample:true,published:true},
 {id:'sample-2',title:'ما وراء الأرقام',titleEn:'Beyond the numbers',description:'كيف نقرأ المؤشرات الاقتصادية في سياق حياة الناس؟',descriptionEn:'Reading economic indicators in the context of everyday life.',category:'اقتصاد',categoryEn:'Economy',sample:true,published:true},
 {id:'sample-3',title:'الإنسان أولًا',titleEn:'People first',description:'مساحة للنقاش حول قضايا المجتمع والخدمات العامة.',descriptionEn:'A space for discussion of society and public services.',category:'مجتمع',categoryEn:'Society',sample:true,published:true}
];
window.FINJAN_ARTICLES_SETTINGS={enabled:true,limit:3};

// Shared editorial model. Replace samples before publishing. All fields editable by future CMS.
window.FINJAN_ARTICLE_HERO={enabled:true,kicker:'المقالات | فنجان قهوة',kickerEn:'FINJAN EDITORIAL',title:'بين السطور',titleEn:'Between the lines',description:'لأن كل كلمة وراءها حكاية.',descriptionEn:'Every word has a story behind it.',video:'',poster:''};
window.FINJAN_ARTICLE_LIBRARY={pageSize:6,featuredIds:['sample-1','sample-2','sample-3']};
for(const a of window.FINJAN_ARTICLES){a.href='article.html?id='+encodeURIComponent(a.id);a.author='محمد أبوغزالة';a.authorEn='Mohamed Aboughazala';a.body=[{type:'paragraph',ar:a.description,en:a.descriptionEn},{type:'paragraph',ar:'هذا النص نموذج لعرض تصميم صفحة القراءة، وليس مقالاً منشوراً أو تحليلاً صحفياً مكتملاً.',en:'This is a layout demonstration, not a published article or a completed editorial analysis.'},{type:'heading',ar:'مساحة للتفاصيل',en:'Space for context'},{type:'quote',ar:'القراءة تبدأ بالسؤال، وتكتمل بالمصادر.',en:'Reading begins with questions and continues with sources.'}];}
