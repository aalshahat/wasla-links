<div align="center">

<img src="https://wasla-links.vercel.app/api/icon?size=512" width="128" height="128" alt="Wasla Links icon" />

# وصلة — Wasla Links

**واجهة عربية احترافية لاختصار الروابط عبر منصات متعددة — بمفتاح الـ API الخاص بيك**

[![Website](https://img.shields.io/badge/🌐_الموقع-wasla--links.vercel.app-FF3B30?style=for-the-badge)](https://wasla-links.vercel.app)
[![Latest Release](https://img.shields.io/github/v/release/aalshahat/wasla-links?style=for-the-badge&color=0B0B0B&label=APK)](https://github.com/aalshahat/wasla-links/releases/latest)
[![Flutter](https://img.shields.io/badge/Flutter-Dart-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Vercel](https://img.shields.io/badge/Deployed_on-Vercel-000000?style=for-the-badge&logo=vercel&logoColor=white)](https://wasla-links.vercel.app)
[![PWA](https://img.shields.io/badge/PWA-قابل_للتثبيت-5A0FC8?style=for-the-badge&logo=pwa&logoColor=white)](https://wasla-links.vercel.app)
[![Arabic RTL](https://img.shields.io/badge/العربية-RTL-FF3B30?style=for-the-badge)](#)

</div>

---

## ✨ المميزات

| الميزة | الوصف |
|---|---|
| 🔗 **أربع منصات** | Cuttly · Bitly · TinyURL · Short.io — كل منصة بمفتاحك الخاص |
| 📱 **تطبيق أندرويد** | مبني بـ Flutter وDart، متاح كـ APK في الـ Releases |
| 🌐 **نسخة ويب** | نفس المنصات الأربع، قابلة للتثبيت كتطبيق PWA من المتصفح |
| 🎨 **هوية موحدة** | أيقونة واحدة وتصميم داكن بسيط على الويب والأندرويد |
| 📊 **إحصائيات** | متابعة عدد النقرات للمنصات اللي بتدعمها (Cuttly وBitly) |
| 🧾 **سجل روابط** | بحث ونسخ ومشاركة وحذف، مع شارة المنصة لكل رابط |
| 🔳 **QR Code** | كود QR لكل رابط مختصر في التطبيق |
| 🔐 **خصوصية** | مفيش تسجيل دخول — مفاتيحك وروابطك على جهازك بس |

## 🚀 جرّب دلوقتي

- **الويب:** https://wasla-links.vercel.app
- **أندرويد:** حمّل أحدث APK من [Releases](https://github.com/aalshahat/wasla-links/releases/latest)

## 🔑 المنصات المدعومة

| المنصة | منين تجيب المفتاح؟ | اسم مخصص | إحصائيات |
|---|---|:---:|:---:|
| [Cuttly](https://cutt.ly) | حسابك ← Edit Account ← API Key | ✅ | ✅ |
| [Bitly](https://bitly.com) | Settings ← API ← Access Token | ✅ | ✅ |
| [TinyURL](https://tinyurl.com) | توكن من [api.tinyurl.com](https://api.tinyurl.com) | ✅ | ❌ مدفوعة |
| [Short.io](https://short.io) | Integrations ← API Key + دومين مفعّل | ✅ | ❌ |

> كل مستخدم بيستخدم مفتاح حسابه هو. المفاتيح بتتحفظ محليًا على الجهاز
> (localStorage في الويب، وتخزين التطبيق في الأندرويد) وبتتبعت للمنصة وقت
> التقصير بس، عبر وسيط صغير تابع للموقع لتجاوز حجب المتصفحات (CORS)،
> ومبتتخزنش على أي سيرفر.

## 🛠️ التشغيل محليًا

### نسخة الويب

الموقع ثابت (HTML/CSS/JS) + دوال وسيطة على Vercel في مجلد `api/`:

```bash
# أي سيرفر ثابت هيشغّل الواجهة، لكن الوسطاء محتاجين Vercel:
npm i -g vercel
vercel dev
```

### تطبيق Flutter

```bash
cd app
flutter pub get
flutter run                 # تشغيل على جهاز أو محاكي
flutter build apk --release # بناء APK
flutter build web           # بناء نسخة ويب
```

## 📦 النشر والإصدارات

- **الويب:** أي دفع على فرع `main` بينشر تلقائيًا على Vercel.
- **الأندرويد:** GitHub Actions بيبني الـ APK وينشره في Release عند
  تشغيل Workflow يدويًا برقم نسخة أو دفع Tag بصيغة `v*`.

## 🗂️ بنية المشروع

```text
wasla-links/
├── index.html              # واجهة الويب (عربي RTL)
├── manifest.webmanifest    # إعدادات التثبيت كتطبيق PWA
├── sw.js                   # Service Worker
├── api/
│   ├── cuttly.js           # وسيط Cuttly
│   ├── proxy.js            # وسيط Bitly / TinyURL / Short.io
│   └── icon.js             # الأيقونة الموحدة للويب
├── app/                    # تطبيق Flutter (Dart)
│   ├── lib/                # الشاشات والمنصات والخدمات
│   └── android/            # إعدادات أندرويد والأيقونة
└── android/                # غلاف أندرويد بسيط (النسخة الأولى)
```

## 🧰 التقنيات

![Dart](https://img.shields.io/badge/Dart-0175C2?style=flat-square&logo=dart&logoColor=white)
![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)
![JavaScript](https://img.shields.io/badge/JavaScript-F7DF1E?style=flat-square&logo=javascript&logoColor=black)
![HTML5](https://img.shields.io/badge/HTML5-E34F26?style=flat-square&logo=html5&logoColor=white)
![CSS3](https://img.shields.io/badge/CSS3-1572B6?style=flat-square&logo=css3&logoColor=white)
![Vercel](https://img.shields.io/badge/Vercel-000000?style=flat-square&logo=vercel&logoColor=white)
![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-2088FF?style=flat-square&logo=githubactions&logoColor=white)

---

<div align="center">

واجهة مستقلة مبنية على واجهات برمجة المنصات الرسمية — كل مستخدم بمفتاح حسابه.

**[🌐 الموقع](https://wasla-links.vercel.app)** · **[📱 تحميل APK](https://github.com/aalshahat/wasla-links/releases/latest)** · **[🐛 الإبلاغ عن مشكلة](https://github.com/aalshahat/wasla-links/issues)**

</div>
