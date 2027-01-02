import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';

enum TodayCategory { overdue, feeding, schedule, alert, done }

class TodayTask {
  const TodayTask({
    required this.key,
    required this.category,
    required this.title,
    required this.description,
    this.animalId,
  });
  final String key, title, description;
  final TodayCategory category;
  final int? animalId;
}

class TodaySnapshot {
  const TodaySnapshot(this.date, this.tasks);
  final String date;
  final List<TodayTask> tasks;
  static String dateValue(Object? input) {
    if (input is! String ||
        !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(input) ||
        DateTime.tryParse(input)?.toIso8601String().substring(0, 10) != input) {
      throw const FormatException('Invalid today date.');
    }
    return input;
  }

  static int id(Object? value) {
    if (value is! int || value <= 0) {
      throw const FormatException('Invalid task ID.');
    }
    return value;
  }

  static String text(Object? value) {
    if (value is! String) throw const FormatException('Invalid task text.');
    return value;
  }

  factory TodaySnapshot.fromJson(Object? json) {
    if (json is! Map) throw const FormatException('Invalid today response.');
    final date = dateValue(json['date']);
    final tasks = <TodayTask>[];
    for (final field in ['feeds', 'schedules', 'alerts', 'done']) {
      if (json[field] is! List) {
        throw const FormatException('Missing task list.');
      }
      for (final row in json[field] as List) {
        if (row is! Map) throw const FormatException('Invalid task.');
        final animalId = row['animalId'] == null ? null : id(row['animalId']);
        if (field == 'feeds') {
          if (animalId == null || !['DUE', 'OVERDUE'].contains(row['status'])) {
            throw const FormatException('Invalid feed task.');
          }
          final suggested = row['suggested'];
          String description = '';
          if (suggested != null) {
            if (suggested is! Map ||
                suggested['count'] is! int ||
                (suggested['count'] as int) < 0) {
              throw const FormatException('Invalid suggestion.');
            }
            description = '${text(suggested['food'])} ${suggested['count']}마리';
          }
          final overdue = row['status'] == 'OVERDUE';
          if (overdue) {
            if (row['overdueDays'] is! int || (row['overdueDays'] as int) < 0) {
              throw const FormatException('Invalid overdue day.');
            }
            description =
                '${row['overdueDays']}일 지남${description.isEmpty ? '' : ' · $description'}';
          }
          tasks.add(
            TodayTask(
              key: 'feed-$animalId',
              category: overdue ? TodayCategory.overdue : TodayCategory.feeding,
              title: text(row['name']),
              description: description,
              animalId: animalId,
            ),
          );
        } else if (field == 'schedules') {
          final scheduleId = id(row['scheduleId']);
          tasks.add(
            TodayTask(
              key: 'schedule-$scheduleId',
              category: TodayCategory.schedule,
              title: text(row['name']),
              description: dateValue(row['nextDate']),
              animalId: animalId,
            ),
          );
        } else if (field == 'alerts') {
          const labels = {
            'REFUSAL_ALERT': '안 먹음 기록 확인',
            'WEIGHT_LOSS_ALERT': '체중 기록 확인',
            'STOOL_ALERT': '배변 기록 확인',
            'ENV_WARNING': '온습도 확인',
            'HEALTH_CHECK_ATTENTION': '건강 체크 확인',
          };
          if (animalId == null) {
            throw const FormatException('Invalid alert animal.');
          }
          tasks.add(
            TodayTask(
              key: 'alert-${id(row['id'])}',
              category: TodayCategory.alert,
              title: '건강 경고',
              description: labels[text(row['type'])] ?? '경고 내용을 확인해 주세요.',
              animalId: animalId,
            ),
          );
        } else {
          final type = text(row['type']);
          final taskId = id(
            type == 'SCHEDULE' ? row['scheduleId'] : row['logId'],
          );
          tasks.add(
            TodayTask(
              key: 'done-$type-$taskId',
              category: TodayCategory.done,
              title: type == 'SCHEDULE' ? '일정 완료' : '기록 완료',
              description: type,
              animalId: animalId,
            ),
          );
        }
      }
    }
    if (tasks.map((t) => t.key).toSet().length != tasks.length) {
      throw const FormatException('Duplicate today task.');
    }
    return TodaySnapshot(date, List.unmodifiable(tasks));
  }
}

class TodayRepository {
  TodayRepository(this.client, {required this.isAuthenticated});
  final ApiClient client;
  final bool Function() isAuthenticated;
  Future<TodaySnapshot> load({CancelToken? cancelToken}) async {
    if (!isAuthenticated()) {
      throw const ApiException(ApiFailureKind.authenticationRequired);
    }
    final response = await client.request<TodaySnapshot>(
      '/api/v1/today',
      cancelToken: cancelToken,
      decodeData: TodaySnapshot.fromJson,
    );
    if (!isAuthenticated()) {
      throw const ApiException(ApiFailureKind.sessionExpired);
    }
    return response.data ??
        (throw const ApiException(ApiFailureKind.invalidResponse));
  }
}
