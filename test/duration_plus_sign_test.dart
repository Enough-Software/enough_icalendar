import 'package:enough_icalendar/enough_icalendar.dart';
import 'package:test/test.dart';

void main() {
  test('a duration may start with a plus sign', () {
    expect(IsoDuration.parse('+P1DT2H').toString(), 'P1DT2H0M0S');
    expect(IsoDuration.parse('+PT15M').isNegativeDuration, isFalse);
  });
}
