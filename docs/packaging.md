# بسته‌بندی هسته (Core packaging)

این اپ خودش منطق پچ را ندارد؛ یک **هستهٔ متن‌باز** را همراه خود حمل می‌کند و از طریق
خط فرمانش آن را می‌راند. این سند می‌گوید هر پلتفرم به چه فایلی نیاز دارد و آن فایل کجا
می‌رود.

> این برنامه فقط برای **دسکتاپ** است (ویندوز، مک، لینوکس). نسخهٔ موبایل ساخته نمی‌شود،
> چون هسته فایل‌های برنامه‌های دسکتاپ را پچ می‌کند و روی اندروید چنین چیزی وجود ندارد.

## فایل‌های موردنیاز هر پلتفرم

| پلتفرم | دارایی رسمی هسته | مسیر داخل پروژه | نحوهٔ اجرا در اپ |
|---|---|---|---|
| Windows | `antigravity-bypass-windows.exe` | `assets/core/antigravity-bypass-windows.exe` | مستقیم (`Process.start`) |
| Linux (x64) | `antigravity-bypass-linux-x64` | `assets/core/antigravity-bypass-linux-x64` | مستقیم (پس از `chmod +x`) |
| macOS | `antigravity-bypass-macos.sh` | `assets/core/antigravity-bypass-macos.sh` | با `/bin/bash` (لانچر self-extracting که موتور را باز می‌کند و آرگومان‌ها را پاس می‌دهد) |

منبع: ریلیز رسمی [`vezlin1/antigravity-bypass-russia`](https://github.com/vezlin1/antigravity-bypass-russia/releases)
(مجوز MIT). نسخهٔ فعلی پین‌شده: **v3.2.1**.

> فایل‌های `assets/core/*` در گیت نگه‌داری **نمی‌شوند** (`.gitignore`)، چون باینری هستند.
> CI آن‌ها را هنگام بیلد دانلود می‌کند و نسخهٔ محلی با اسکریپت زیر آماده می‌شود.

## آماده‌سازی دستی برای بیلد محلی

```powershell
# از ریشهٔ پروژه
$v = "v3.2.1"
$base = "https://github.com/vezlin1/antigravity-bypass-russia/releases/download/$v"
New-Item -ItemType Directory -Force assets/core | Out-Null
curl.exe -L -o assets/core/antigravity-bypass-windows.exe "$base/antigravity-bypass-windows.exe"
```

```bash
# لینوکس
curl -L -o assets/core/antigravity-bypass-linux-x64 \
  "https://github.com/vezlin1/antigravity-bypass-russia/releases/download/v3.2.1/antigravity-bypass-linux-x64"
chmod +x assets/core/antigravity-bypass-linux-x64

# مک
curl -L -o assets/core/antigravity-bypass-macos.sh \
  "https://github.com/vezlin1/antigravity-bypass-russia/releases/download/v3.2.1/antigravity-bypass-macos.sh"
```

## چیزی که اپ در زمان اجرا انجام می‌دهد

1. دارایی متناسب با پلتفرم را از بستهٔ اپ می‌خواند.
2. آن را یک‌بار (به ازای هر نسخهٔ هسته) در پوشهٔ دادهٔ کاربر می‌نویسد:
   - ویندوز: `%LOCALAPPDATA%\AntigravityBypassFA\core.exe`
   - مک: `~/Library/Application Support/AntigravityBypassFA/core.sh`
   - لینوکس: `~/.local/share/antigravity-bypass-fa/core`
3. آن را اجرا می‌کند و خروجی UTF-8 را می‌خواند.

برای حالت پرتابل یا تست، پوشهٔ داده را با متغیر محیطی `AGFA_DATA_DIR` عوض کنید:

```powershell
$env:AGFA_DATA_DIR = "D:\agfa-data"
.\antigravity_bypass.exe
```

## دسترسی مدیر

عملیات تغییردهنده (`unlock`, `patch-files`, `dns`, `rollback`, `tune`) به دسترسی مدیر نیاز دارند:

- **ویندوز:** اپ با دکمهٔ «اجرای دوباره با دسترسی مدیر» خودش را با `Start-Process -Verb RunAs` بالا می‌آورد.
  از manifest استفاده نمی‌کنیم، چون لینکر MSVC خودش `/MANIFESTUAC:level='asInvoker'` را می‌گذارد و
  `mt.exe` دو مقدار متفاوت را رد می‌کند (`LNK1327` / `c1010001`).
- **macOS:** دستورها با `osascript ... with administrator privileges` اجرا می‌شوند.
- **لینوکس:** دستورها با `pkexec` اجرا می‌شوند.

## نسخهٔ هسته

نسخهٔ پین‌شده در دو جا است:

- `.github/workflows/build.yml` → `CORE_VERSION`
- `lib/core/core_runner.dart` → مقدار پیش‌فرض `loadState(coreVersion: ...)`

اگر نسخهٔ هسته را بالا بردید، هر دو را هم‌زمان تغییر دهید و دوباره تست کنید.

## محدودیت شناخته‌شده

نسخهٔ macOS در CI بیلد و بسته می‌شود، اما روی مک واقعی تست نشده است (این پروژه روی ویندوز
توسعه داده شده). اگر روی مک با خطا مواجه شدید، لاگ `app.log` را بفرستید.
