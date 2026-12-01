(() => {
  'use strict';
  const data = window.finjanFooterData;
  const en = document.documentElement.lang === 'en';
  const local = (ar, eng) => en ? eng : ar;
  const lang = en ? 'en' : 'ar';
  const host = document.querySelector('site-footer');
  if (!host || !data) return;
  const paths = [['index','الرئيسية','Home'],['videos','الفيديوهات','Videos'],['articles','المقالات','Articles'],['beyond','ما لا نراه','Beyond the Headlines'],['live','البث المباشر','Live'],['about','عن محمد','About Mohamed'],['contact','التواصل','Contact'],['opinion','شاركنا رأيك','Share your opinion']];
  const icons = {
    youtube:'<rect x="3" y="5" width="18" height="14" rx="4"/><path d="m10 9 5 3-5 3z" fill="currentColor" stroke="none"/>',
    facebook:'<path d="M14 21v-8h3l.5-3H14V8c0-1 .4-2 2-2h2V3h-3c-3 0-5 2-5 5v2H7v3h3v8"/>',
    instagram:'<rect x="3" y="3" width="18" height="18" rx="5"/><circle cx="12" cy="12" r="4"/><circle cx="17.5" cy="6.5" r=".8" fill="currentColor"/>',
    tiktok:'<path d="M14 3v12a5 5 0 1 1-5-5m5-7c1 4 3 5 7 5"/>',
    up:'<path d="m6 14 6-6 6 6"/>'
  };
  const svg = key => `<svg viewBox="0 0 24 24" width="21" height="21" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${icons[key]}</svg>`;
  const footer = document.createElement('footer');footer.className='finjan-footer';
  footer.innerHTML=`<div class="ff-inner"><a class="ff-brand" href="index.html"><img src="${document.documentElement.dataset.theme==='light'?'assets/images/logo-light.webp':'assets/images/logo-dark.webp'}" alt="" width="230"><span class="ff-sr"></span></a><nav class="ff-nav" aria-label="${local('روابط الفوتر','Footer navigation')}"></nav><div class="ff-social" aria-label="${local('منصات التواصل','Social platforms')}"></div><div class="ff-bottom"><small class="ff-rights"></small><button class="ff-top" type="button" aria-label="${local('العودة لأعلى الصفحة','Back to top')}">${svg('up')}<span>${local('إلى الأعلى','Back to top')}</span></button></div></div>`;
  footer.querySelector('.ff-sr').textContent=data.brand[lang];
  for(const [key,ar,eng] of paths){const a=document.createElement('a');a.href=key+'.html';a.textContent=local(ar,eng);if(document.body.dataset.page===key)a.setAttribute('aria-current','page');footer.querySelector('.ff-nav').append(a);}
  const names={youtube:'YouTube',facebook:'Facebook',instagram:'Instagram',tiktok:'TikTok'};
  for(const [key,name] of Object.entries(names)){
    let url;try{const u=new URL(data.social[key]);if(u.protocol==='https:')url=u.href;}catch{}
    const el=document.createElement(url?'a':'span');el.className='ff-social-icon';el.innerHTML=svg(key);
    if(url){el.href=url;el.target='_blank';el.rel='noopener noreferrer';el.setAttribute('aria-label',name);}else{el.classList.add('ff-unlinked');el.setAttribute('role','img');el.setAttribute('aria-label',name+' — '+local('الرابط لم يضف بعد','Link not configured'));el.title=el.getAttribute('aria-label');}
    footer.querySelector('.ff-social').append(el);
  }
  footer.querySelector('.ff-rights').textContent=`© ${new Date().getFullYear()} ${data.brand[lang]} · ${data.rights[lang]}`;
  footer.querySelector('.ff-top').addEventListener('click',()=>window.scrollTo({top:0,behavior:matchMedia('(prefers-reduced-motion: reduce)').matches?'auto':'smooth'}));
  host.replaceChildren(footer);const logo=footer.querySelector('.ff-brand img');new MutationObserver(()=>{logo.src=document.documentElement.dataset.theme==='light'?'assets/images/logo-light.webp':'assets/images/logo-dark.webp'}).observe(document.documentElement,{attributes:true,attributeFilter:['data-theme']});
})();
