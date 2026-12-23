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
  String get saveQr => _p("حفظ QR", "Save QR");
  String get shareQr => _p("مشاركة QR", "Share QR");
  String get qrShareSubject =>
      _p("رمز QR من وصلة", "QR code from Wasla");
  String get qrExportFailed => _p(
      "معرفناش نجهز صورة الـ QR. حاول تاني.",
      "Couldn't prepare the QR image. Try again.");
  String get close => _p("إغلاق", "Close");
  String get copyLink => _p("نسخ الرابط", "Copy link");
  String get copiedShort => _p("اتنسخ الرابط القصير.", "Short link copied.");
  String get copied => _p("اتنسخ الرابط.", "Link copied.");
  String get shareSubject => _p("رابط قصير من وصلة", "Short link from Wasla");
  String get cantOpen => _p("معرفناش نفتح الرابط.", "Couldn't open the link.");

  // Providers
  String get providersTitle => _p("المنصات والمفاتيح", "Providers & Keys");
  String get providersSub => _p(
      "كل منصة بتشتغل بمفتاح حسابك الخاص. سجّل دخولك من الإعدادات عشان مفاتيحك وروابطك تتزامن على حسابك.",
      "Each provider works with your own account key. Sign in from Settings to sync keys and links to your account.");
  String pasteKeyFirst(String name) =>
      _p("الصق مفتاح $name الأول.", "Paste your $name key first.");
  String needsDomain(String name) => _p("$name محتاج النطاق المرتبط بحسابك.",
      "$name needs the domain linked to your account.");
  String keySaved(String name) =>
      _p("اتحفظ مفتاح $name.", "$name key saved.");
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

  /// Verified free-plan limits per provider (official pricing/help, Dec 2026).
  String providerLimits(String providerId) {
    switch (providerId) {
      case "bitly":
        return _p(
            "المجاني: 5 روابط و3 أسماء مخصصة بس في الشهر، والروابط ممكن يظهر عليها إعلان، والإحصائيات والدومين الخاص مدفوعين. كل رابط بيتحسب من الـ5.",
            "Free: only 5 links and 3 custom names per month, free links may show an ad, and analytics plus branded domains are paid. Every link counts toward the 5.");
      case "tinyurl":
        return _p(
            "المجاني: 30 رابط في الشهر، الاسم المخصص متاح، والروابط مش بتنتهي. مفيش إحصائيات ولا تعديل/حذف ولا دومين خاص في المجاني.",
            "Free: 30 links per month, custom aliases included, links never expire. No analytics, editing/deleting, or custom domain on free.");
      case "shortio":
        return _p(
            "المجاني: 1000 رابط إجمالًا طول عمر الحساب (مش كل شهر)، 5 دومينات، وإحصائيات لحد 50 ألف نقرة شهريًا. لازم دومين مفعّل، وانتهاء الروابط مدفوع.",
            "Free: 1,000 links total over the account's life (not per month), 5 domains, stats up to 50k tracked clicks/month. Activated domain required; link expiration is paid.");
      default:
        return _p(
            "المجاني: 30 رابط و3 أسماء مخصصة بس في الشهر (بيتصفّروا أول الشهر)، 3 طلبات API في الدقيقة، وإحصائيات آخر 30 يوم.",
            "Free: 30 links and only 3 custom names per month (reset on the 1st), 3 API requests/minute, 30 days of analytics.");
    }
  }

  /// Inline warning shown while typing a custom alias.
  String aliasLimitHint(String providerId) {
    switch (providerId) {
      case "bitly":
        return _p(
            "⚠️ الاسم ده هيتحسب من حد Bitly المجاني: 3 أسماء بس في الشهر (و5 روابط شهرية).",
            "⚠️ This name counts toward Bitly's free limit: only 3 custom names/month (and 5 links/month).");
      case "tinyurl":
        return _p(
            "الاسم المخصص متاح في TinyURL المجاني، والرابط بيتحسب من 30 رابط في الشهر.",
            "Custom aliases are included on TinyURL free; this counts toward 30 links/month.");
      case "shortio":
        return _p(
            "الرابط بيتحسب من حد Short.io المجاني: 1000 رابط إجمالًا طول عمر الحساب.",
            "This counts toward Short.io's free limit: 1,000 links total over the account's life.");
      default:
        return _p(
            "⚠️ الاسم ده هيتحسب من حد Cuttly المجاني: 3 تعديلات اسم بس في الشهر (بيتصفّر أول الشهر). بعدها تقصّر عادي من غير اسم مخصص.",
            "⚠️ This name counts toward Cuttly's free limit: only 3 name edits/month (resets on the 1st). After that, shortening without a custom name still works.");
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
      "تطبيق لاختصار الروابط عبر Cuttly وBitly وTinyURL وShort.io، كل منصة بمفتاح حسابك الخاص. اعمل حساب عشان روابطك ومفاتيحك تتزامن وترجعلك على أي جهاز.",
      "A link shortener for Cuttly, Bitly, TinyURL and Short.io, each with your own account key. Create an account to sync your links and keys across devices.");
  String get yourData => _p("بياناتك", "Your data");
  String savedLinks(int n) => _p("روابط محفوظة: $n", "Saved links: $n");
  String defaultProviderIs(String name) =>
      _p("المنصة الافتراضية: $name", "Default provider: $name");
  String get clearAll => _p("مسح كل البيانات", "Clear all data");
  String get clearTitle => _p("مسح كل البيانات؟", "Clear all data?");
  String get clearBody => _p(
      "هنمسح روابطك ومفاتيح المنصات وإعداداتك نهائيًا من الجهاز، ومن حسابك لو مسجل دخول. الروابط نفسها هتفضل شغالة عند المنصات.",
      "This permanently deletes your links, provider keys and settings from this device, and from your account if signed in. The links themselves keep working at the providers.");
  String get clearConfirm => _p("مسح الكل", "Clear all");
  String get cleared => _p("اتمسحت كل البيانات.", "All data cleared.");
  String get contact => _p("تواصل معانا", "Contact");
  String get contactSub => _p(
      "تابعنا أو كلّمنا من أي مكان من دول.",
      "Follow or reach us through any of these.");
  String get facebook => _p("فيسبوك", "Facebook");
  String get facebookSub => _p("حساب أحمد الشحات", "Ahmed Al Shahat");
  String get website => _p("الموقع", "Website");
  String get github => _p("GitHub", "GitHub");
  String get githubSub => _p("الكود المفتوح والإصدارات", "Source code & releases");
  String get showKey => _p("إظهار المفتاح", "Show key");
  String get hideKey => _p("إخفاء المفتاح", "Hide key");


  // Account / sync
  String get account => _p("الحساب والمزامنة", "Account & Sync");
  String get accountSub => _p(
      "اعمل حساب عشان روابطك ومفاتيحك تتحفظ وتتزامن، ولو مسحت التطبيق أو غيّرت موبايلك ترجعلك كلها بتسجيل الدخول.",
      "Create an account so your links and keys are saved and synced. Reinstall or switch phones, sign in, and everything comes back.");
  String get email => _p("البريد الإلكتروني", "Email");
  String get sendMagicLink => _p("ابعت رابط الدخول", "Send magic link");
  String get sendingLink => _p("بنبعت الرابط...", "Sending link...");
  String magicLinkSent(String email) => _p(
      "بعتنا رابط دخول لـ $email. افتحه من نفس الجهاز ده — ولو موصلش، شيّك على السبام.",
      "We sent a sign-in link to $email. Open it on this device — if it is not there, check Spam.");
  String get orDivider => _p("أو", "or");
  String get continueGoogle => _p("المتابعة بحساب Google", "Continue with Google");
  String get signingIn => _p("بنسجل دخولك...", "Signing you in...");
  String get signedInAs => _p("مسجل دخولك بـ", "Signed in as");
  String get signOut => _p("تسجيل الخروج", "Sign out");
  String get signedOut => _p(
      "بياناتك لسه على الجهاز ده، ونسختها محفوظة في حسابك.",
      "Your data stays on this device, and a copy is saved in your account.");
  String get syncSynced => _p("متزامن مع حسابك ✓", "Synced with your account ✓");

  // Floating auth toasts (title + message pairs)
  String get toastCheckEmail =>
      _p("شيّك على إيميلك 📩", "Check your email 📩");
  String get toastWelcomeBack => _p("أهلًا بيك تاني 👋", "Welcome back 👋");
  String signedInToast(String who) => _p(
      "اتسجل دخولك بـ $who، وروابطك ومفاتيحك بتتزامن مع حسابك.",
      "You're signed in as $who. Your links and keys now sync with your account.");
  String get toastSignedOut => _p("اتسجل خروجك", "Signed out");
  String get toastAuthProblem =>
      _p("مشكلة في تسجيل الدخول", "Sign-in problem");
  String get toastSyncProblem => _p("المزامنة وقفت مؤقتًا", "Sync paused");
  String get toastSyncRestored => _p("المزامنة رجعت ✓", "Sync is back ✓");
  String get syncRestoredMsg => _p(
      "بياناتك اتزامنت مع حسابك خلاص.",
      "Your data is synced with your account again.");
  String get syncSyncing => _p("بنزامن بياناتك...", "Syncing your data...");
  String get syncError => _p(
      "المزامنة وقفت مؤقتًا. بياناتك محفوظة على الجهاز وهتتزامن لما الاتصال يرجع.",
      "Sync hit a snag. Your data is saved on this device and will sync when the connection is back.");
  String get syncLocalOnly => _p(
      "مش مسجل دخول: بياناتك على الجهاز ده بس.",
      "Not signed in: your data lives on this device only.");
  String get accountUnavailable => _p(
      "تسجيل الدخول لسه مش مفعّل في النسخة دي. بياناتك محفوظة على جهازك عادي.",
      "Sign-in isn't enabled in this build yet. Your data is saved on your device as usual.");
  String get enterEmail => _p("اكتب بريدك الإلكتروني الأول.", "Enter your email first.");
  String get invalidEmail =>
      _p("البريد الإلكتروني ده مش صحيح.", "That email address doesn't look right.");

  String authError(String key) {
    switch (key) {
      case "unavailable":
        return accountUnavailable;
      case "invalid_email":
        return invalidEmail;
      case "email_needed":
        return _p(
            "افتح رابط الدخول من نفس الجهاز اللي طلبته منه، أو اطلب رابط جديد من هنا.",
            "Open the sign-in link on the same device you requested it from, or request a new link here.");
      case "link_expired":
        return _p("رابط الدخول انتهت صلاحيته أو اتستخدم قبل كده. اطلب رابط جديد.",
            "That sign-in link expired or was already used. Request a new one.");
      case "too_many":
        return _p("طلبات كتير في وقت قصير. استنى شوية وحاول تاني.",
            "Too many requests. Wait a bit and try again.");
      case "network":
        return _p("معرفناش نوصل للخدمة. اتأكد من اتصالك وحاول تاني.",
            "Couldn't reach the service. Check your connection and try again.");
      case "not_enabled":
        return _p("طريقة الدخول دي لسه مش مفعّلة. جرّب الطريقة التانية.",
            "This sign-in method isn't enabled yet. Try the other one.");
      case "different_credential":
        return _p("الإيميل ده مسجل بطريقة دخول تانية. جرّب الطريقة التانية.",
            "This email is registered with a different sign-in method. Try the other one.");
      case "cancelled":
        return _p("اتلغى تسجيل الدخول.", "Sign-in was cancelled.");
      case "user_disabled":
        return _p("الحساب ده موقوف.", "This account has been disabled.");
      default:
        return _p("حصلت مشكلة في تسجيل الدخول. حاول تاني.",
            "Something went wrong signing in. Try again.");
    }
  }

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
        return _p(
            "وصلت لحد خطتك في Cuttly الشهر ده (المجاني: 30 رابط و3 أسماء مخصصة). الحد بيتصفّر أول الشهر، أو سيب الاسم المخصص فاضي لو المشكلة فيه.",
            "You hit your Cuttly plan limit this month (free: 30 links, 3 custom names). It resets on the 1st — or leave the custom name empty if that is the limit you hit.");
      case "plan_limit":
        return _p(
            "وصلت لحد خطتك المجانية في $provider الشهر ده. الحد بيتصفّر أول الشهر الجاي، أو راجع خطتك عند المنصة.",
            "You hit your free-plan limit on $provider this month. It resets on the 1st, or check your plan at the provider.");
      case "alias_limit":
        return _p(
            "وصلت لحد الأسماء المخصصة في خطتك المجانية على $provider (3 في الشهر، بيتصفّر أول الشهر). سيب الاسم فاضي عشان تقصّر باسم تلقائي.",
            "You hit the custom-name limit of your free $provider plan (3/month, resets on the 1st). Leave the name empty to shorten with an automatic name.");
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
