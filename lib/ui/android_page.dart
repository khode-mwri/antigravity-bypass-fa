import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/reachability.dart';
import 'theme.dart';

/// Android has no Antigravity desktop client to patch and no system DNS to
/// rewrite, so the mobile build is an honest companion: it measures whether
/// Google's endpoints are reachable from the current network and explains how
/// to fix that with Android's built-in Private DNS.
class AndroidPage extends StatefulWidget {
  const AndroidPage({super.key});

  @override
  State<AndroidPage> createState() => _AndroidPageState();
}

class _AndroidPageState extends State<AndroidPage> {
  final ReachabilityProbe _probe = ReachabilityProbe();
  List<ProbeResult>? _results;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    setState(() => _checking = true);
    final results = await _probe.run();
    if (!mounted) return;
    setState(() {
      _results = results;
      _checking = false;
    });
  }

  Future<void> _copy(String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('«$value» کپی شد')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 36),
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Palette.border),
                    color: Palette.card,
                  ),
                  padding: const EdgeInsets.all(7),
                  child: Image.asset('assets/branding/icon.png'),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'آنتی‌گراویتی بایپس',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Palette.text,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'نسخهٔ اندروید — بررسی شبکه و راهنما',
                        style: TextStyle(fontSize: 12.5, color: Palette.textFaint),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _checking ? null : _run,
                  icon: _checking
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh_rounded),
                  color: Palette.textMuted,
                ),
              ],
            ),
            const SizedBox(height: 20),
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.science_outlined, size: 18, color: Palette.info),
                      SizedBox(width: 8),
                      Text(
                        'نتیجهٔ بررسی دسترسی',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Palette.text,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_results == null)
                    const Text(
                      'در حال بررسی…',
                      style: TextStyle(color: Palette.textMuted),
                    )
                  else
                    for (final result in _results!) _probeRow(result),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.info_outline_rounded, size: 18, color: Palette.warn),
                      SizedBox(width: 8),
                      Text(
                        'چرا نسخهٔ اندروید پچ نمی‌کند؟',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Palette.text,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'هستهٔ این ابزار فایل‌های نصب‌شدهٔ برنامه‌های ویندوز/مک/لینوکس را اصلاح می‌کند. '
                    'روی اندروید، Antigravity نصبی وجود ندارد که پچ شود. کاری که روی موبایل واقعاً '
                    'مؤثر است، اصلاح مسیر DNS است؛ برای همین این نسخه وضعیت شبکه را می‌سنجد و '
                    'راهنمای Private DNS می‌دهد.',
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.95,
                      color: Palette.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.settings_ethernet_rounded, size: 18, color: Palette.accent),
                      SizedBox(width: 8),
                      Text(
                        'تنظیم Private DNS در اندروید',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Palette.text,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'تنظیمات ← شبکه و اینترنت ← Private DNS ← «نام میزبان ارائه‌دهندهٔ '
                    'Private DNS» را انتخاب کنید و یکی از میزبان‌های زیر را وارد کنید.',
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.95,
                      color: Palette.textMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final host in ReachabilityProbe.privateDnsSuggestions)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: Palette.canvas,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Palette.border),
                              ),
                              child: Text(
                                host,
                                textDirection: TextDirection.ltr,
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 13,
                                  color: Palette.text,
                                ),
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => _copy(host),
                            icon: const Icon(Icons.copy_rounded, size: 17),
                            color: Palette.textMuted,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _card(
              child: const Text(
                'اگر شبکه درست بود ولی باز هم خطا گرفتید، مشکل از حساب گوگل است#'
                ' (لایسنس، تأیید هویت یا اتمام سهمیه) و با تغییر DNS حل نمی‌شود.',
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.9,
                  color: Palette.textFaint,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _probeRow(ProbeResult result) {
    final color = result.ok ? Palette.accent : Palette.error;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Icon(
            result.ok ? Icons.check_circle_rounded : Icons.cancel_rounded,
            size: 18,
            color: color,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.label,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: Palette.text,
                  ),
                ),
                Text(
                  result.host,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    color: Palette.textFaint,
                  ),
                ),
              ],
            ),
          ),
          Text(
            result.ok ? '${result.totalMs} ms' : 'ناموفق',
            style: TextStyle(fontSize: 12, color: color),
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Palette.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Palette.borderSoft),
      ),
      child: child,
    );
  }
}
