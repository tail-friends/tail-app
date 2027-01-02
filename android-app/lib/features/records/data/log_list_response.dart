enum LogRecordType {
  feed('FEED'),
  shed('SHED'),
  weight('WEIGHT'),
  clean('CLEAN'),
  environment('ENV'),
  note('NOTE');

  const LogRecordType(this.serverValue);
  final String serverValue;

  static LogRecordType parse(Object? value) => values.firstWhere(
    (type) => type.serverValue == value,
    orElse: () => throw const FormatException('Unknown log type.'),
  );
}

/// One entry from the server's `LogResponse`. Non-matching type fields are null.
final class LogRecord {
  const LogRecord({
    required this.id,
    required this.type,
    required this.date,
    required this.memo,
    this.food,
    this.count,
    this.refused,
    this.dusted,
    this.stage,
    this.complete,
    this.value,
    this.full,
    this.stool,
    this.hot,
    this.cool,
    this.humidity,
  });

  factory LogRecord.fromJson(Object? value) {
    if (value is! Map<String, dynamic> ||
        value['id'] is! int ||
        (value['id'] as int) <= 0 ||
        value['date'] is! String ||
        !_validDate(value['date'] as String) ||
        !value.containsKey('memo') ||
        (value['memo'] != null && value['memo'] is! String)) {
      throw const FormatException('Invalid log response.');
    }
    final type = LogRecordType.parse(value['type']);
    final record = LogRecord(
      id: value['id'] as int,
      type: type,
      date: value['date'] as String,
      memo: value['memo'] as String?,
      food: _string(value, 'food'),
      count: _int(value, 'count'),
      refused: _bool(value, 'refused'),
      dusted: _bool(value, 'dusted'),
      stage: _enum(value, 'stage', const {'BLUE', 'SHED'}),
      complete: _bool(value, 'complete'),
      value: _number(value, 'value'),
      full: _bool(value, 'full'),
      stool: _enum(value, 'stool', const {'NORMAL', 'LOOSE', 'NONE'}),
      hot: _number(value, 'hot'),
      cool: _number(value, 'cool'),
      humidity: _int(value, 'humidity'),
    );
    if (!_hasRequiredFields(record)) {
      throw const FormatException('Log fields do not match the record type.');
    }
    return record;
  }

  final int id;
  final LogRecordType type;
  final String date;
  final String? food;
  final int? count;
  final bool? refused;
  final bool? dusted;
  final String? stage;
  final bool? complete;
  final num? value;
  final bool? full;
  final String? stool;
  final num? hot;
  final num? cool;
  final int? humidity;
  final String? memo;

  static bool _validDate(String value) {
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) return false;
    final parsed = DateTime.tryParse(value);
    return parsed != null && parsed.toIso8601String().substring(0, 10) == value;
  }

  static String? _string(Map<String, dynamic> value, String key) {
    final field = value[key];
    if (field != null && field is! String) {
      throw FormatException('Invalid log $key field.');
    }
    return field as String?;
  }

  static int? _int(Map<String, dynamic> value, String key) {
    final field = value[key];
    if (field != null && field is! int) {
      throw FormatException('Invalid log $key field.');
    }
    return field as int?;
  }

  static bool? _bool(Map<String, dynamic> value, String key) {
    final field = value[key];
    if (field != null && field is! bool) {
      throw FormatException('Invalid log $key field.');
    }
    return field as bool?;
  }

  static num? _number(Map<String, dynamic> value, String key) {
    final field = value[key];
    if (field != null && field is! num) {
      throw FormatException('Invalid log $key field.');
    }
    return field as num?;
  }

  static String? _enum(
    Map<String, dynamic> value,
    String key,
    Set<String> allowed,
  ) {
    final field = _string(value, key);
    if (field != null && !allowed.contains(field)) {
      throw FormatException('Unknown log $key value.');
    }
    return field;
  }

  static bool _hasRequiredFields(LogRecord record) => switch (record.type) {
    LogRecordType.feed =>
      record.food != null &&
          record.count != null &&
          record.refused != null &&
          record.dusted != null,
    LogRecordType.shed => record.stage != null && record.complete != null,
    LogRecordType.weight => record.value != null,
    LogRecordType.clean => record.full != null && record.stool != null,
    LogRecordType.environment =>
      record.hot != null && record.cool != null && record.humidity != null,
    LogRecordType.note => record.memo != null,
  };
}

final class LogListPage {
  const LogListPage({required this.logs, required this.nextCursor});

  factory LogListPage.fromJson(Object? value) {
    if (value is! Map<String, dynamic> ||
        value['logs'] is! List ||
        (value['nextCursor'] != null &&
            (value['nextCursor'] is! int ||
                (value['nextCursor'] as int) <= 0))) {
      throw const FormatException('Invalid log list response.');
    }
    final logs = (value['logs'] as List)
        .map(LogRecord.fromJson)
        .toList(growable: false);
    final ids = logs.map((log) => log.id).toSet();
    if (ids.length != logs.length) {
      throw const FormatException('Duplicate log IDs in page.');
    }
    return LogListPage(
      logs: List.unmodifiable(logs),
      nextCursor: value['nextCursor'] as int?,
    );
  }

  final List<LogRecord> logs;
  final int? nextCursor;
}
