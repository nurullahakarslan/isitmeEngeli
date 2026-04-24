import 'package:flutter_test/flutter_test.dart';

import 'package:engelliyardim2/main.dart';

void main() {
  test('AlertEvent map roundtrip works', () {
    final AlertEvent event = AlertEvent(
      time: DateTime.parse('2026-04-24T10:30:00.000Z'),
      decibel: 84.2,
      latitude: 41.015,
      longitude: 28.979,
    );

    final AlertEvent decoded = AlertEvent.fromMap(event.toMap());

    expect(decoded.decibel, 84.2);
    expect(decoded.latitude, 41.015);
    expect(decoded.longitude, 28.979);
  });
}
