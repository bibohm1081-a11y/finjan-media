/* Replace demo entries with published content; future CMS supplies this same schema.
   date: ISO date, readingMinutes: number, href: actual article URL, image: cover URL,
   published: false hides entry, pinned: true prioritizes entry. */
window.FINJAN_ARTICLES = [
 {id:'sample-1',title:'مصر بين الواقع والمستقبل',titleEn:'Egypt: Present and future',description:'قراءة في التحولات الاقتصادية والاجتماعية وأثرها على المواطن.',descriptionEn:'A look at economic and social change and its impact on citizens.',category:'سياسة واقتصاد',categoryEn:'Politics and economy',sample:true,published:true},
 {id:'sample-2',title:'ما وراء الأرقام',titleEn:'Beyond the numbers',description:'كيف نقرأ المؤشرات الاقتصادية في سياق حياة الناس؟',descriptionEn:'Reading economic indicators in the context of everyday life.',category:'اقتصاد',categoryEn:'Economy',sample:true,published:true},
 {id:'sample-3',title:'الإنسان أولًا',titleEn:'People first',description:'مساحة للنقاش حول قضايا المجتمع والخدمات العامة.',descriptionEn:'A space for discussion of society and public services.',category:'مجتمع',categoryEn:'Society',sample:true,published:true}
];
window.FINJAN_ARTICLES_SETTINGS={enabled:true,limit:3};
