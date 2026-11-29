// Editable editorial configuration. All sample scenes are explicitly illustrative.
window.FINJAN_HERO = {
  youtubeUrl: 'https://www.youtube.com/channel/UCWkyPg5p9iXA0ZA-uJav5Bg', // Set the verified channel URL here.
  scenes: [
    {titleEn:"Behind every headline, a story", descriptionEn:"A space for dialogue and understanding beyond the headlines.", type:'image', title:'وراء كل خبر حكاية', description:'مساحة للحوار والفهم وقراءة ما وراء الأحداث.', image:'assets/images/hero-coffee.svg', duration:5, effect:'zoom-in', font:'Cairo', position:'center', href:'', sample:true},
    {titleEn:"Who will control the Suez Canal?", descriptionEn:"Sample video scene. Episode and preview links will be added later.", type:'video', title:'قناة السويس هتروح لمين؟', description:'نموذج لعرض حلقة مصورة. يضاف رابط الحلقة والمعاينة لاحقًا.', image:'assets/images/hero-canal.svg', videoUrl:'', duration:5, effect:'fade', href:'', sample:true},
    {titleEn:"A question worth answering", descriptionEn:"Sample vertical video without cropping.", type:'short', title:'سؤال يستحق الإجابة', description:'نموذج لعرض المقاطع الرأسية دون قص.', image:'assets/images/hero-short.svg', videoUrl:'', duration:5, effect:'none', href:'', sample:true},
    {titleEn:"Beyond the headlines", descriptionEn:"A sample of editorial articles and analysis.", type:'article', title:'ما وراء العناوين', description:'نموذج لعرض المقالات والتحليلات الصحفية.', image:'assets/images/hero-editorial.svg', duration:5, effect:'zoom-out', href:'articles.html', sample:true}
  ]
};
// Optional scene fields: titleSize (px), titleColor (#RRGGBB), font ('Cairo' or 'IBM Plex Sans Arabic'), position ('top','center','bottom'), youtubeId (11-character video ID), videoUrl (MP4/WebM), href (destination).
