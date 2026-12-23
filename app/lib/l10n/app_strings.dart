import "package:flutter/widgets.dart";

/// Lightweight bilingual strings (Arabic default, English optional).
/// No codegen: typed getters + a few parameterized helpers.
class AppStrings {
  const AppStrings(this.lang);
  final String lang; // "ar" | "en"
  bool get isAr => lang != "en";

  factory AppStrings.of(BuildContext context) =>
      AppStrings(Localizations.localeOf(context).languageCode);

  String _p(String ar, String en) => isAr ? ar : en;

  String get appName => _p("وصلة", "Wasla");
  String get navHome => _p("الرئيسية", "Home");
  String get navLinks => _p("روابطي", "My Links");
  String get navStats => _p("الإحصائيات", "Stats");
  String get navProviders => _p("المنصات", "Providers");
  String get navSettings => _p("الإعدادات", "Settings");
  String get language => _p("اللغة", "Language");
  String get switchLanguage => _p("Switch to English", "التبديل للعربية");

  // Home
  String get welcome => _p("أهلًا بيك في وصلة", "Welcome to Wasla");
  String get welcomeSub => _p(
      "الصق الرابط الطويل واختار المنصة، وهنقصّره بمفتاحك الخاص.",
      "Paste a long link, pick a provider, and we shorten it with your own key.");
  String get shortenNew => _p("تقصير رابط جديد", "Shorten a new link");
  String get longUrl => _p("الرابط الطويل", "Long URL");
  String get pasteUrlFirst => _p("الصق الرابط الأول.", "Paste a link first.");
  String get enterValidUrl => _p("اكتب رابط صحيح.", "Enter a valid URL.");
  String get customAlias => _p("اسم مخصص (اختياري)", "Custom alias (optional)");
  String get aliasInvalid => _p("الاسم المخصص حروف وأرقام وشرطة بس.",
      "Alias: letters, numbers and dashes only.");
  String get provider => _p("المنصة", "Provider");
  String missingKeyHint(String name) => _p(
      "لسه مضفتش مفتاح $name. ضيفه من صفحة المنصات عشان تقدر تقصّر.",
      "You haven't added a $name key yet. Add it from the Providers tab to shorten links.");
  String addKeyFirst(String name) => _p(
      "ضيف مفتاح $name الأول من صفحة المنصات.",
      "Add your $name key first from the Providers tab.");
  String get shortening => _p("بنقصّر...", "Shortening...");
  String get shortenBtn => _p("قصّر الرابط", "Shorten link");
  String get shortenedSaved =>
      _p("اتقصّر الرابط واتحفظ في روابطك.", "Link shortened and saved to My Links.");
  String get yourShortReady => _p("رابطك القصير جاهز", "Your short link is ready");
  String get recentLinks => _p("أحدث روابطك", "Your latest links");

  // Links
  String myLinksCount(int n) => _p("روابطي ($n)", "My Links ($n)");
  String get searchLinks => _p("ابحث في روابطك...", "Search your links...");
  String get all => _p("الكل", "All");
  String get noLinksYet => _p("لسه معندكش روابط", "No links yet");
  String get noMatches => _p("مفيش روابط مطابقة", "No matching links");
  String get noLinksSub => _p("قصّر أول رابط ليك وهيظهر هنا على جهازك.",
      "Shorten your first link and it will show up here on your device.");
  String get noMatchesSub => _p("جرّب كلمة بحث تانية أو غيّر فلتر المنصة.",
      "Try another search term or change the provider filter.");
  String get shortenALink => _p("قصّر رابط", "Shorten a link");
  String get deleteFromMine => _p("حذف الرابط من روابطي؟", "Delete this link from My Links?");
  String deleteBody(String url) => _p(
      "هنشيل $url من قائمتك في وصلة بس، والرابط نفسه هيفضل شغال عند المنصة.",
      "This removes $url from your Wasla list only; the link itself keeps working at the provider.");
  String get cancel => _p("إلغاء", "Cancel");
  String get delete => _p("حذف", "Delete");
  String get linkDeleted => _p("اتحذف الرابط من روابطك.", "Link deleted from My Links.");
  String statsUnavailable(String name) => _p(
      "إحصائيات $name غير متاحة للرابط ده.", "$name stats aren't available for this link.");
  String clicksUpdated(int n) =>
      _p("اتحدثت النقرات: $n.", "Clicks updated: $n.");

  // Link card / common
  String clicksCount(int n) => _p("$n نقرة", "$n clicks");
  String get copy => _p("نسخ", "Copy");
  String get share => _p("مشاركة", "Share");
  String get clicks => _p("النقرات", "Clicks");
  String get deleteTooltip => _p("حذف من روابطي", "Delete from My Links");
  String get qrTitle => _p("رمز QR للرابط", "Link QR code");
  String get close => _p("إغلاق", "Close");
  String get copyLink => _p("نسخ الرابط", "Copy link");
  String get copiedShort => _p("اتنسخ الرابط القصير.", "Short link copied.");
  String get copied => _p("اتنسخ الرابط.", "Link copied.");
  String get shareSubject => _p("رابط قصير من وصلة", "Short link from Wasla");
  String get cantOpen => _p("معرفناش نفتح الرابط.", "Couldn't open the link.");

  // Providers
  String get providersTitle => _p("المنصات والمفاتيح", "Providers & Keys");
  String get providersSub => _p(
      "كل منصة بتشتغل بمفتاح حسابك الخاص. مفاتيحك محفوظة على جهازك بس، ومبتطلعش براه.",
      "Each provider works with your own account key. Keys stay on your device only.");
  String pasteKeyFirst(String name) =>
      _p("الصق مفتاح $name الأول.", "Paste your $name key first.");
  String needsDomain(String name) => _p("$name محتاج النطاق المرتبط بحسابك.",
      "$name needs the domain linked to your account.");
  String keySaved(String name) =>
      _p("اتحفظ مفتاح $name على جهازك.", "$name key saved on your device.");
  String get pasteKeyToTest =>
      _p("الصق المفتاح الأول عشان نختبره.", "Paste the key first so we can test it.");
  String keyWorks(String name) => _p(
      "مفتاح $name شغال تمام. اتعمل رابط تجريبي عند المنصة.",
      "Your $name key works. A test link was created at the provider.");
  String keyDeleted(String name) =>
      _p("اتحذف مفتاح $name.", "$name key deleted.");
  String get connected => _p("متصلة بمفتاحك", "Connected with your key");
  String get notConnected => _p("لسه مش متصلة", "Not connected yet");
  String get defaultChip => _p("الافتراضية", "Default");
  String get apiKey => _p("مفتاح الـ API", "API Key");
  String get domainRequired =>
      _p("النطاق المرتبط بحسابك (مطلوب)", "Domain linked to your account (required)");
  String get domainOptional => _p("نطاق مخصص (اختياري)", "Custom domain (optional)");
  String get saving => _p("بنحفظ...", "Saving...");
  String get save => _p("حفظ", "Save");
  String get deleteKey => _p("حذف المفتاح", "Delete key");
  String get whereKey => _p("منين أجيب المفتاح؟", "Where do I get the key?");
  String get testKey => _p("اختبار المفتاح", "Test key");
  String get makeDefault =>
      _p("خليها المنصة الافتراضية", "Make it the default provider");

  String keyHint(String providerId) {
    switch (providerId) {
      case "bitly":
        return _p("اعمل Access Token من إعدادات Bitly: Settings ثم Developer ثم API.",
            "Create an Access Token in Bitly settings: Settings → Developer → API.");
      case "tinyurl":
        return _p("اعمل API Token من صفحة المطورين في حساب TinyURL وفعّل صلاحية إنشاء الروابط.",
            "Create an API Token from TinyURL's developer page and enable link creation.");
      case "shortio":
        return _p("اعمل Secret API Key من إعدادات Short.io: Integrations & API، واكتب نطاقك المرتبط بالحساب.",
            "Create a Secret API Key in Short.io settings (Integrations & API) and enter your linked domain.");
      default:
        return _p("هتلاقي مفتاحك في حساب Cuttly من صفحة Edit Account.",
            "Find your key in your Cuttly account under Edit Account.");
    }
  }

  // Stats
  String get statsTitle => _p("الإحصائيات", "Statistics");
  String get refreshTooltip =>
      _p("تحديث النقرات من المنصات", "Refresh clicks from providers");
  String get statsSub => _p(
      "نقرات روابطك عبر كل المنصات. التحديث المباشر متاح لـ Cuttly وBitly.",
      "Clicks across all your providers. Live refresh works for Cuttly and Bitly.");
  String get totalClicks => _p("إجمالي النقرات", "Total clicks");
  String get totalLinks => _p("إجمالي الروابط", "Total links");
  String get providersUsed => _p("منصات مستخدمة", "Providers used");
  String get avgClicks => _p("متوسط النقرات", "Average clicks");
  String get linksByProvider => _p("الروابط حسب المنصة", "Links by provider");
  String linksCount(int n) => _p("$n رابط", "$n links");
  String get topClicked => _p("الأعلى نقرات", "Most clicked");
  String get noDataYet => _p("لسه مفيش بيانات", "No data yet");
  String get noDataSub => _p("قصّر روابط وشاركها، وهتظهر إحصائياتها هنا.",
      "Shorten and share links, and their stats will appear here.");
  String get noNewStats =>
      _p("مفيش إحصائيات جديدة متاحة.", "No new statistics available.");
  String statsUpdated(int n) =>
      _p("اتحدثت إحصائيات $n رابط.", "Updated stats for $n links.");

  // Settings
  String get settingsTitle => _p("الإعدادات", "Settings");
  String get about => _p("عن وصلة", "About Wasla");
  String get version => _p("الإصدار 2.0.0", "Version 2.0.0");
  String get aboutBody => _p(
      "تطبيق لاختصار الروابط عبر Cuttly وBitly وTinyURL وShort.io، كل منصة بمفتاح حسابك الخاص. مفيش تسجيل دخول: مفاتيحك وروابطك محفوظة على جهازك بس ومبتطلعش براه.",
      "A link shortener for Cuttly, Bitly, TinyURL and Short.io, each with your own account key. No sign-in: your keys and links stay on your device only.");
  String get yourData => _p("بياناتك على الجهاز", "Your on-device data");
  String savedLinks(int n) => _p("روابط محفوظة: $n", "Saved links: $n");
  String defaultProviderIs(String name) =>
      _p("المنصة الافتراضية: $name", "Default provider: $name");
  String get clearAll => _p("مسح كل البيانات", "Clear all data");
  String get clearTitle => _p("مسح كل البيانات؟", "Clear all data?");
  String get clearBody => _p(
      "هنمسح روابطك ومفاتيح المنصات وإعداداتك من الجهاز ده نهائيًا. الروابط نفسها هتفضل شغالة عند المنصات.",
      "This permanently deletes your links, provider keys and settings from this device. The links themselves keep working at the providers.");
  String get clearConfirm => _p("مسح الكل", "Clear all");
  String get cleared => _p("اتمسحت كل البيانات من الجهاز.", "All data cleared from this device.");

  // Provider errors (key-based)
  String providerError(String key, {String provider = "", int? code}) {
    switch (key) {
      case "network":
        return _p("معرفناش نوصل للمنصة. اتأكد من اتصالك بالإنترنت وحاول تاني.",
            "Couldn't reach the provider. Check your connection and try again.");
      case "alias_taken":
        return _p("الاسم المخصص مستخدم قبل كده. اختار اسم تاني.",
            "That alias is already taken. Pick another one.");
      case "alias_taken_domain":
        return _p("الاسم المخصص مستخدم قبل كده على النطاق ده. اختار اسم تاني.",
            "That alias is already taken on this domain. Pick another one.");
      case "domain_required":
        return _p("Short.io محتاج نطاق مرتبط بحسابك. ضيفه من صفحة المنصات الأول.",
            "Short.io needs a domain linked to your account. Add it from the Providers tab first.");
      case "cuttly_already":
        return _p("الرابط ده اتقصّر قبل كده بنفس الاسم.",
            "This link was already shortened with that name.");
      case "cuttly_invalid_url":
        return _p("الرابط المدخل غير صحيح.", "The entered URL is invalid.");
      case "cuttly_bad_key":
        return _p("مفتاح الـ API بتاع Cuttly غير صحيح. راجعه من صفحة المنصات.",
            "Your Cuttly API key is invalid. Check it in the Providers tab.");
      case "cuttly_blocked":
        return _p("الرابط ده محظور عند Cuttly ومش هيتقصّر.",
            "This link is blocked by Cuttly and can't be shortened.");
      case "cuttly_blocked_domain":
        return _p("الرابط ده من نطاق محظور عند Cuttly.",
            "This link is from a domain blocked by Cuttly.");
      case "cuttly_limit":
        return _p("وصلت لحد طلبات خطتك في Cuttly. استنى دقيقة وحاول تاني.",
            "You hit your Cuttly plan's request limit. Wait a minute and try again.");
      case "cuttly_rejected":
        return _p("Cuttly رفض الطلب. اتأكد من الرابط والمفتاح وحاول تاني.",
            "Cuttly rejected the request. Check the link and key and try again.");
      case "http_400":
        return _p("الطلب غير صحيح. اتأكد من الرابط والاسم المخصص وحاول تاني.",
            "Invalid request. Check the link and alias and try again.");
      case "http_401":
        return _p("مفتاح الـ API بتاع $provider غير صحيح أو مش مفعّل. راجعه من صفحة المنصات.",
            "Your $provider API key is invalid or inactive. Check it in the Providers tab.");
      case "http_402":
        return _p("خطتك في $provider لا تشمل هذه الميزة أو وصلت لحد الخطة.",
            "Your $provider plan doesn't include this feature or hit its limit.");
      case "http_404":
        return _p("الرابط أو النطاق غير موجود في $provider.",
            "The link or domain wasn't found in $provider.");
      case "http_422":
        return _p("البيانات المرسلة غير مقبولة عند $provider. راجع الرابط والاسم المخصص.",
            "$provider rejected the data sent. Check the link and alias.");
      case "http_429":
        return _p("وصلت لحد طلبات $provider. استنى شوية وحاول تاني.",
            "You hit $provider's request limit. Wait a bit and try again.");
      default:
        return _p("حصل خطأ من $provider (كود $code). حاول تاني بعد شوية.",
            "$provider returned an error (code $code). Try again later.");
    }
  }
}
