import 'package:enough_icalendar/enough_icalendar.dart';
import 'package:test/test.dart';

void main() {
  test('UNTIL keeps its time', () {
    for (final rule in [
      'FREQ=DAILY;UNTIL=19971224T090000Z',
      'FREQ=DAILY;UNTIL=19971224T000000Z',
      'FREQ=DAILY;UNTIL=19971224T090000',
      'FREQ=DAILY;UNTIL=19971224',
    ]) {
      expect(Recurrence.parse(rule).toString(), rule);
    }
  });
}
