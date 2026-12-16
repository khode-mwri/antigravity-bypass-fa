import 'package:flutter_test/flutter_test.dart';

import 'package:antigravity_bypass/core/core_runner.dart';
import 'package:antigravity_bypass/i18n/findings_fa.dart';

void main() {
  group('finding localization', () {
    test('every known id has Persian title, explanation and hint', () {
      expect(findingsFa, isNotEmpty);
      for (final entry in findingsFa.entries) {
        expect(entry.value.title.trim(), isNotEmpty,
            reason: '${entry.key} needs a title');
        expect(entry.value.explanation.trim(), isNotEmpty,
            reason: '${entry.key} needs an explanation');
        expect(entry.value.hint.trim(), isNotEmpty,
            reason: '${entry.key} needs a hint');
      }
    });

    test('known ids are translated and keep the original for reference', () {
      final finding = Finding.fromJson({
        'id': 'bypass_not_enabled',
        'severity': 'info',
        'zone': 'user_environment',
        'title_ru': 'Обход сейчас выключен',
        'explanation_ru': 'x',
        'action_hint_ru': 'y',
      });

      expect(finding.severity, Severity.info);
      expect(finding.zone, 'محیط کاربر');
      expect(finding.title, isNot(contains('Обход')));
      // Original text is preserved only as reference material.
      expect(finding.rawTitle, contains('Обход'));
    });

    test('an unknown id never produces an empty card', () {
      final finding = Finding.fromJson({
        'id': 'brand_new_finding',
        'severity': 'error',
        'zone': 'network',
        'title_ru': 'Новая проблема',
        'explanation_ru': 'detail',
        'action_hint_ru': 'fix it',
      });

      expect(finding.severity, Severity.error);
      expect(finding.title, 'Новая проблема');
      expect(finding.hint, 'fix it');
      // Nothing to duplicate in the "raw" section when we already show it.
      expect(finding.rawTitle, isNull);
    });
  });

  group('theme-independent invariants', () {
    test('tonal mapping stays exhaustive', () {
      expect(Tone.values.length, 3);
      expect(Severity.values.length, 3);
    });
  });

  group('status translation', () {
    test('negative phrase wins over its positive substring', () {
      // "Не настроено" contains "Настроено": the order of checks matters.
      final (text, tone) = CoreRunner.translateStatusValue('Не настроено');
      expect(text, 'پیکربندی نشده');
      expect(tone, Tone.warn);
    });

    test('positive phrases map to ok', () {
      expect(CoreRunner.translateStatusValue('Настроено'), ('پیکربندی شده', Tone.ok));
      expect(CoreRunner.translateStatusValue('Работает'), ('در حال اجرا', Tone.ok));
    });

    test('disabled and unknown values stay muted', () {
      expect(CoreRunner.translateStatusValue('Выключен'), ('خاموش', Tone.muted));
      final (unknown, tone) = CoreRunner.translateStatusValue('Что-то новое');
      expect(unknown, 'Что-то новое');
      expect(tone, Tone.muted);
    });
  });

  group('status output parsing', () {
    test('parses framed rows and keeps the core order', () {
      const sample = """
  ╭─ Текущий статус ──────────────────────────────╮
  │                                                │
  │  Обход             – Выключен                  │
  │  Фоновая служба    – Работает                  │
  │  Antigravity       ✓ Настроено                 │
  │  Antigravity IDE   – Не найдена                │
  │  Antigravity CLI   – Не найдено                │
  │  Модель (журнал)   – Нет свежих событий        │
  │                                                │
  ╰────────────────────────────────────────────────╯
""";
      final rows = CoreRunner.parseStatusOutput(sample);
      expect(rows.map((r) => r.key).toList(),
          ['bypass', 'service', 'core', 'ide', 'cli', 'model']);
      expect(rows.first.value, 'خاموش');
      expect(rows[2].tone, Tone.ok);
      expect(rows[3].value, 'پیدا نشد');
    });
  });
}
