import 'dart:convert';
import 'dart:io';

/// Lightweight reachability probe used by the Android companion screen.
///
/// It answers one question: from this network, do Google's Antigravity/Gemini
/// endpoints resolve and accept a TLS connection? That is exactly the symptom
/// users hit ("Location not supported" appears after the network layer already
/// failed), so a plain reachability check is honest and useful without touching
/// any system setting.
class ReachabilityProbe {
  static const _targets = <String, String>{
    'gemini.google.com': 'Gemini (وب)',
    'aistudio.google.com': 'AI Studio',
    'cloudcode-pa.googleapis.com': 'Antigravity (API)',
  };

  Future<List<ProbeResult>> run({Duration timeout = const Duration(seconds: 6)}) async {
    final results = <ProbeResult>[];
    for (final entry in _targets.entries) {
      results.add(await _probe(entry.key, entry.value, timeout));
    }
    return results;
  }

  Future<ProbeResult> _probe(String host, String label, Duration timeout) async {
    final watch = Stopwatch()..start();
    try {
      final address = await InternetAddress.lookup(host).timeout(timeout);
      final dnsMs = watch.elapsedMilliseconds;

      final socket = await Socket.connect(
        host,
        443,
        timeout: timeout,
      );

      // A real TLS handshake is what the blocked networks actually fail.
      final secure = await SecureSocket.secure(socket, host: host).timeout(timeout);
      secure.destroy();

      return ProbeResult(
        host: host,
        label: label,
        ok: true,
        dnsMs: dnsMs,
        totalMs: watch.elapsedMilliseconds,
        address: address.isEmpty ? null : address.first.address,
      );
    } catch (error) {
      return ProbeResult(
        host: host,
        label: label,
        ok: false,
        dnsMs: watch.elapsedMilliseconds,
        totalMs: watch.elapsedMilliseconds,
        error: error.toString(),
      );
    } finally {
      watch.stop();
    }
  }

  /// DoT (Private DNS) hosts that are commonly reachable from restricted
  /// networks. Only shown as suggestions; the user decides what to trust.
  static const privateDnsSuggestions = <String>[
    'dns.google',
    'one.one.one.one',
    'dot.sb',
  ];

  static String encodeReport(List<ProbeResult> results) =>
      const JsonEncoder.withIndent('  ').convert([
        for (final result in results) result.toJson(),
      ]);
}

class ProbeResult {
  final String host;
  final String label;
  final bool ok;
  final int dnsMs;
  final int totalMs;
  final String? address;
  final String? error;

  const ProbeResult({
    required this.host,
    required this.label,
    required this.ok,
    required this.dnsMs,
    required this.totalMs,
    this.address,
    this.error,
  });

  Map<String, Object?> toJson() => {
        'host': host,
        'label': label,
        'ok': ok,
        'dns_ms': dnsMs,
        'total_ms': totalMs,
        'address': address,
        'error': error,
      };
}
