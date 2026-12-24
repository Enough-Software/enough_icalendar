import 'package:enough_icalendar/enough_icalendar.dart';
import 'package:test/test.dart';

void main() {
  test('GOV.UK bank holidays use date-only starts and exclusive ends', () {
    final calendar = VComponent.parse(_bankHolidays.join('\r\n')) as VCalendar;
    final events = calendar.children.whereType<VEvent>().toList();

    expect(calendar.method, Method.publish);
    expect(events.map((event) => event.summary), [
      'New Year’s Day',
      'Good Friday',
    ]);
    final newYear = events.first;
    expect(
      newYear.uid,
      'ca6af7456b0088abad9a69f9f620f5ac-2021-01-01-NewYearsDay@gov.uk',
    );
    expect(newYear.start, DateTime(2021, 1, 1));
    expect(newYear.end, DateTime(2021, 1, 2));
    expect(newYear['DTSTART']?[ParameterType.value]?.value, ValueType.date);
    expect(newYear['DTEND']?[ParameterType.value]?.value, ValueType.date);
    expect(newYear.timeStamp, DateTime.utc(2026, 12, 24, 4, 35, 2));
    expect(events.last.start, DateTime(2021, 4, 2));
    expect(events.last.end, DateTime(2021, 4, 3));
  });

  test('IETF 125 agenda preserves spaces at RFC 5545 folds', () {
    final calendar = VComponent.parse(_ietf125.join('\r\n')) as VCalendar;
    final event = calendar.event!;

    expect(event.uid, 'ietf-125-19915-irtfopen');
    expect(event.start, DateTime.utc(2026, 3, 17, 1));
    expect(event.end, DateTime.utc(2026, 3, 17, 3));
    expect(event.status, EventStatus.confirmed);
    expect(event.location, 'Grand Ballroom 3');
    expect(
      event.url,
      Uri.parse('https://datatracker.ietf.org/meeting/125/session/irtfopen'),
    );
    expect(event['X-MEETING-TZ']?.textValue, 'Asia/Shanghai');
    expect(
      event.description,
      'Session I\n\n'
      'Note: Internetworking Challenges for AI\n\n'
      'Onsite tool: https://meetings.conf.meetecho.com/onsite125/?session=35170\n\n'
      'Meetecho: https://meetings.conf.meetecho.com/ietf125/?session=35170\n\n'
      'Session materials: https://datatracker.ietf.org/meeting/125/session/irtfopen\n\n'
      'See in schedule: https://datatracker.ietf.org/meeting/125/agenda'
      '#row-125-2026-03-17-tue-0100-irtf-irtfopen\n\n'
      'Agenda https://datatracker.ietf.org/meeting/125/materials/agenda-125-irtfopen',
    );
  });
}

// Excerpt from https://www.gov.uk/bank-holidays/england-and-wales.ics.
// Contains public sector information licensed under the Open Government
// Licence: https://www.nationalarchives.gov.uk/doc/open-government-licence/version/1/open-government-licence.htm
const _bankHolidays = [
  'BEGIN:VCALENDAR',
  'VERSION:2.0',
  'METHOD:PUBLISH',
  'PRODID:-//uk.gov/GOVUK calendars//EN',
  'CALSCALE:GREGORIAN',
  'BEGIN:VEVENT',
  'DTEND;VALUE=DATE:20210102',
  'DTSTART;VALUE=DATE:20210101',
  'SUMMARY:New Year’s Day',
  'UID:ca6af7456b0088abad9a69f9f620f5ac-2021-01-01-NewYearsDay@gov.uk',
  'SEQUENCE:0',
  'DTSTAMP:20261224T043502Z',
  'END:VEVENT',
  'BEGIN:VEVENT',
  'DTEND;VALUE=DATE:20210403',
  'DTSTART;VALUE=DATE:20210402',
  'SUMMARY:Good Friday',
  'UID:ca6af7456b0088abad9a69f9f620f5ac-2021-04-02-GoodFriday@gov.uk',
  'SEQUENCE:0',
  'DTSTAMP:20261224T043502Z',
  'END:VEVENT',
  'END:VCALENDAR',
  '',
];

// Excerpt from https://datatracker.ietf.org/meeting/125/agenda.ics.
// The two spaces before "tool" and "materials" are present in the export.
const _ietf125 = [
  'BEGIN:VCALENDAR',
  'VERSION:2.0',
  'PRODID:-//IETF//datatracker.ietf.org ical agenda//EN',
  'METHOD:PUBLISH',
  'BEGIN:VEVENT',
  'SUMMARY:irtfopen - IRTF Open Meeting (Internetworking Challenges for AI)',
  'DTSTART:20260317T010000Z',
  'DTEND:20260317T030000Z',
  'DTSTAMP:20260206T204434Z',
  'UID:ietf-125-19915-irtfopen',
  'CLASS:PUBLIC',
  r'DESCRIPTION:Session I\n\nNote: Internetworking Challenges for AI\n\nOnsite',
  r'  tool: https://meetings.conf.meetecho.com/onsite125/?session=35170\n\nMeet',
  r' echo: https://meetings.conf.meetecho.com/ietf125/?session=35170\n\nSession',
  r'  materials: https://datatracker.ietf.org/meeting/125/session/irtfopen\n\nS',
  ' ee in schedule: https://datatracker.ietf.org/meeting/125/agenda#row-125-20',
  r' 26-03-17-tue-0100-irtf-irtfopen\n\nAgenda https://datatracker.ietf.org/mee',
  ' ting/125/materials/agenda-125-irtfopen',
  'LOCATION:Grand Ballroom 3',
  'STATUS:CONFIRMED',
  'URL:https://datatracker.ietf.org/meeting/125/session/irtfopen',
  'X-MEETING-TZ:Asia/Shanghai',
  'END:VEVENT',
  'END:VCALENDAR',
  '',
];
