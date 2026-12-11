FINJAN V7.1 — Visual update
رفع css/finjan-contact.css وjs/finjan-contact.js ثم js/main.js في نفس مسارات V7.0. لا SQL جديد. لا تعديل على Cloudflare أو finjan-hub.js.
contact-config.example.json مثال للتهيئة المركزية وليس ملفًا للنشر تلقائيًا. الإعدادات الجديدة اختيارية وتندمج مع الإعدادات القديمة عند القراءة. visual: المسافات والحواف والحركات. hero: mode (glow/static/video/gradient), image, mobileImage, position, mobilePosition, overlay, glow, kicker. hub/partners/story: image, position؛ partners/story: layout (normal/reverse).
الصور المعتمدة لم تصل في الحزمة؛ الخلفيات المتدرجة بديل مؤقت، ولا توجد صور وهمية. لا تُفعّل المرفقات أو تغيّر نظام الرسائل في هذا الإصدار. لا لوحة تحرير جديدة.
معاينة محلية: افتح preview/contact.html بعد فك الضغط (واجهة زائر تجريبية دون اتصال بقاعدة البيانات).
الاسترجاع: ارفع الملفات الثلاثة من rollback-v7.0 إلى مساراتها الأصلية.
اختبارات: node --check للملفين. لا اختبار على الموقع الفعلي أو الأجهزة الحقيقية.
