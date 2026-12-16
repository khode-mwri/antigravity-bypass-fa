# Antigravity Bypass — desktop app with a Persian UI

<p align="center">
  <a href="README.md">فارسی</a> · <b>English</b>
</p>

A desktop application that patches the files of **Google Antigravity**, **Gemini**
and the **VS Code / Cursor / Windsurf** extensions so the
**"User location is not supported"** and **"User is ineligible"** errors can be
avoided.

> ⚠️ **This app only patches files and relies on your VPN.** Antigravity works
> with a VPN in **TUN (tunnel) mode**, not with DNS. Please set your VPN to **TUN**
> mode.

This repository is a **Persian, right-to-left graphical front-end** for the
open-source engine [`antigravity-bypass-russia`](https://github.com/vezlin1/antigravity-bypass-russia)
(MIT). All binary-patching logic belongs to that project; this app owns the user
experience.

![App window](docs/screenshot.png)

---

## What it does

| Action | Description |
|---|---|
| **Enable bypass** | Patches Antigravity files (no DNS changes) |
| **Tune network** | TCP auto-tuning for faster downloads |
| **Rollback** | Restores everything with one click |
| **Diagnosis** | Every finding translated to Persian with a fix hint |
| **Report** | Saves a JSON diagnostic bundle |

The app never touches your Google account. Licence (`#3501`), account
verification and quota errors are Google-side and are shown separately so you
do not waste time on the wrong fix.

---

## Architecture

```text
AntigravityBypassFA/
├── lib/
│   ├── core/core_runner.dart   # runs the core, parses doctor --json + status
│   ├── i18n/fa.dart            # all UI copy
│   ├── i18n/findings_fa.dart   # 33 diagnostic ids in Persian
│   └── ui/                     # theme, dashboard, widgets
├── assets/
│   ├── core/                   # engine binary, added at build time
│   ├── fonts/                  # Vazirmatn
│   └── branding/               # icon
└── .github/workflows/build.yml # Windows / macOS / Linux
```

The engine is extracted on first launch into the per-user data directory:

- Windows: `%LOCALAPPDATA%\AntigravityBypassFA`
- macOS: `~/Library/Application Support/AntigravityBypassFA`
- Linux: `~/.local/share/antigravity-bypass-fa`

On Windows the app requests administrator rights in its manifest, so the engine
inherits elevation and no extra console window appears. On macOS and Linux,
mutating commands are wrapped in `osascript` / `pkexec`.

---

## Build

```bash
flutter pub get

# place the engine for your platform in assets/core/
flutter build windows --release   # or macos / linux / apk
```

CI fetches the matching engine release automatically (`CORE_VERSION`).
Per-platform asset names, data directories and the elevation model are documented in
[`docs/packaging.md`](docs/packaging.md).

---

## Test

```bash
flutter analyze
flutter test
```

---

## License & attribution

- Engine: [vezlin1/antigravity-bypass-russia](https://github.com/vezlin1/antigravity-bypass-russia) — **MIT**.
- This UI layer: MIT (see [`LICENSE`](LICENSE)).

The app changes system state (application files) and is
provided **as is**; use the rollback action and consider your own risk.
