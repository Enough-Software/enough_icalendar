import 'package:enough_icalendar/enough_icalendar.dart';
import 'package:test/test.dart';

void main() {
  test('Google Calendar event invitation (RFC 5546 §3.2.2)', () {
    final calendar = _parse(_googleRequest);
    expect(calendar.method, Method.request);
    final event = calendar.children.whereType<VEvent>().single;
    expect(event.uid, '65m17hsdolmotv3kvmrtg40ont@google.com');
    expect(event.timeStamp, DateTime.utc(2021, 3, 22, 9, 12, 20));
    expect(event.start, DateTime.utc(2021, 3, 22, 9, 30));
    expect(event.end, DateTime.utc(2021, 3, 22, 10, 30));
    expect(event.organizer?.email, 'organizer@example.com');
    expect(event.attendees.map((attendee) => attendee.participantStatus), [
      ParticipantStatus.accepted,
      ParticipantStatus.needsAction,
    ]);
    final invitee = event.attendees.last;
    expect(invitee.email, 'homer@example.com');
    expect(invitee.role, Role.requiredParticipant);
    expect(invitee.rsvp, isTrue);
    expect(invitee.parameters['X-NUM-GUESTS']?.textValue, '0');
    expect(
      event.description,
      'This is a test. <b>Bold</b>. <i>Italic</i>.&nbsp;<br><br>Will '
      'discuss address for email &lt;foo@example.com&gt; and '
      'http://example.com?foo=bar.',
    );
  });

  test('Stalwart event reply without DTSTART (RFC 5546 §3.2.3)', () {
    final calendar = _parse(_stalwartReply);
    expect(calendar.method, Method.reply);
    final event = calendar.children.whereType<VEvent>().single;
    expect(event.uid, '1i1q751ha9m3pvve32e3g8l0er@google.com');
    expect(event.timeStamp, DateTime.utc(2025, 9, 5, 21, 31, 7));
    expect(event.start, isNull);
    expect(event.sequence, 0);
    expect(event.organizer?.email, 'organizer@example.com');
    final attendee = event.attendees.single;
    expect(attendee.email, 'attendee@example.com');
    expect(attendee.participantStatus, ParticipantStatus.declined);
    expect(event.requestStatus, '2.0;Success');
    expect(event.requestStatusIsSuccess, isTrue);
  });

  test('Nextcloud busy-time reply (RFC 5546 §3.3.3)', () {
    final calendar = _parse(_nextcloudFreeBusyReply);
    expect(calendar.method, Method.reply);
    final reply = calendar.children.whereType<VFreeBusy>().single;
    expect(reply.uid, 'd06786fa-6daf-4798-bbfa-412d79c3382e');
    expect(reply.organizer?.email, 'calendar-user@example.com');
    expect(reply.attendees.single.email, 'calendar-user@example.com');
    expect(reply.start, DateTime.utc(2023, 1, 20, 23));
    expect(reply.end, DateTime.utc(2023, 1, 21, 23));
    final busy = reply.freeBusyProperties.single;
    expect(busy.freeBusyType, FreeBusyTimeType.busy);
    expect(busy.periods.single.startDate, reply.start);
    expect(busy.periods.single.endDate, reply.end);
  });
}

VCalendar _parse(List<String> lines) =>
    VComponent.parse(lines.join('\r\n')) as VCalendar;

// Google Calendar text/calendar payload from Thunderbird's public test mail:
// https://github.com/mozilla/releases-comm-central/blob/21f486c88ba8f0ed502a49e0c7d79fafc36c445a/calendar/test/browser/invitations/data/meet-meeting-invite.eml
// Organizer anonymized and the generated video-call footer omitted.
const _googleRequest = [
  'BEGIN:VCALENDAR',
  'PRODID:-//Google Inc//Google Calendar 70.9054//EN',
  'VERSION:2.0',
  'CALSCALE:GREGORIAN',
  'METHOD:REQUEST',
  'BEGIN:VEVENT',
  'DTSTART:20210322T093000Z',
  'DTEND:20210322T103000Z',
  'DTSTAMP:20210322T091220Z',
  'ORGANIZER;CN=organizer@example.com:mailto:organizer@example.com',
  'UID:65m17hsdolmotv3kvmrtg40ont@google.com',
  'ATTENDEE;CUTYPE=INDIVIDUAL;ROLE=REQ-PARTICIPANT;PARTSTAT=ACCEPTED;RSVP=TRUE',
  ' ;CN=organizer@example.com;X-NUM-GUESTS=0:mailto:organizer@example.com',
  'ATTENDEE;CUTYPE=INDIVIDUAL;ROLE=REQ-PARTICIPANT;PARTSTAT=NEEDS-ACTION;RSVP=',
  ' TRUE;CN=homer@example.com;X-NUM-GUESTS=0:mailto:homer@example.com',
  'X-MICROSOFT-CDO-OWNERAPPTID:-410050292',
  'CREATED:20210322T091220Z',
  r'DESCRIPTION:This is a test. <b>Bold</b>. <i>Italic</i>.&nbsp\;<br><br>Will ',
  r' discuss address for email &lt\;foo@example.com&gt\; and http://example.com?',
  ' foo=bar.',
  'LAST-MODIFIED:20210322T091220Z',
  'LOCATION:',
  'SEQUENCE:0',
  'STATUS:CONFIRMED',
  'SUMMARY:Meeeeet me HTML',
  'TRANSP:OPAQUE',
  'END:VEVENT',
  'END:VCALENDAR',
  '',
];

// Stalwart's outgoing REPLY, decoded from the quoted-printable mail excerpt
// in https://github.com/stalwartlabs/stalwart/issues/2102.
// Organizer and attendee anonymized.
const _stalwartReply = [
  'BEGIN:VCALENDAR',
  'VERSION:2.0',
  'PRODID:-//Stalwart Labs LLC//Stalwart Server//EN',
  'METHOD:REPLY',
  'BEGIN:VEVENT',
  'DTSTAMP:20250905T213107Z',
  'SEQUENCE:0',
  'UID:1i1q751ha9m3pvve32e3g8l0er@google.com',
  'ORGANIZER;CN="Organizer":mailto:organizer@example.com',
  'ATTENDEE;CN=attendee@example.com;PARTSTAT=DECLINED;CUTYPE=INDIVIDUAL;ROLE=',
  ' REQ-PARTICIPANT;X-NUM-GUESTS=0:mailto:attendee@example.com',
  'REQUEST-STATUS:2.0;Success',
  'END:VEVENT',
  'END:VCALENDAR',
  '',
];

// Nextcloud/Sabre outbox response from
// https://github.com/nextcloud/calendar/issues/4901 (addresses anonymized).
const _nextcloudFreeBusyReply = [
  'BEGIN:VCALENDAR',
  'VERSION:2.0',
  'PRODID:-//Sabre//Sabre VObject 4.4.2//EN',
  'CALSCALE:GREGORIAN',
  'METHOD:REPLY',
  'BEGIN:VFREEBUSY',
  'DTSTART:20230120T230000Z',
  'DTEND:20230121T230000Z',
  'DTSTAMP:20230116T122046Z',
  'FREEBUSY:20230120T230000Z/20230121T230000Z',
  'ATTENDEE:mailto:calendar-user@example.com',
  'UID:d06786fa-6daf-4798-bbfa-412d79c3382e',
  'ORGANIZER;CN=admin:mailto:calendar-user@example.com',
  'END:VFREEBUSY',
  'END:VCALENDAR',
  '',
];
