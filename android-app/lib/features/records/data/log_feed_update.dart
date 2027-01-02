import 'log_list_response.dart';

/// Null/omitted values preserve server fields. Empty memo clears a FEED memo.
class LogFeedUpdate {
  LogFeedUpdate({
    required LogRecord original,
    required String food,
    required int count,
    required bool refused,
    required String memo,
  }) {
    if (original.type != LogRecordType.feed ||
        food.length > 40 ||
        count < 0 ||
        memo.length > 200) {
      throw ArgumentError('Invalid feed update.');
    }
    _fields = Map.unmodifiable({
      if (food != original.food) 'food': food,
      if (count != original.count) 'count': count,
      if (refused != original.refused) 'refused': refused,
      if (memo != (original.memo ?? '')) 'memo': memo,
    });
  }
  late final Map<String, Object> _fields;
  bool get isEmpty => _fields.isEmpty;
  Map<String, Object> toJson() => _fields;
}
