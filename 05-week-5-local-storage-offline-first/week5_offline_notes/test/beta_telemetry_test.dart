import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/core/beta_telemetry.dart';

void main() {
  test('telemetry tetap dinonaktifkan tanpa configuration flag', () async {
    expect(BetaTelemetry.enabled, isFalse);
    expect(await BetaTelemetry.initialize(), isFalse);
  });

  test('event dan error test aman saat telemetry tidak aktif', () async {
    await BetaTelemetry.logEvent('note_created');
    await BetaTelemetry.recordTestError();
  });
}
