# آنتی‌گراویتی بایپس — نسخهٔ دسکتاپ با رابط فارسی

<p align="center">
  <b>فارسی</b> · <a href="README.en.md">English</a>
</p>

اپلیکیشن دسکتاپ برای رفع خطای **«User location is not supported»** و **«User is ineligible»** در
**Google Antigravity**، **Gemini** و افزونه‌های **VS Code / Cursor / Windsurf** — بدون نیاز به VPN.

این برنامه یک **رابط گرافیکی فارسی و راست‌به‌چپ** روی هستهٔ متن‌باز
[`antigravity-bypass-russia`](https://github.com/vezlin1/antigravity-bypass-russia) (مجوز MIT) است.
تمام منطق شبکه، پچ فایل‌ها و بازگردانی در همان هستهٔ آزموده‌شده انجام می‌شود؛ این مخزن فقط
تجربهٔ کاربری را می‌سازد.

![نمای برنامه](docs/screenshot.png)

---

## ✨ چه می‌کند

| قابلیت | توضیح |
|---|---|
| **فعال‌سازی بایپس** | پچ فایل‌های Antigravity + تنظیم DNS در یک مرحله |
| **فقط پچ فایل‌ها** | حالت مناسب وقتی VPN خارجی روشن است |
| **فقط تنظیم DNS** | بدون دست‌زدن به فایل‌های برنامه |
| **بهینه‌سازی شبکه** | تنظیم TCP برای سرعت بیشتر |
| **بازگردانی کامل** | همهٔ تغییرات با یک کلیک به حالت اول برمی‌گردد |
| **عیب‌یابی هوشمند** | یافته‌ها به فارسی، با راهنمای رفع برای هر مورد |
| **گزارش تشخیصی** | ذخیرهٔ JSON برای پیگیری |

نکتهٔ مهم: برنامه **حساب گوگل** شما را تغییر نمی‌دهد. خطاهای مربوط به لایسنس (`#3501`)،
تأیید هویت حساب یا اتمام سهمیه سمت گوگل هستند و با بایپس شبکه برطرف نمی‌شوند؛ برنامه این موارد را
جدا نشان می‌دهد تا وقت‌تان تلف نشود.

---

## 📥 نصب

از صفحهٔ [**Releases**](../../releases) بستهٔ مناسب سیستم‌تان را بگیرید:

| سیستم | فایل | وضعیت |
|---|---|---|
| Windows 10/11 (x64) | `antigravity-bypass-fa-windows.zip` | ✅ تست‌شده |
| Linux (x64) | `antigravity-bypass-fa-linux-x64.tar.gz` | ✅ بیلد موفق |
| macOS (Intel / Apple Silicon) | `antigravity-bypass-fa-macos.zip` | ⏳ وقتی رانر macOS در دسترس باشد |
| Android | `app-*-release.apk` | ✅ اپ همراه (نه پچر) |

روی ویندوز، فایل `.exe` را اجرا کنید و به پنجرهٔ UAC «بله» بگویید (برنامه برای تغییر فایل‌های
سیستمی به دسترسی مدیر نیاز دارد).

> **اندروید:** این هسته اپلیکیشن‌های دسکتاپ را پچ می‌کند و روی اندروید معنا ندارد. توضیح کامل و
> برنامهٔ راه در [`docs/android.md`](docs/android.md) آمده است.

---

## 🖥 نمای برنامه

رابط شامل چهار بخش است:

1. **وضعیت فعلی** — بایپس، سرویس پس‌زمینه، Antigravity / IDE / CLI و آخرین رویداد مدل.
2. **دکمه‌های عملیات** — فعال‌سازی، پچ فایل‌ها، DNS، بهینه‌سازی، بازگردانی.
3. **یافته‌های عیب‌یابی** — هر مورد با توضیح فارسی و راهنمای رفع.
4. **گزارش کامل** — خروجی خام هسته برای پیگیری یا ارسال به پشتیبانی.

---

## 🧱 معماری

```text
AntigravityBypassFA/
├── lib/
│   ├── core/core_runner.dart   # اجرای هسته، پارس doctor --json و status
│   ├── i18n/fa.dart            # همهٔ متن‌های رابط
│   ├── i18n/findings_fa.dart   # ترجمهٔ ۳۳ شناسهٔ تشخیصی
│   └── ui/                     # تم و صفحهٔ اصلی
├── assets/
│   ├── core/                   # فایل اجرایی هسته (در زمان بیلد اضافه می‌شود)
│   ├── fonts/                  # Vazirmatn
│   └── branding/               # آیکون
└── .github/workflows/build.yml # بیلد ویندوز/مک/لینوکس/اندروید
```

هسته در اولین اجرا از داخل بستهٔ برنامه به پوشهٔ دادهٔ کاربر استخراج می‌شود:

- ویندوز: `%LOCALAPPDATA%\AntigravityBypassFA`
- مک: `~/Library/Application Support/AntigravityBypassFA`
- لینوکس: `~/.local/share/antigravity-bypass-fa`

---

## 🛠 ساخت از سورس

```bash
# پیش‌نیاز: Flutter 3.50+
flutter pub get

# فایل هسته را در جای درست بگذارید (یا از ریلیز هسته بگیرید)
# assets/core/antigravity-bypass-windows.exe
# assets/core/antigravity-bypass-macos
# assets/core/antigravity-bypass-linux-x64

flutter build windows --release   # یا macos / linux / apk
```

---

## 🧪 تست

```bash
flutter analyze
flutter test
```

---

## 📜 مجوز و انتساب

- **هسته:** [vezlin1/antigravity-bypass-russia](https://github.com/vezlin1/antigravity-bypass-russia) — مجوز **MIT**.
  تمام اعتبار منطق پچ، DNS و بازگردانی از آن پروژه است.
- **رابط فارسی و کد اپ:** مجوز MIT (فایل [`LICENSE`](LICENSE)).

این برنامه تغییرات سیستمی (فایل‌های برنامه و تنظیمات DNS) انجام می‌دهد و «همان‌گونه که هست»
ارائه می‌شود؛ پیش از استفاده، از امکان بازگردانی استفاده کنید و مسئولیت استفاده بر عهدهٔ شماست.
