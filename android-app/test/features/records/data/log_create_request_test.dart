import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/features/records/data/log_create_request.dart';
import 'package:tail_friends/features/pets/domain/animal_summary.dart';

void main() {
  test('serializes FEED contract fields with a UUID client id', () {
    final request = LogCreateRequest(
      animalId: 42,
      date: '2026-10-22',
      food: '귀뚜라미',
      count: 5,
      refused: false,
      dusted: true,
      memo: '잘 먹음',
    );

    expect(request.clientId, matches(RegExp(r'^[0-9a-f-]{36}$')));
    expect(request.toJson(), {
      'clientId': request.clientId,
      'animalId': 42,
      'type': 'FEED',
      'date': '2026-10-22',
      'memo': '잘 먹음',
      'food': '귀뚜라미',
      'count': 5,
      'refused': false,
      'dusted': true,
    });
  });

  test('refused feeds serialize count as zero and omit empty memo', () {
    final request = LogCreateRequest(
      animalId: 3,
      date: '2026-01-02',
      food: '밀웜',
      count: 5,
      refused: true,
      dusted: false,
      memo: '',
    );

    expect(request.toJson()['count'], 0);
    expect(request.toJson()['refused'], isTrue);
    expect(request.toJson().containsKey('memo'), isFalse);
  });

  test('rejects invalid server-bound values and calendar dates', () {
    expect(
      () => LogCreateRequest(
        animalId: 0,
        date: '2026-01-01',
        food: '귀뚜라미',
        count: 1,
        refused: false,
        dusted: false,
        memo: '',
      ),
      throwsArgumentError,
    );
    expect(
      () => LogCreateRequest(
        animalId: 2,
        date: '2026-02-30',
        food: '귀뚜라미',
        count: 1,
        refused: false,
        dusted: false,
        memo: '',
      ),
      throwsArgumentError,
    );
  });

  test('parses the complete create response and server-derived feed state', () {
    final result = LogCreateResult.fromJson({
      'id': 33,
      'pointsEarned': 2,
      'newAlerts': [],
      'feed': {
        'status': 'UPCOMING',
        'lastDate': '2026-10-22',
        'nextDate': '2026-10-25',
        'daysLeft': 3,
      },
    });

    expect(result.id, 33);
    expect(result.pointsEarned, 2);
    expect(result.newAlerts, isEmpty);
    expect(result.feed?.status, AnimalFeedStatus.upcoming);
    expect(result.feed?.nextDate, '2026-10-25');
    expect(
      () => LogCreateResult.fromJson({
        'id': 33,
        'pointsEarned': 0,
        'newAlerts': [],
        'feed': {'status': 'UNKNOWN'},
      }),
      throwsFormatException,
    );
  });
}
