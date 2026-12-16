/// Every user-visible string of the app lives here (Persian, RTL).
///
/// Keeping the copy in one place makes it trivial to add another language later
/// and keeps the UI code free of hard-coded text.
class Fa {
  static const appName = 'آنتی‌گراویتی بایپس';
  static const appTagline = 'پچ فایل‌های Antigravity برای کار با فیلترشکن در حالت TUN';
  static const version = 'نسخهٔ';

  // ── status card ────────────────────────────────────────────────────────────
  static const statusTitle = 'وضعیت فعلی';
  static const statusBypass = 'بایپس';
  static const statusService = 'سرویس پس‌زمینه';
  static const statusCore = 'Antigravity';
  static const statusIde = 'Antigravity IDE';
  static const statusCli = 'Antigravity CLI';
  static const statusModel = 'مدل (آخرین رویداد)';

  // ── actions ───────────────────────────────────────────────────────────────
  static const actionUnlock = 'فعال‌سازی بایپس';
  static const actionUnlockHint = 'پچ فایل‌های Antigravity';
  static const actionTune = 'بهینه‌سازی شبکه';
  static const actionTuneHint = 'تنظیم TCP برای سرعت بیشتر';
  static const actionRollback = 'غیرفعال‌سازی و بازگردانی';
  static const actionRollbackHint = 'همه‌چیز به حالت اول برمی‌گردد';
  static const actionRefresh = 'به‌روزرسانی وضعیت';
  static const actionReport = 'ذخیرهٔ گزارش تشخیصی';
  static const actionShowLog = 'نمایش گزارش کامل';
  static const actionHideLog = 'بستن گزارش';

  // ── states / values ───────────────────────────────────────────────────────
  static const valueOn = 'روشن';
  static const valueOff = 'خاموش';
  static const valueRunning = 'در حال اجرا';
  static const valueNotRunning = 'متوقف';
  static const valueConfigured = 'پیکربندی شده';
  static const valueNotConfigured = 'پیکربندی نشده';
  static const valueNotFound = 'پیدا نشد';
  static const valuePartial = 'نیمه‌کاره';
  static const valueNotResponding = 'پاسخ نمی‌دهد';
  static const valueOutdated = 'نسخهٔ قدیمی';
  static const valueReinstall = 'نیاز به نصب مجدد';
  static const valueUnknown = 'نامشخص';
  static const valueNoEvents = 'رویدادی ثبت نشده';

  // ── overall health ────────────────────────────────────────────────────────
  static const healthOk = 'همه‌چیز مرتب است';
  static const healthWarn = 'چند مورد نیاز به بررسی دارد';
  static const healthOff = 'هنوز پچ نشده است';
  static const healthChecking = 'در حال بررسی…';

  // ── TUN tunnel notice ─────────────────────────────────────────────────────
  static const tunNoticeTitle = 'فیلترشکن را روی حالت TUN قرار دهید';
  static const tunNotice =
      'آنتی‌گراویتی با تانل فیلترشکن کار می‌کند، نه با DNS. لطفاً فیلترشکن خود را روی حالت TUN (تانل) قرار دهید.';

  // ── progress / dialogs ────────────────────────────────────────────────────
  static const working = 'در حال انجام…';
  static const workingUnlock = 'در حال فعال‌سازی بایپس…';
  static const workingPatch = 'در حال پچ کردن فایل‌ها…';
  static const workingRollback = 'در حال بازگردانی…';
  static const workingTune = 'در حال بهینه‌سازی شبکه…';
  static const workingCheck = 'در حال بررسی وضعیت…';
  static const workingReport = 'در حال ذخیرهٔ گزارش…';

  static const doneOk = 'با موفقیت انجام شد';
  static const doneFail = 'انجام نشد';
  static const confirmRollbackTitle = 'بازگردانی همهٔ تغییرات؟';
  static const confirmRollbackBody =
      'تنظیمات شبکه و فایل‌های تغییرکردهٔ Antigravity به حالت اولیه برمی‌گردند. '
      'اگر بعداً دوباره لازم شد، می‌توانید بایپس را از نو فعال کنید.';
  static const yes = 'بله، بازگردان';
  static const no = 'انصراف';
  static const close = 'بستن';
  static const copiedLog = 'گزارش در حافظه کپی شد';

  static const adminTitle = 'نیاز به دسترسی مدیر';
  static const elevationDenied = 'اجرای دوباره با دسترسی مدیر انجام نشد';
  static const adminNotice =
      'برای اعمال تغییرات، برنامه به دسترسی مدیر سیستم نیاز دارد.';
  static const adminRestart = 'اجرای دوباره با دسترسی مدیر';

  // ── errors ────────────────────────────────────────────────────────────────
  static const errCoreMissing = 'هستهٔ برنامه پیدا نشد';
  static const errCoreMissingBody =
      'فایل اجرایی هسته داخل بستهٔ برنامه نیست. نصب را دوباره انجام دهید یا '
      'فایل هسته را در پوشهٔ assets/core قرار دهید.';
  static const errTimeout = 'زمان انجام عملیات تمام شد';
  static const errGeneric = 'خطای غیرمنتظره';

  // ── findings section ──────────────────────────────────────────────────────
  static const findingsTitle = 'یافته‌های عیب‌یابی';
  static const findingsEmpty = 'هیچ مشکلی پیدا نشد.';
  static const severityError = 'مشکل';
  static const severityWarn = 'هشدار';
  static const severityInfo = 'اطلاع';
  static const rawDetails = 'متن اصلی (انگلیسی/روسی)';

  // ── update ────────────────────────────────────────────────────────────────
  static const updateAvailable = 'نسخهٔ جدید هسته موجود است';
  static const updateBody = 'نسخهٔ تازه‌تر این ابزار منتشر شده است. برای دریافت آن به صفحهٔ انتشار مراجعه کنید.';
  static const openRelease = 'صفحهٔ انتشار';

  // ── footer ────────────────────────────────────────────────────────────────
  static const footer =
      'هستهٔ متن‌باز: antigravity-bypass-russia (MIT) • رابط فارسی';
}
