// Editable editorial configuration. All sample scenes are explicitly illustrative.
window.FINJAN_HERO = {
  youtubeUrl: '', // Set the verified channel URL here.
  scenes: [
    {type:'image', title:'وراء كل خبر حكاية', description:'مساحة للحوار والفهم وقراءة ما وراء الأحداث.', image:'assets/images/hero-coffee.svg', duration:5, effect:'zoom-in', font:'Cairo', position:'center', href:'', sample:true},
    {type:'video', title:'قناة السويس هتروح لمين؟', description:'نموذج لعرض حلقة مصورة. يضاف رابط الحلقة والمعاينة لاحقًا.', image:'assets/images/hero-canal.svg', videoUrl:'', duration:5, effect:'fade', href:'videos.html', sample:true},
    {type:'short', title:'سؤال يستحق الإجابة', description:'نموذج لعرض المقاطع الرأسية دون قص.', image:'assets/images/hero-short.svg', videoUrl:'', duration:5, effect:'none', href:'shorts.html', sample:true},
    {type:'article', title:'ما وراء العناوين', description:'نموذج لعرض المقالات والتحليلات الصحفية.', image:'assets/images/hero-editorial.svg', duration:5, effect:'zoom-out', href:'articles.html', sample:true}
  ]
};
// Optional scene fields: titleSize (px), titleColor (#RRGGBB), font ('Cairo' or 'IBM Plex Sans Arabic'), position ('top','center','bottom'), youtubeId (11-character video ID), videoUrl (MP4/WebM), href (destination).
