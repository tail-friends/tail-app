import 'animal_summary.dart';

enum AnimalSex { male, female, unknown }

enum AnimalMood { sleeping, unwell, hungry, feedDay, justShed, normal }

enum AnimalAlertType { refusal, weightLoss, stool, environment, healthCheck }

enum AnimalAlertStatus { open, acknowledged }

enum CharacterShape { gecko, lizard, snake, turtle }

enum CharacterPattern { spots, bands, stripes, none }

enum AnimalHome { desert, forest, rock, night, pond }

final class AnimalShed {
  const AnimalShed({
    this.lastDate,
    this.complete,
    this.avgIntervalDays,
    this.predictedDate,
    required this.inBluePhase,
  });
  final String? lastDate, predictedDate;
  final bool? complete;
  final int? avgIntervalDays;
  final bool inBluePhase;
}

final class AnimalWeight {
  const AnimalWeight({this.latest, this.diff});
  final double? latest, diff;
}

final class AnimalCooling {
  const AnimalCooling({required this.startDate, this.endDate});
  final String startDate;
  final String? endDate;
}

final class AnimalCharacter {
  const AnimalCharacter({
    required this.shape,
    required this.pattern,
    required this.colors,
    this.home,
    this.enclosureId,
  });
  final CharacterShape shape;
  final CharacterPattern pattern;
  final Map<String, String?> colors;
  final AnimalHome? home;
  final int? enclosureId;
}

final class AnimalAlert {
  const AnimalAlert({
    required this.id,
    required this.animalId,
    required this.type,
    required this.message,
    required this.status,
    required this.createdAt,
  });
  final int id, animalId;
  final AnimalAlertType type;
  final String message;
  final AnimalAlertStatus status;
  final DateTime createdAt;
}

final class AnimalDetail {
  const AnimalDetail({
    required this.id,
    required this.name,
    required this.species,
    this.morph,
    this.sex,
    this.hatchDate,
    required this.feedIntervalDays,
    this.memo,
    required this.feed,
    required this.shed,
    required this.weight,
    this.character,
    this.cooling,
    required this.alerts,
    required this.mood,
  });
  final int id;
  final String name, species;
  final String? morph, hatchDate, memo;
  final AnimalSex? sex;
  final int feedIntervalDays;
  final AnimalFeed feed;
  final AnimalShed shed;
  final AnimalWeight weight;
  final AnimalCharacter? character;
  final AnimalCooling? cooling;
  final List<AnimalAlert> alerts;
  final AnimalMood mood;
  // Current AnimalResponse has no speciesId. Never infer one from species text.
}
