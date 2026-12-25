import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'feedback_web_audio_stub.dart'
    if (dart.library.js_interop) 'feedback_web_audio_web.dart';

class FeedbackService {
  FeedbackService._();

  /// Joue un retour haptique si activé dans les paramètres
  static void triggerHaptic({bool enabled = true, bool isError = false}) {
    if (!enabled) return;
    try {
      if (isError) {
        HapticFeedback.vibrate();
      } else {
        HapticFeedback.mediumImpact();
      }
    } catch (_) {}
  }

  /// Joue un bip sonore de validation si activé dans les paramètres
  static void triggerSound({bool enabled = true, bool isError = false}) {
    if (!enabled) return;
    try {
      if (kIsWeb) {
        _playWebAudioBeep(isError: isError);
      } else {
        SystemSound.play(isError ? SystemSoundType.alert : SystemSoundType.click);
      }
    } catch (_) {
      try {
        SystemSound.play(SystemSoundType.click);
      } catch (_) {}
    }
  }

  /// Scan réussi : bip aigu + vibration
  static void scanSuccess({bool haptic = true, bool sound = true}) {
    triggerHaptic(enabled: haptic, isError: false);
    triggerSound(enabled: sound, isError: false);
  }

  /// Scan inconnu / Erreur : double vibration + son grave
  static void scanError({bool haptic = true, bool sound = true}) {
    triggerHaptic(enabled: haptic, isError: true);
    triggerSound(enabled: sound, isError: true);
  }

  static void _playWebAudioBeep({required bool isError}) {
    try {
      playWebAudioBeep(isError: isError);
    } catch (_) {
      SystemSound.play(isError ? SystemSoundType.alert : SystemSoundType.click);
    }
  }
}
