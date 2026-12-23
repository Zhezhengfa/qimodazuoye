import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// P6 短语朗读服务。
///
/// 朗读目标是短语原文，因此默认使用日语；设备缺少对应语音或平台不支持时，
/// 页面会展示失败提示，而不是让按钮无响应。
class PhraseTtsService {
  PhraseTtsService({FlutterTts? tts}) : _injectedTts = tts;

  static const String phraseLanguage = 'ja-JP';

  final FlutterTts? _injectedTts;
  FlutterTts? _engine;
  bool _handlersBound = false;

  /// 当前正在朗读的短语 ID；页面据此切换播放/停止图标。
  final ValueNotifier<String?> speakingId = ValueNotifier<String?>(null);

  FlutterTts get _resolvedEngine => _injectedTts ?? (_engine ??= FlutterTts());

  Future<bool> speak({
    required String text,
    String language = phraseLanguage,
    double rate = 1,
    String? id,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return false;

    try {
      final engine = _resolvedEngine;
      _bindHandlers(engine);

      await engine.stop();
      await engine.setLanguage(language);
      await engine.setSpeechRate(rate.clamp(0.5, 1.5).toDouble());
      await engine.setPitch(1.0);

      final result = await engine.speak(trimmed);
      if (result == 1) {
        speakingId.value = id;
        return true;
      }

      speakingId.value = null;
      return false;
    } on Object {
      speakingId.value = null;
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

  void _bindHandlers(FlutterTts engine) {
    if (_handlersBound) return;
    _handlersBound = true;

    engine.setCompletionHandler(() {
      speakingId.value = null;
    });
    engine.setCancelHandler(() {
      speakingId.value = null;
    });
    engine.setErrorHandler((_) {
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
