# وصلة — Wasla Links (Flutter)

تطبيق عربي (RTL) لاختصار الروابط عبر منصات متعددة، كل منصة بمفتاح الـ API
الخاص بالمستخدم نفسه. **مفيش تسجيل دخول ومفيش سحابة**: المفاتيح وسجل
الروابط والإعدادات محفوظة على الجهاز بس (`shared_preferences`).

## المنصات المدعومة

| المنصة | طريقة الإنشاء | الإحصائيات |
|---|---|---|
| Cuttly | `GET cutt.ly/api/api.php?key=&short=&name=` (نجاح = status 7) | ✅ `&stats=` |
| Bitly | `POST api-ssl.bitly.com/v4/shorten` Bearer (الاسم المخصص عبر `/v4/bitlinks` + `keyword`) | ✅ `/v4/bitlinks/{id}/clicks/summary` |
| TinyURL | `POST api.tinyurl.com/create` Bearer، JSON `{url, domain, alias}` | ❌ (مدفوعة) |
| Short.io | `POST api.short.io/links`، المفتاح خام في `Authorization` بدون Bearer، ونطاق مرتبط بالحساب مطلوب | ❌ في v1 |

## CORS على الويب

- **Cuttly** لا يرسل CORS headers، فنسخة الويب تمر عبر الوسيط
  `https://wasla-links.vercel.app/api/cuttly` (`kIsWeb`)، والموبايل يتصل مباشرة.
- **Bitly / TinyURL**: غير موثّق أنهما يدعمان CORS للمتصفح؛ لو اتحجبا على
  الويب يحتاجان وسيطًا مشابهًا. على الموبايل يعملان مباشرة.
- **Short.io**: عنده مفتاح عام + `POST /links/public` للمتصفح؛ نقطة
  المفتاح السري المستخدمة هنا قد تُحجب على الويب.

## التشغيل والبناء

```bash
flutter pub get
flutter run                 # موبايل/محاكي
flutter build apk --release # APK (توقيع debug حاليًا)
flutter build web --release # نسخة ويب PWA
```

ملحوظة: مجلدا `android/` و`web/` مكتوبان يدويًا بدون Gradle wrapper jar؛
الـ CI (`.github/workflows/flutter-release.yml`) يولّد مشروعًا مؤقتًا
وينسخ الملفات الناقصة فقط قبل البناء. محليًا شغّل
`flutter create --org com.aalshahat --project-name wasla_links .` مرة واحدة
لو احتجت الـ wrapper (راجع أي ملفات يعيد توليدها قبل الـ commit).

## البنية

```
lib/
  main.dart            # التطبيق + شريط التنقل (5 صفحات)
  models/short_link.dart
  providers/           # تجريد المنصات + تنفيذ لكل منصة
  services/app_state.dart  # حالة + تخزين محلي
  screens/             # الرئيسية، روابطي، الإحصائيات، المنصات، الإعدادات
  widgets/             # بطاقة الرابط (نسخ/مشاركة/QR) وعناصر مشتركة
  theme/app_theme.dart # داكن، أسود/أبيض/أحمر، خط Cairo
assets/icon/icon.png   # أيقونة التطبيق 1024×1024
```

## TODO

- توقيع رسمي (keystore) قبل أي نشر على متجر.
- التحقق من CORS لباقي المنصات على الويب وإضافة وسيط عند الحاجة.
- إحصائيات Short.io (تحتاج domain id ومضيف statistics.short.io).
