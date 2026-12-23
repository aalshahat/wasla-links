# وصلة — Wasla Links

واجهة عربية عامة لاختصار الروابط عبر Cuttly Regular API.
كل زائر يستخدم مفتاح الـ API الخاص بحسابه هو، ويُحفظ المفتاح في متصفحه فقط.
التطبيق قابل للتثبيت من المتصفح (PWA).

## البنية
- `index.html` — الواجهة (ملف واحد)
- `api/cuttly.js` — وسيط Vercel Serverless يمرر الطلبات إلى Cuttly لأن Cuttly لا يرسل ترويسات CORS
- `manifest.webmanifest` + `sw.js` + `icons/` — ملفات التثبيت كتطبيق

## النشر
المشروع مربوط بـ Vercel: أي تعديل يُدفع إلى فرع `main` يُنشر تلقائيًا.
