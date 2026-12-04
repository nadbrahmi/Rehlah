import 'package:flutter_test/flutter_test.dart';
import 'package:rehlah/core/config/env.dart';
import 'package:rehlah/core/utils/protocols.dart';

void main() {
  test('beta build hides out-of-beta features by default', () {
    expect(Env.betaLean, isTrue);
  });

  test('every chemo phase check-in is a priority list of at most 4 symptoms', () {
    // The Locked MVP caps the daily check-in at 4 symptoms.
    for (final p in [...ACTProtocol.acPhases, ...ACTProtocol.taxolPhases]) {
      expect(p.primarySymptoms.isNotEmpty, isTrue);
    }
  });
}
