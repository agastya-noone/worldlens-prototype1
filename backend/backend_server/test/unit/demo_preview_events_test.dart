import 'package:test/test.dart';
import 'package:backend_server/src/venues/worldlens_seed.dart';

void main() {
  DateTime toIst(DateTime utc) =>
      utc.toUtc().add(const Duration(hours: 5, minutes: 30));

  group('WorldLensSeed January 2027 DEMO PREVIEW events', () {
    final demoEvents = WorldLensSeed.buildDemoPreviewEvents(
      createdAt: DateTime.utc(2026, 12, 20),
    );

    test('seeds exactly 10 events across all 5 canonical venues (2 each)', () {
      expect(demoEvents.length, 10);

      final counts = <String, int>{};
      for (final e in demoEvents) {
        counts[e.venueKey] = (counts[e.venueKey] ?? 0) + 1;
      }
      expect(counts[WorldLensSeed.cbitKey], 2);
      expect(counts[WorldLensSeed.cmrtcKey], 2);
      expect(counts[WorldLensSeed.vnrVjietKey], 2);
      expect(counts[WorldLensSeed.jntuhKey], 2);
      expect(counts[WorldLensSeed.iitBombayKey], 2);
    });

    test('every demo event uses unique identityKey and honest non-verified flags',
        () {
      final keys = demoEvents.map((e) => e.identityKey).toSet();
      expect(keys.length, 10);

      for (final e in demoEvents) {
        expect(e.identityKey, isNotNull);
        expect(e.sourceType, WorldLensSeed.demoPreviewSourceType);
        expect(e.isVerified, isFalse);
        expect(e.hasVerifiedDate, isFalse);
        expect(e.sourceUrl, isNull);
        expect(e.registrationUrl, isNull);
      }
    });

    test('preserves exact IST dates and times converted to UTC', () {
      final byTitle = {for (final e in demoEvents) e.title: e};

      final cyberfest = byTitle['CYBERFEST 2027']!;
      expect(toIst(cyberfest.startAt), DateTime.utc(2027, 1, 19));
      expect(toIst(cyberfest.endAt), DateTime.utc(2027, 1, 20, 23, 59, 59));

      final afterhours = byTitle['AFTERHOURS.EXE']!;
      expect(toIst(afterhours.startAt), DateTime.utc(2027, 1, 31, 17, 0));
      expect(toIst(afterhours.endAt), DateTime.utc(2027, 1, 31, 22, 0));

      final technova = byTitle['TECHNOVA 2027']!;
      expect(toIst(technova.startAt), DateTime.utc(2027, 1, 22));
      expect(toIst(technova.endAt), DateTime.utc(2027, 1, 23, 23, 59, 59));

      final carnival = byTitle['CAMPUS CARNIVAL 2027']!;
      expect(toIst(carnival.startAt), DateTime.utc(2027, 1, 30, 16, 0));
      expect(toIst(carnival.endAt), DateTime.utc(2027, 1, 30, 21, 0));

      final codestorm = byTitle['CODESTORM 2027']!;
      expect(toIst(codestorm.startAt), DateTime.utc(2027, 1, 21, 9, 0));
      expect(toIst(codestorm.endAt), DateTime.utc(2027, 1, 21, 17, 0));

      final pulse = byTitle['VNR CULTURAL PULSE 2027']!;
      expect(toIst(pulse.startAt), DateTime.utc(2027, 1, 29));
      expect(toIst(pulse.endAt), DateTime.utc(2027, 1, 30, 23, 59, 59));

      final innovatex = byTitle['INNOVATEX 2027']!;
      expect(toIst(innovatex.startAt), DateTime.utc(2027, 1, 23));
      expect(toIst(innovatex.endAt), DateTime.utc(2027, 1, 24, 23, 59, 59));

      final udbhav = byTitle['UDBHAV 2027']!;
      expect(toIst(udbhav.startAt), DateTime.utc(2027, 1, 30));
      expect(toIst(udbhav.endAt), DateTime.utc(2027, 1, 30, 23, 59, 59));

      final futuretech = byTitle['FUTURETECH SHOWCASE 2027']!;
      expect(toIst(futuretech.startAt), DateTime.utc(2027, 1, 16));
      expect(toIst(futuretech.endAt), DateTime.utc(2027, 1, 17, 23, 59, 59));

      final creators = byTitle["CREATOR'S MEETUP 2027"]!;
      expect(toIst(creators.startAt), DateTime.utc(2027, 1, 24));
      expect(toIst(creators.endAt), DateTime.utc(2027, 1, 24, 23, 59, 59));
    });
  });
}
