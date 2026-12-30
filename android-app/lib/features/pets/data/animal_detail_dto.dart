import '../domain/animal_detail.dart';
import 'animal_list_dto.dart';

final class AnimalDetailDto {
  AnimalDetailDto.fromJson(Object? data) {
    final json = _map(data);
    final id = _positiveId(json['id']);
    final alerts = <AnimalAlert>[];
    final alertIds = <int>{};
    if (json['alerts'] is! List) throw const FormatException('Invalid alerts.');
    for (final item in json['alerts'] as List) {
      final a = _map(item);
      final alertId = _positiveId(a['id']);
      if (!alertIds.add(alertId) || _positiveId(a['animalId']) != id) {
        throw const FormatException('Invalid alert identity.');
      }
      final instant = _text(a['createdAt']);
      if (instant.length < 20 ||
          !RegExp(r'(Z|[+-]\d{2}:\d{2})$').hasMatch(instant)) {
        throw const FormatException('Invalid Instant.');
      }
      _date(instant.substring(0, 10));
      final createdAt = DateTime.tryParse(instant);
      if (createdAt == null) throw const FormatException('Invalid Instant.');
      alerts.add(
        AnimalAlert(
          id: alertId,
          animalId: id,
          type: _enum(a['type'], {
            'REFUSAL_ALERT': AnimalAlertType.refusal,
            'WEIGHT_LOSS_ALERT': AnimalAlertType.weightLoss,
            'STOOL_ALERT': AnimalAlertType.stool,
            'ENV_WARNING': AnimalAlertType.environment,
            'HEALTH_CHECK_ATTENTION': AnimalAlertType.healthCheck,
          }),
          message: _text(a['message']),
          status: _enum(a['status'], {
            'OPEN': AnimalAlertStatus.open,
            'ACKNOWLEDGED': AnimalAlertStatus.acknowledged,
          }),
          createdAt: createdAt.toUtc(),
        ),
      );
    }
    // The list and detail use exactly the same FeedResponse contract.
    final summary = AnimalSummaryDto.fromJson({
      'id': id,
      'name': json['name'],
      'species': json['species'],
      'morph': json['morph'],
      'feed': json['feed'],
      'alertCount': alerts.length,
    }).toDomain();
    final shed = _map(json['shed']), weight = _map(json['weight']);
    if (shed['inBluePhase'] is! bool ||
        (shed['complete'] != null && shed['complete'] is! bool)) {
      throw const FormatException('Invalid shed flags.');
    }
    final avg = shed['avgIntervalDays'];
    if (avg != null && (avg is! int || avg < 0)) {
      throw const FormatException('Invalid shed interval.');
    }
    final interval = json['feedIntervalDays'];
    if (interval is! int || interval < 1 || interval > 60) {
      throw const FormatException('Invalid feed interval.');
    }
    AnimalCooling? cooling;
    if (json['cooling'] != null) {
      final c = _map(json['cooling']);
      cooling = AnimalCooling(
        startDate:
            _date(c['startDate']) ??
            (throw const FormatException('Missing cooling start.')),
        endDate: _date(c['endDate']),
      );
    }
    AnimalCharacter? character;
    if (json['character'] != null) {
      final c = _map(json['character']), colors = _map(c['colors']);
      final palette = <String, String?>{};
      for (final key in ['body', 'pattern', 'belly', 'eye']) {
        final color = _optionalText(colors[key]);
        if (color != null && !RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(color)) {
          throw const FormatException('Invalid character color.');
        }
        palette[key] = color;
      }
      character = AnimalCharacter(
        shape: _enum(c['shape'], {
          'gecko': CharacterShape.gecko,
          'lizard': CharacterShape.lizard,
          'snake': CharacterShape.snake,
          'turtle': CharacterShape.turtle,
        }),
        pattern: _enum(c['patternType'], {
          'spots': CharacterPattern.spots,
          'bands': CharacterPattern.bands,
          'stripes': CharacterPattern.stripes,
          'none': CharacterPattern.none,
        }),
        colors: Map.unmodifiable(palette),
        home: c['home'] == null
            ? null
            : _enum(c['home'], {
                'desert': AnimalHome.desert,
                'forest': AnimalHome.forest,
                'rock': AnimalHome.rock,
                'night': AnimalHome.night,
                'pond': AnimalHome.pond,
              }),
        enclosureId: c['enclosureId'] == null
            ? null
            : _positiveId(c['enclosureId']),
      );
    }
    _detail = AnimalDetail(
      id: id,
      name: summary.name,
      species: summary.species,
      morph: summary.morph,
      sex: json['sex'] == null
          ? null
          : _enum(json['sex'], {
              'MALE': AnimalSex.male,
              'FEMALE': AnimalSex.female,
              'UNKNOWN': AnimalSex.unknown,
            }),
      hatchDate: _date(json['hatchDate']),
      feedIntervalDays: interval,
      memo: _optionalText(json['memo']),
      feed: summary.feed,
      shed: AnimalShed(
        lastDate: _date(shed['lastDate']),
        complete: shed['complete'] as bool?,
        avgIntervalDays: avg as int?,
        predictedDate: _date(shed['predictedDate']),
        inBluePhase: shed['inBluePhase'] as bool,
      ),
      weight: AnimalWeight(
        latest: _number(weight['latest']),
        diff: _number(weight['diff']),
      ),
      character: character,
      cooling: cooling,
      alerts: List.unmodifiable(alerts),
      mood: _enum(json['mood'], {
        'SLEEPING': AnimalMood.sleeping,
        'UNWELL': AnimalMood.unwell,
        'HUNGRY': AnimalMood.hungry,
        'FEED_DAY': AnimalMood.feedDay,
        'JUST_SHED': AnimalMood.justShed,
        'NORMAL': AnimalMood.normal,
      }),
    );
  }
  late final AnimalDetail _detail;
  AnimalDetail toDomain() => _detail;
  static Map<String, dynamic> _map(Object? v) {
    if (v is! Map<String, dynamic>) {
      throw const FormatException('Invalid object.');
    }
    return v;
  }

  static int _positiveId(Object? v) {
    if (v is! int || v <= 0) throw const FormatException('Invalid ID.');
    return v;
  }

  static String _text(Object? v) {
    if (v is! String || v.trim().isEmpty) {
      throw const FormatException('Invalid text.');
    }
    return v;
  }

  static String? _optionalText(Object? v) {
    if (v != null && v is! String) {
      throw const FormatException('Invalid optional text.');
    }
    return v as String?;
  }

  static String? _date(Object? v) {
    if (v == null) return null;
    final text = _text(v), date = DateTime.tryParse(v as String);
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(text) ||
        date == null ||
        date.toIso8601String().substring(0, 10) != text) {
      throw const FormatException('Invalid LocalDate.');
    }
    return text;
  }

  static double? _number(Object? v) {
    if (v == null) return null;
    if (v is! num || !v.isFinite) {
      throw const FormatException('Invalid decimal.');
    }
    return v.toDouble();
  }

  static T _enum<T>(Object? v, Map<String, T> values) {
    if (!values.containsKey(v)) throw const FormatException('Unknown enum.');
    return values[v]!;
  }
}
