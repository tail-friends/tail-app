import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/features/records/data/log_list_response.dart';

void main() {
  test('parses paged entries and nullable nextCursor', () {
    final page = LogListPage.fromJson({
      'logs': [
        {
          'id': 12,
          'type': 'FEED',
          'date': '2026-12-30',
          'food': '귀뚜라미',
          'count': 5,
          'refused': false,
          'dusted': true,
          'memo': null,
        },
        {
          'id': 10,
          'type': 'ENV',
          'date': '2026-12-29',
          'hot': 31.5,
          'cool': 24,
          'humidity': 58,
          'memo': '오후 측정',
        },
      ],
      'nextCursor': 10,
    });

    expect(page.nextCursor, 10);
    expect(page.logs.map((log) => log.id), [12, 10]);
    expect(page.logs.first.type, LogRecordType.feed);
    expect(page.logs.first.dusted, isTrue);
    expect(page.logs.last.hot, 31.5);
    expect(page.logs.last.humidity, 58);
  });

  test('accepts empty page and null cursor', () {
    final page = LogListPage.fromJson({'logs': [], 'nextCursor': null});
    expect(page.logs, isEmpty);
    expect(page.nextCursor, isNull);
  });

  test('rejects malformed dates, unknown enum values, and invalid cursor', () {
    expect(
      () => LogListPage.fromJson({
        'logs': [
          {'id': 4, 'type': 'SOMETHING', 'date': '2026-12-30', 'memo': null},
        ],
        'nextCursor': null,
      }),
      throwsFormatException,
    );
    expect(
      () => LogRecord.fromJson({
        'id': 4,
        'type': 'WEIGHT',
        'date': '2026-02-30',
        'value': 10,
        'memo': '',
      }),
      throwsFormatException,
    );
    expect(
      () => LogListPage.fromJson({'logs': [], 'nextCursor': 0}),
      throwsFormatException,
    );
  });

  test('rejects duplicate record IDs within one server page', () {
    final item = {'id': 4, 'type': 'NOTE', 'date': '2026-12-30', 'memo': '메모'};
    expect(
      () => LogListPage.fromJson({
        'logs': [item, item],
        'nextCursor': null,
      }),
      throwsFormatException,
    );
  });
}
