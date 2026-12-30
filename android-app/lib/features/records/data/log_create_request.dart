import 'dart:math';
import 'dart:convert';

import '../../pets/domain/animal_summary.dart';

/// FEED payload matching tail-server LogCreateRequest.
final class LogCreateRequest {
  LogCreateRequest({
    required this.animalId,
    required this.date,
    required this.food,
    required this.count,
    required this.refused,
    required this.dusted,
    required this.memo,
    String? clientId,
  }) : clientId = clientId ?? _newClientId() {
    if (animalId <= 0 || count < 0 || food.length > 40 || memo.length > 200) {
      throw ArgumentError('Invalid FEED record fields.');
    }
    final parsedDate = DateTime.tryParse(date);
    if (parsedDate == null ||
        date.length != 10 ||
        parsedDate.toIso8601String().substring(0, 10) != date) {
      throw ArgumentError('Invalid record date.');
    }
  }

  final String clientId;
  final int animalId;
  final String date;
  final String food;
  final int count;
  final bool refused;
  final bool dusted;
  final String memo;

  /// Stable request content used to reuse an idempotency key after an
  /// ambiguous network result. The generated clientId is intentionally omitted.
  String get contentKey => jsonEncode({
    'animalId': animalId,
    'type': 'FEED',
    'date': date,
    if (memo.isNotEmpty) 'memo': memo,
    'food': food,
    'count': refused ? 0 : count,
    'refused': refused,
    'dusted': dusted,
  });

  LogCreateRequest withClientId(String value) => LogCreateRequest(
    clientId: value,
    animalId: animalId,
    date: date,
    food: food,
    count: count,
    refused: refused,
    dusted: dusted,
    memo: memo,
  );

  Map<String, Object?> toJson() => {
    'clientId': clientId,
    'animalId': animalId,
    'type': 'FEED',
    'date': date,
    if (memo.isNotEmpty) 'memo': memo,
    'food': food,
    'count': refused ? 0 : count,
    'refused': refused,
    'dusted': dusted,
  };

  static String _newClientId() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes
        .map((value) => value.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}

final class LogCreateResult {
  const LogCreateResult({
    required this.id,
    this.pointsEarned = 0,
    this.newAlerts = const [],
    this.feed,
  });

  factory LogCreateResult.fromJson(Object? value) {
    if (value is! Map<String, dynamic> ||
        value['id'] is! int ||
        (value['id'] as int) <= 0 ||
        value['pointsEarned'] is! int ||
        value['newAlerts'] is! List) {
      throw const FormatException('Invalid log creation response.');
    }
    final alerts = (value['newAlerts'] as List)
        .map((item) {
          if (item is! Map<String, dynamic> ||
              item['id'] is! int ||
              (item['id'] as int) <= 0 ||
              item['animalId'] is! int ||
              (item['animalId'] as int) <= 0 ||
              item['type'] is! String ||
              item['message'] is! String ||
              item['status'] is! String ||
              _instant(item['createdAt']) == null) {
            throw const FormatException('Invalid created log alert.');
          }
          return LogCreateAlert(
            id: item['id'] as int,
            animalId: item['animalId'] as int,
            type: item['type'] as String,
            message: item['message'] as String,
            status: item['status'] as String,
            createdAt: _instant(item['createdAt'])!,
          );
        })
        .toList(growable: false);
    return LogCreateResult(
      id: value['id'] as int,
      pointsEarned: value['pointsEarned'] as int,
      newAlerts: List.unmodifiable(alerts),
      feed: _feed(value['feed']),
    );
  }

  final int id;
  final int pointsEarned;
  final List<LogCreateAlert> newAlerts;
  final AnimalFeed? feed;

  static AnimalFeed _feed(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Invalid created feed state.');
    }
    final status = switch (value['status']) {
      'NO_RECORD' => AnimalFeedStatus.noRecord,
      'UPCOMING' => AnimalFeedStatus.upcoming,
      'DUE' => AnimalFeedStatus.due,
      'OVERDUE' => AnimalFeedStatus.overdue,
      'COOLING' => AnimalFeedStatus.cooling,
      _ => throw const FormatException('Unknown created feed status.'),
    };
    final daysLeft = value['daysLeft'];
    if (daysLeft != null && daysLeft is! int) {
      throw const FormatException('Invalid created feed daysLeft.');
    }
    return AnimalFeed(
      status: status,
      lastDate: _date(value['lastDate']),
      nextDate: _date(value['nextDate']),
      daysLeft: daysLeft as int?,
    );
  }

  static String? _date(Object? value) {
    if (value == null) return null;
    if (value is! String || !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
      throw const FormatException('Invalid created feed date.');
    }
    final parsed = DateTime.tryParse(value);
    if (parsed == null || parsed.toIso8601String().substring(0, 10) != value) {
      throw const FormatException('Invalid created feed date.');
    }
    return value;
  }

  static DateTime? _instant(Object? value) {
    if (value is! String || !RegExp(r'(Z|[+-]\d{2}:\d{2})$').hasMatch(value)) {
      return null;
    }
    return DateTime.tryParse(value)?.toUtc();
  }
}

final class LogCreateAlert {
  const LogCreateAlert({
    required this.id,
    required this.animalId,
    required this.type,
    required this.message,
    required this.status,
    required this.createdAt,
  });

  final int id;
  final int animalId;
  final String type;
  final String message;
  final String status;
  final DateTime createdAt;
}
