/// Persian text for every diagnostic finding the bundled core can report.
///
/// The core emits Russian text (`title_ru`, `explanation_ru`, `action_hint_ru`);
/// the app shows Persian copy keyed by the stable English `id`, and falls back to
/// the original text (clearly labelled) for ids it does not know yet — so a new
/// core version never produces an empty card.
class FindingText {
  final String title;
  final String explanation;
  final String hint;

  const FindingText(this.title, this.explanation, this.hint);
}

const Map<String, FindingText> findingsFa = {
  'bypass_not_enabled': FindingText(
    'بایپس خاموش است',
    'سرویس پس‌زمینه نصب نیست و قواعد سیستمی بایپس فعال نشده‌اند.',
    'دکمهٔ «فعال‌سازی بایپس» را بزنید تا فایل‌ها پچ و DNS تنظیم شود.',
  ),
  'tun_vpn_fake_ip': FindingText(
    'VPN با حالت TUN در حال دخالت است',
    'یک VPN فعال (Clash / Mihomo / Sing-box / Throne / Amnezia) دی‌ان‌اس را به بازهٔ '
        'Fake-IP مثل 198.18.x.x یا 240.x.x.x تغییر داده و دامنه‌های گوگل را می‌رباید.',
    'اگر VPN خارجی است از «فقط پچ فایل‌ها» استفاده کنید؛ در غیر این صورت VPN را '
        'موقتاً خاموش کنید و دوباره فعال‌سازی را بزنید.',
  ),
  'account_license_3501': FindingText(
    'خطای لایسنس حساب گوگل (#3501)',
    'گوگل می‌گوید این حساب لایسنس یا دسترسی این محصول را ندارد. این محدودیت سمت '
        'گوگل است و با تغییر شبکه حل نمی‌شود.',
    'با حساب گوگل دیگری وارد شوید یا وضعیت اشتراک و دسترسی حساب را بررسی کنید.',
  ),
  'account_verification_required': FindingText(
    'حساب گوگل نیاز به تأیید دارد',
    'گوگل برای این حساب تأیید هویت (Verification Required) خواسته است.',
    'مراحل تأیید حساب گوگل را کامل کنید یا از حساب دیگری استفاده کنید.',
  ),
  'account_ineligible': FindingText(
    'حساب به Gemini Code Assist دسترسی ندارد',
    'این حساب واجد شرایط استفاده از سرویس نیست (not eligible).',
    'حساب دیگری را امتحان کنید؛ این مورد با بایپس شبکه برطرف نمی‌شود.',
  ),
  'account_rate_limited': FindingText(
    'سقف درخواست حساب پر شده است',
    'سهمیهٔ درخواست‌های این حساب به پایان رسیده است.',
    'کمی صبر کنید تا سهمیه بازنشانی شود یا مدل دیگری را انتخاب کنید.',
  ),
  'agent_connection_failed': FindingText(
    'ارتباط با سرورهای Antigravity برقرار نشد',
    'کلاینت نتوانست به سرورهای گوگل وصل شود.',
    'اینترنت را بررسی کنید، سپس دوباره «فعال‌سازی بایپس» را بزنید.',
  ),
  'config_dir_root_owned': FindingText(
    'دسترسی به پوشهٔ تنظیمات کافی نیست',
    'پوشهٔ تنظیمات یا لاگ‌ها مالک root است و برنامه اجازهٔ نوشتن ندارد.',
    'برنامه را با دسترسی مدیر اجرا کنید یا مالکیت پوشه را به کاربر خود برگردانید.',
  ),
  'corrupt_client_binary': FindingText(
    'فایل باینری Antigravity خراب است',
    'فایل اجرایی کلاینت آسیب دیده و پچ با اطمینان اعمال نمی‌شود.',
    'Antigravity را از سایت رسمی دوباره نصب کنید، سپس بایپس را فعال کنید.',
  ),
  'dead_local_proxy': FindingText(
    'پروکسی محلی پاسخ نمی‌دهد',
    'تنظیم پروکسی محلی روی سیستم فعال است ولی چیزی روی آن پورت گوش نمی‌دهد.',
    'پروکسی/ابزار VPN را خاموش کنید یا تنظیم پروکسی ویندوز را به حالت خودکار برگردانید.',
  ),
  'direct_google_connection_leak': FindingText(
    'نشتی اتصال مستقیم به گوگل',
    'بخشی از ترافیک مستقیم و بدون عبور از مسیر بایپس به گوگل می‌رود.',
    'بایپس را دوباره فعال کنید و اگر VPN روشن است حالت «فقط پچ فایل‌ها» را امتحان کنید.',
  ),
  'web_direct_google_leak': FindingText(
    'سرویس‌های وب مستقیم به گوگل می‌روند',
    'درخواست‌های وب از مسیر بایپس عبور نمی‌کنند.',
    'حالت «فقط تنظیم DNS» را دوباره اجرا کنید و کش DNS را پاک کنید.',
  ),
  'dns_provider_passthrough': FindingText(
    'ارائه‌دهندهٔ DNS مسیر مستقیم داد',
    'ارائه‌دهندهٔ DoH به‌جای مسیر بایپس، آی‌پی مستقیم گوگل (PASSTHROUGH) برگرداند.',
    'ارائه‌دهندهٔ دیگری امتحان شود؛ اجرای دوبارهٔ «فقط تنظیم DNS» معمولاً کافی است.',
  ),
  'dns_providers_unreachable': FindingText(
    'هیچ ارائه‌دهندهٔ DoH در دسترس نیست',
    'به هیچ‌کدام از ارائه‌دهنده‌های DNS-over-HTTPS نمی‌توان وصل شد.',
    'اینترنت را بررسی کنید؛ احتمالاً فیلترینگ DoH فعال است. VPN یا DNS دیگری امتحان کنید.',
  ),
  'duplicate_cli_in_path': FindingText(
    'چند نسخهٔ agy در PATH',
    'بیش از یک نسخه از Antigravity CLI در مسیر سیستم وجود دارد و ممکن است نسخهٔ اشتباه اجرا شود.',
    'نسخه‌های اضافی را از PATH حذف کنید و تنها نسخهٔ رسمی را نگه دارید.',
  ),
  'foreign_nrpt_or_dns_override': FindingText(
    'قاعدهٔ DNS/NRPT شخص ثالث',
    'قواعد طرف سوم، دامنه‌های گوگل را می‌پوشانند و بایپس نمی‌تواند اثر کند.',
    'قواعد متضاد (VPN، DNS سفارشی یا ابزار دیگر) را حذف کنید و دوباره فعال‌سازی را بزنید.',
  ),
  'geo_blocked_relay_or_region_refusal': FindingText(
    'درخواست به دلیل منطقه رد شد',
    'سرور گوگل منطقهٔ درخواست را مسدود اعلام کرده است.',
    '«فقط پچ فایل‌ها» را امتحان کنید یا VPN با خروجی کشور مجاز روشن کنید.',
  ),
  'hosts_access_denied': FindingText(
    'اجازهٔ نوشتن در فایل hosts نیست',
    'برنامه نمی‌تواند فایل hosts سیستم را تغییر دهد.',
    'برنامه را با دسترسی مدیر اجرا کنید و آنتی‌ویروس را برای این فایل موقتاً غیرفعال کنید.',
  ),
  'hosts_direct_google_ip': FindingText(
    'آی‌پی مستقیم گوگل در hosts',
    'در فایل hosts آی‌پی مستقیم گوگل ثبت شده که بایپس را دور می‌زند.',
    'با فعال‌سازی دوبارهٔ بایپس، ورودی‌های قدیمی hosts پاک و از نو نوشته می‌شوند.',
  ),
  'ipv6_route_leak': FindingText(
    'نشتی مسیر IPv6',
    'برای دامنه‌های گوگل از IPv6 استفاده می‌شود و بایپس IPv4 اثر نمی‌کند.',
    'IPv6 را در تنظیمات شبکه غیرفعال کنید یا دوباره «فعال‌سازی بایپس» را بزنید.',
  ),
  'last_attempt_doh_unreachable': FindingText(
    'آخرین تلاش: DoH در دسترس نبود',
    'در اجرای قبلی، هیچ ارائه‌دهندهٔ DNS-over-HTTPS پاسخ نداد.',
    'اینترنت یا VPN را بررسی کنید و دوباره «فقط تنظیم DNS» را اجرا کنید.',
  ),
  'last_attempt_relay_no_agent_answer': FindingText(
    'آخرین تلاش: رله پاسخ نداد',
    'سرویس محلی بالا آمد ولی کلاینت از آن پاسخی نگرفت.',
    'Antigravity را ببندید و «بازگردانی» و سپس «فعال‌سازی بایپس» را اجرا کنید.',
  ),
  'last_attempt_relay_not_ready': FindingText(
    'آخرین تلاش: سرویس آماده نشد',
    'راه‌اندازی سرویس پس‌زمینه در زمان مقرر کامل نشد.',
    'دوباره «فعال‌سازی بایپس» را بزنید؛ اگر تکرار شد، گزارش تشخیصی را ذخیره کنید.',
  ),
  'macos_app_management_blocked': FindingText(
    'macOS اجازهٔ تغییر برنامه را نداد',
    'محافظت App Management مک اجازهٔ اصلاح Antigravity.app را نمی‌دهد.',
    'در تنظیمات حریم خصوصی مک، دسترسی کامل دیسک (Full Disk Access) به برنامه بدهید.',
  ),
  'outdated_bypass_version': FindingText(
    'نسخهٔ ابزار قدیمی است',
    'نسخهٔ فعلی از نسخهٔ سازگار با کلاینت جدید عقب‌تر است.',
    'نسخهٔ تازه‌تر برنامه را نصب کنید تا با نسخهٔ جدید Antigravity سازگار باشد.',
  ),
  'partial_patch_state': FindingText(
    'پچ نیمه‌کاره',
    'فایل قبلاً بخشی از پچ را گرفته و وضعیتش معلوم نیست.',
    'با «بازگردانی» فایل را به حالت اول برگردانید و بعد از نو فعال‌سازی کنید.',
  ),
  'port_53_conflict': FindingText(
    'پورت ۵۳ اشغال است',
    'برنامه یا سرویس دیگری پورت DNS را در اختیار دارد.',
    'سرویس‌های DNS دیگر (VPN، AdGuard، Pi-hole یا سرویس قبلی) را متوقف کنید.',
  ),
  'self_binary_in_manual_paths': FindingText(
    'فایل خود برنامه در مسیرهای دستی',
    'در تنظیم مسیر دستی، به‌اشتباه خود فایل بایپس انتخاب شده است.',
    'در بخش مسیرها، پوشهٔ واقعی Antigravity یا مسیر فایل باینری آن را انتخاب کنید.',
  ),
  'service_binary_mismatch': FindingText(
    'سرویس پس‌زمینه نسخهٔ قدیمی است',
    'سرویسی که در حال اجراست با نسخهٔ فعلی برنامه نمی‌خواند.',
    '«غیرفعال‌سازی و بازگردانی» و سپس «فعال‌سازی بایپس» را اجرا کنید.',
  ),
  'service_not_healthy': FindingText(
    'سرویس پس‌زمینه سالم نیست',
    'سرویس نصب شده ولی پاسخ سالم نمی‌دهد.',
    'ابتدا بازگردانی و بعد فعال‌سازی مجدد؛ اگر تکرار شد گزارش تشخیصی را ذخیره کنید.',
  ),
  'unsupported_client_version': FindingText(
    'نسخهٔ Antigravity پشتیبانی نمی‌شود',
    'نسخهٔ نصب‌شدهٔ کلاینت با این نسخهٔ ابزار سازگار نیست.',
    'کلاینت را به نسخهٔ پایدار رسمی به‌روزرسانی کنید یا نسخهٔ تازه‌تر ابزار را بگیرید.',
  ),
  'zapret_tls_conflict': FindingText(
    'تداخل با zapret',
    'فرایند winws.exe (zapret) در اتصال TLS اخلال ایجاد می‌کند.',
    'zapret را موقتاً متوقف کنید، بایپس را فعال کنید و سپس دوباره امتحان کنید.',
  ),
  'client_not_patched': FindingText(
    'کلاینت پچ نشده است',
    'فایل‌های Antigravity هنوز اصلاح نشده‌اند.',
    '«فعال‌سازی بایپس» (یا «فقط پچ فایل‌ها») را اجرا کنید.',
  ),
};

/// Labels for the *zone* the core assigns to a finding.
const Map<String, String> zonesFa = {
  'user_environment': 'محیط کاربر',
  'network': 'شبکه',
  'application_files': 'فایل‌های برنامه',
  'account': 'حساب گوگل',
  'system': 'سیستم',
};

/// Labels for the *model journal* states the core reports.
const Map<String, String> modelStateFa = {
  'no_recent_events': 'رویدادی ثبت نشده',
  'healthy': 'سالم',
  'blocked': 'مسدود',
  'quota': 'اتمام سهمیه',
};
