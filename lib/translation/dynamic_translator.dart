import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_language_id/google_mlkit_language_id.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

class _SimpleCache {
  final _map = <String, String>{};
  final int maxEntries;

  _SimpleCache({this.maxEntries = 800});

  String? get(String k) => _map[k];

  void set(String k, String v) {
    _map[k] = v;
    if (_map.length > maxEntries) {
      _map.remove(_map.keys.first);
    }
  }

  void clear() => _map.clear();
}

class DynamicTranslator {
  final _identifier = LanguageIdentifier(confidenceThreshold: 0.5);
  final _modelManager = OnDeviceTranslatorModelManager();

  final _pool = <String, OnDeviceTranslator>{};
  final _downloadLocks = <String, Future<void>>{};
  final _cache = _SimpleCache();

  late final Map<String, TranslateLanguage> _byTag = {
    for (final l in TranslateLanguage.values) l.bcpCode.toLowerCase(): l,
  };

  /// If language-id returns "und" for short UI texts, we translate from this.
  final String fallbackSourceBcp47;

  /// On-device model limit safeguard.
  final int onDeviceMaxChars;

  DynamicTranslator({
    this.onDeviceMaxChars = 1200,
    this.fallbackSourceBcp47 = 'en',
  });

  bool get _supportedPlatform {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  List<TranslateLanguage> get supportedLanguages =>
      TranslateLanguage.values.toList(growable: false);

  int get supportedLanguageCount => TranslateLanguage.values.length;

  /// Main API (backwards compatible).
  ///
  /// - For UI strings, you can call with detectSource:false and sourceBcp47:'en'
  ///   but even without that, we fallback when detection returns 'und'.
  Future<String> translateTo(
    String text,
    String targetBcp47, {
    bool detectSource = true,
    String? sourceBcp47,
  }) async {
    final original = text;
    final t = text.trim();
    if (t.isEmpty) return original;

    if (!_supportedPlatform) return original;

    final targetTag = _normalizeTag(targetBcp47);

    final cacheKey = _cacheKey(t, targetTag);
    final hit = _cache.get(cacheKey);
    if (hit != null) return hit;

    // ---------- decide source ----------
    String srcTag;
    if (sourceBcp47 != null && sourceBcp47.trim().isNotEmpty) {
      srcTag = _normalizeTag(sourceBcp47);
    } else if (!detectSource) {
      srcTag = _normalizeTag(fallbackSourceBcp47);
    } else {
      final detected = await _safeDetect(t); // can be en, und, etc.
      final normDetected = detected == null ? 'und' : _normalizeTag(detected);

      // ✅ IMPORTANT: if 'und' (common for short strings like "Log In"),
      // fallback to English (or your base language)
      srcTag = normDetected == 'und'
          ? _normalizeTag(fallbackSourceBcp47)
          : normDetected;
    }

    final srcLang = _toTranslateLanguage(srcTag);
    final tgtLang = _toTranslateLanguage(targetTag);

    if (srcLang == null || tgtLang == null) {
      _cache.set(cacheKey, original);
      return original;
    }

    if (srcLang.bcpCode.toLowerCase() == tgtLang.bcpCode.toLowerCase()) {
      _cache.set(cacheKey, original);
      return original;
    }

    if (t.length > onDeviceMaxChars) {
      _cache.set(cacheKey, original);
      return original;
    }

    await _ensureModelDownloaded(srcLang);
    await _ensureModelDownloaded(tgtLang);

    final poolKey = '${srcLang.bcpCode}->${tgtLang.bcpCode}';
    final translator = _pool.putIfAbsent(
      poolKey,
      () =>
          OnDeviceTranslator(sourceLanguage: srcLang, targetLanguage: tgtLang),
    );

    final out = await translator.translateText(t);
    _cache.set(cacheKey, out);
    return out;
  }

  Future<List<String>> translateListTo(
    List<String> texts,
    String targetBcp47, {
    bool detectSource = true,
    String? sourceBcp47,
  }) async {
    if (texts.isEmpty) return const [];
    if (!_supportedPlatform) return List<String>.from(texts);

    final target = _normalizeTag(targetBcp47);
    return Future.wait(
      texts.map(
        (t) => translateTo(
          t,
          target,
          detectSource: detectSource,
          sourceBcp47: sourceBcp47,
        ),
      ),
    );
  }

  Future<void> predownloadTargetModel(String targetBcp47) async {
    if (!_supportedPlatform) return;
    final lang = _toTranslateLanguage(_normalizeTag(targetBcp47));
    if (lang == null) return;
    await _ensureModelDownloaded(lang);
  }

  void clearCache() => _cache.clear();

  // ---------------- helpers ----------------

  Future<String?> _safeDetect(String text) async {
    try {
      return await _identifier.identifyLanguage(text);
    } catch (_) {
      return null;
    }
  }

  String _cacheKey(String text, String target) {
    final h = sha256.convert(utf8.encode(text)).toString();
    return '$target|$h';
  }

  String _normalizeTag(String tag) =>
      tag.trim().toLowerCase().replaceAll('_', '-');

  TranslateLanguage? _toTranslateLanguage(String bcp47) {
    final norm = _normalizeTag(bcp47);
    final primary = norm.split('-').first;

    if (primary == 'zh') return _byTag['zh'];

    final aliased = switch (primary) {
      'iw' => 'he',
      'in' => 'id',
      'ji' => 'yi',
      _ => primary,
    };

    final exact = _byTag[norm];
    if (exact != null) return exact;

    return _byTag[aliased];
  }

  Future<void> _ensureModelDownloaded(TranslateLanguage lang) async {
    final code = lang.bcpCode.toLowerCase(); // <-- String

    final existing = _downloadLocks[code];
    if (existing != null) return existing;

    final fut = () async {
      final has = await _modelManager.isModelDownloaded(code); // ✅ String
      if (!has) {
        await _modelManager.downloadModel(code); // ✅ String
      }
    }();

    _downloadLocks[code] = fut;

    try {
      await fut;
    } finally {
      _downloadLocks.remove(code);
    }
  }

  Future<void> dispose() async {
    await _identifier.close();
    for (final t in _pool.values) {
      await t.close();
    }
    _pool.clear();
  }
}
