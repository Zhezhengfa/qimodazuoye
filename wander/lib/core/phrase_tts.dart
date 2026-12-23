import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// P6 短语朗读服务。
///
/// 朗读目标是短语原文，因此默认使用日语；设备缺少对应语音或平台不支持时，
/// 页面会展示可操作的失败提示，而不是让按钮无响应。
class PhraseTtsService {
  PhraseTtsService({FlutterTts? tts}) : _injectedTts = tts;

  static const String phraseLanguage = 'ja-JP';
  static const String unavailableFailureKey = 'phrase_audio_unavailable';
  static const String genericFailureKey = 'phrase_audio_failed';
  static const String settingsChannel = 'wander/tts_settings';

  final FlutterTts? _injectedTts;
  final MethodChannel _settingsChannel =
      const MethodChannel(settingsChannel);
  FlutterTts? _engine;
  bool _handlersBound = false;
  String? _lastEngineError;

  /// 当前正在朗读的短语 ID；页面据此切换播放/停止图标。
  final ValueNotifier<String?> speakingId = ValueNotifier<String?>(null);

  /// 最近一次朗读失败的文案键；成功时为 null。
  String? failureKey;

  FlutterTts get _resolvedEngine => _injectedTts ?? (_engine ??= FlutterTts());

  Future<bool> speak({
    required String text,
    String language = phraseLanguage,
    double rate = 1,
    String? id,
  }) async {
    final trimmed = text.trim();
    failureKey = null;
    _lastEngineError = null;

    if (trimmed.isEmpty) {
      speakingId.value = null;
      failureKey = genericFailureKey;
      return false;
    }

    try {
      final engine = _resolvedEngine;
      _bindHandlers(engine);
      await engine.awaitSpeakCompletion(true);

      await engine.stop();
      final resolvedLanguage = await _resolveLanguage(engine, language);
      if (resolvedLanguage == null) {
        speakingId.value = null;
        failureKey = unavailableFailureKey;
        return false;
      }

      await engine.setLanguage(resolvedLanguage);
      await engine.setSpeechRate(rate.clamp(0.5, 1.5).toDouble());
      await engine.setPitch(1.0);

      speakingId.value = id;
      final result = await engine.speak(trimmed);
      final succeeded = result == 1 && _lastEngineError == null;

      if (!succeeded) {
        speakingId.value = null;
        failureKey = _isLanguageError(_lastEngineError)
            ? unavailableFailureKey
            : genericFailureKey;
      }
      return succeeded;
    } on Object {
      speakingId.value = null;
      failureKey = genericFailureKey;
      return false;
    }
  }

  Future<void> stop() async {
    speakingId.value = null;
    try {
      await _resolvedEngine.stop();
    } on Object {
      // 停止失败不影响下一次朗读，状态仍需立即复位。
    }
  }

  /// 打开 Android 的 TTS 设置；厂商没有独立页面时由原生端回退到应用详情。
  Future<bool> openSystemSettings() async {
    try {
      return await _settingsChannel.invokeMethod<bool>(
            'openTtsSettings',
          ) ??
          false;
    } on Object {
      return false;
    }
  }

  Future<String?> _resolveLanguage(
    FlutterTts engine,
    String requestedLanguage,
  ) async {
    if (await _isLanguageAvailable(engine, requestedLanguage)) {
      return requestedLanguage;
    }

    final baseLanguage = requestedLanguage.split('-').first;
    if (baseLanguage != requestedLanguage &&
        await _isLanguageAvailable(engine, baseLanguage)) {
      return baseLanguage;
    }

    try {
      final languages = await engine.getLanguages as List?;
      final basePrefix = '${baseLanguage.toLowerCase()}-';
      for (final language in languages ?? const <dynamic>[]) {
        final value = language.toString().toLowerCase();
        if (value == baseLanguage.toLowerCase() ||
            value.startsWith(basePrefix)) {
          return language.toString();
        }
      }
    } on Object {
      // getLanguages 不可用时，继续尝试系统默认语言匹配结果。
    }

    return null;
  }

  Future<bool> _isLanguageAvailable(
    FlutterTts engine,
    String language,
  ) async {
    try {
      return await engine.isLanguageAvailable(language);
    } on Object {
      // 部分厂商实现会在未初始化时抛出异常；交给 setLanguage/speak 再判断。
      return true;
    }
  }

  bool _isLanguageError(String? message) {
    if (message == null) return false;
    final lower = message.toLowerCase();
    return lower.contains('language') ||
        lower.contains('lang') ||
        lower.contains('voice') ||
        lower.contains('not supported') ||
        lower.contains('unsupported');
  }

  void _bindHandlers(FlutterTts engine) {
    if (_handlersBound) return;
    _handlersBound = true;

    engine.setCompletionHandler(() {
      speakingId.value = null;
    });
    engine.setCancelHandler(() {
      speakingId.value = null;
    });
    engine.setErrorHandler((message) {
      _lastEngineError = message?.toString();
      speakingId.value = null;
    });
  }

  void dispose() {
    speakingId.dispose();
    final engine = _injectedTts ?? _engine;
    if (engine != null) {
      engine.stop().ignore();
    }
  }
}
