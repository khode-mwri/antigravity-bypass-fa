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
}
