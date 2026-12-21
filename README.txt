حصّل RCM — دليل التشغيل المجاني (رابط خاص + حفظ سحابي)
=====================================================
المجاني بالكامل: الاستضافة على Netlify + قاعدة البيانات والملفات على Supabase.
الرابط يكون مثل: hassil-rcm.netlify.app

الجزء الأول: قاعدة البيانات (Supabase) — 5 دقائق
1) ادخل https://supabase.com وسجّل حساب مجاني (بقوقل أو إيميل).
2) New project: الاسم hassil-rcm، المنطقة الأقرب (مثلًا Frankfurt أو Mumbai)، واحفظ كلمة مرور قاعدة البيانات عندك.
3) من القائمة: SQL Editor > New query > الصق محتوى ملف supabase-setup.sql كاملًا > Run.
   لازم تطلع Success.
4) Project Settings > API (أو Data API): انسخ
   - Project URL
   - anon public key
5) افتح ملف config.js بأي محرر نصوص (Notepad) والصق القيمتين بين علامات التنصيص، واحفظ.

الجزء الثاني: الرابط (Netlify)
6) ادخل https://app.netlify.com/drop وسجّل حساب مجاني.
7) اسحب مجلد hassil كاملًا وأفلته في الصفحة؛ يطلع لك رابط.
8) Site configuration > Change site name > اكتب hassil-rcm (أو أي اسم متاح).

الجزء الثالث: الربط النهائي
9) في Supabase: Authentication > URL Configuration > Site URL = رابطك (https://hassil-rcm.netlify.app) واحفظ.
10) افتح رابطك > "إنشاء حساب جديد" بإيميلك وكلمة مرور > أكّد من رسالة الإيميل > سجّل الدخول.
11) (للأمان) بعد ما تنشئ حسابك: Supabase > Authentication > Sign In / Providers > Email
    أطفئ "Allow new users to sign up" عشان ما أحد غيرك يسجل.

ملاحظات
- تفتح التطبيق من أي جهاز بنفس الإيميل وتلقى بياناتك.
- الخطة المجانية: 500MB بيانات + 1GB ملفات (تكفي سنوات لـ13 شركة).
- إذا ما فتحت التطبيق أسبوع كامل، Supabase يوقف المشروع مؤقتًا؛ تدخل لوحة Supabase وتضغط Restore، وبياناتك ما تضيع.
- خذ نسخة احتياطية من داخل التطبيق كل فترة واحفظها خارج الجهاز.
- لو تركت config.js فاضي، يشتغل التطبيق بحفظ محلي في المتصفح فقط.
- لتعديل التطبيق لاحقًا: عدّل الملفات واسحب المجلد مرة ثانية في Netlify (Deploys > Drag and drop).
