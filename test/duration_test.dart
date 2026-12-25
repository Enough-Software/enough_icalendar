import 'package:enough_icalendar/enough_icalendar.dart';
import 'package:test/test.dart';

void main() {
  test('Google formatting', () {
    // compare https://github.com/Enough-Software/enough_icalendar/issues/2
    const textValue = 'P0DT3H0M0S';
    final duration = IsoDuration.parse(textValue);
    expect(duration.months, 0);
    expect(duration.weeks, 0);
    expect(duration.days, 0);
    expect(duration.hours, 3);
    expect(duration.minutes, 0);
    expect(duration.seconds, 0);
  });

  group('negative durations', () {
    test('toDuration is negative', () {
      expect(
        IsoDuration.parse('-PT15M').toDuration(),
        const Duration(minutes: -15),
      );
    });

    test('addTo subtracts and keeps UTC', () {
      final start = DateTime.utc(2026, 1, 1, 12);
      expect(
        IsoDuration.parse('-PT15M').addTo(start),
        DateTime.utc(2026, 1, 1, 11, 45),
      );
      expect(
        IsoDuration.parse('-P1Y2M').addTo(start),
        DateTime.utc(2024, 11, 1, 12),
      );
    });

    test('toIso splits the absolute value', () {
      expect(const Duration(minutes: -90).toIso().toString(), '-PT1H30M0S');
    });
  });
}
