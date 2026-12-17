import 'package:flutter/services.dart';

import '../../core/localization/app_language.dart';

/// Flutter bridge to Android native storage, Speech-to-Text, and non-overlapping
/// Text-to-Speech implemented in `MainActivity.kt`.
class AndroidNativeBridge {
  const AndroidNativeBridge();

  static const MethodChannel _channel =
      MethodChannel('com.comsats.physio_assistant/native');

  Future<String?> getAppDataDir() async {
    try {
      return await _channel.invokeMethod<String>('getAppDataDir');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  /// Opens Android's native Speech-to-Text recognizer in English or Urdu.
  Future<String?> startVoiceInput({
    required AppLanguage language,
    String? prompt,
  }) async {
    final locale = _localeFor(language);
    final defaultPrompt = language == AppLanguage.urdu
        ? 'اپنے درد کے بارے میں بتائیں'
        : 'Describe where you feel pain';
    try {
      return await _channel.invokeMethod<String>('startVoiceInput', {
        'locale': locale,
        'prompt': prompt ?? defaultPrompt,
      });
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// Speaks [text] and resolves ONLY after Android TTS finishes the utterance
  /// (or is stopped), preventing overlapping or cut-off instructions.
  Future<bool> speak({
    required String text,
    required AppLanguage language,
    double rate = 0.75,
  }) async {
    try {
      final result = await _channel.invokeMethod<bool>('speak', {
        'text': text,
        'locale': _localeFor(language),
        'rate': rate,
      });
      return result ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> stopSpeaking() async {
    try {
      await _channel.invokeMethod<bool>('stopSpeaking');
    } on PlatformException {
      // Ignore on unsupported/test environments.
    } on MissingPluginException {
      // Ignore on unsupported/test environments.
    }
  }

  static String _localeFor(AppLanguage language) {
    switch (language) {
      case AppLanguage.urdu:
        return 'ur-PK';
      case AppLanguage.punjabi:
        return 'pa-IN';
      case AppLanguage.english:
        return 'en-US';
    }
  }
}
