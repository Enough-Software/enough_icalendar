import 'package:enough_icalendar/enough_icalendar.dart';
import 'package:test/test.dart';

void main() {
  test('delegatedFrom is stored as DELEGATED-FROM', () {
    final attendee = AttendeeProperty.create(attendeeEmail: 'a@example.com')!
      ..delegatedFromEmail = 'b@example.com';

    expect(attendee.delegatedFromEmail, 'b@example.com');
    expect(attendee.delegatedToEmail, isNull);
    expect(attendee.toString(), contains('DELEGATED-FROM='));
  });
}
