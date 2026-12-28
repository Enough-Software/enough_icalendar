import 'package:enough_icalendar/enough_icalendar.dart';
import 'package:test/test.dart';

void main() {
  test('UTC offsets are written with a sign', () {
    for (final text in ['+0100', '+0000', '-0500', '-0030', '+0530']) {
      expect(UtcOffset(text).toString(), text);
    }
  });

  test('a positive offset property can be created', () {
    final property = UtfOffsetProperty.create(
      UtfOffsetProperty.propertyNameTimezoneOffsetTo,
      UtcOffset.value(offsetHour: 1, offsetMinute: 0),
    )!;

    expect(property.toString().trim(), 'TZOFFSETTO:+0100');
  });
}
