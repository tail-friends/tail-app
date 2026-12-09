enum AnimalFeedStatus { noRecord, upcoming, due, overdue, cooling }

/// Values are supplied by the server; no feeding-date calculation in the app.
final class AnimalFeed {
  const AnimalFeed({
    required this.status,
    this.lastDate,
    this.nextDate,
    this.daysLeft,
  });
  final AnimalFeedStatus status;
  final String? lastDate, nextDate;
  final int? daysLeft;
  String get label => switch (status) {
    AnimalFeedStatus.noRecord => '기록 없음',
    AnimalFeedStatus.cooling => '휴면 중',
    AnimalFeedStatus.due => '오늘 급여',
    AnimalFeedStatus.upcoming => daysLeft == null ? '급여 예정' : '급여 D-$daysLeft',
    AnimalFeedStatus.overdue =>
      daysLeft == null ? '급여 지남' : '급여 ${daysLeft!.abs()}일 지남',
  };
}

final class AnimalSummary {
  const AnimalSummary({
    required this.id,
    required this.name,
    required this.species,
    required this.feed,
    required this.alertCount,
    this.morph,
  });
  final int id;
  final String name, species;
  final String? morph;
  final AnimalFeed feed;
  final int alertCount;
  String get description =>
      [species, if (morph?.isNotEmpty == true) morph!].join(' · ');
}
