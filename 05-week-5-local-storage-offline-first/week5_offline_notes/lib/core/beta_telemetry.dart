import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

class BetaTelemetry {
  static const enabled = bool.fromEnvironment(
    'BETA_TELEMETRY_ENABLED',
    defaultValue: false,
  );

  static bool _initialized = false;

  static Future<bool> initialize() async {
    if (!enabled || kIsWeb) return false;

    try {
      await Firebase.initializeApp();
      FlutterError.onError =
          FirebaseCrashlytics.instance.recordFlutterFatalError;
      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };
      _initialized = true;
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> logEvent(String name) async {
    if (!_initialized) return;
    await FirebaseAnalytics.instance.logEvent(name: name);
  }

  static Future<void> recordTestError() async {
    if (!_initialized) return;
    await FirebaseCrashlytics.instance.recordError(
      StateError('Non-fatal telemetry test'),
      StackTrace.current,
      reason: 'Beta telemetry verification',
    );
  }
}
