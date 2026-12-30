import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';

enum GuideSection { habit, feed, env, health }

final class GuideCard {
  GuideCard.fromJson(Map<String, dynamic> json) {
    key = GuideSection.values.firstWhere(
      (v) => v.name.toUpperCase() == json['key'],
      orElse: () => throw const FormatException('Unknown guide section.'),
    );
    title = _text(json['title']);
    if (json['body'] is! String) {
      throw const FormatException('Invalid guide body.');
    }
    body = json['body'] as String;
    updatedAt = _text(json['updatedAt']);
    final date = DateTime.tryParse(updatedAt);
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(updatedAt) ||
        date == null ||
        date.toIso8601String().substring(0, 10) != updatedAt) {
      throw const FormatException('Invalid guide date.');
    }
  }
  late final GuideSection key;
  late final String title, body, updatedAt;
}

String _text(Object? value) {
  if (value is! String || value.trim().isEmpty) {
    throw const FormatException('Invalid guide text.');
  }
  return value;
}

final class SpeciesGuide {
  SpeciesGuide.fromJson(Object? data) {
    if (data is! Map<String, dynamic> ||
        data['speciesId'] is! int ||
        (data['speciesId'] as int) <= 0 ||
        data['sections'] is! List) {
      throw const FormatException('Invalid guide data.');
    }
    speciesId = data['speciesId'] as int;
    name = _text(data['name']);
    final keys = <GuideSection>{};
    final cards = (data['sections'] as List).map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid guide card.');
      }
      final card = GuideCard.fromJson(item);
      if (!keys.add(card.key)) {
        throw const FormatException('Duplicate guide section.');
      }
      return card;
    }).toList()..sort((a, b) => a.key.index.compareTo(b.key.index));
    sections = List.unmodifiable(cards);
  }
  late final int speciesId;
  late final String name;
  late final List<GuideCard> sections;
}

abstract interface class SpeciesGuideRepository {
  Future<SpeciesGuide> load(
    int speciesId, {
    GuideSection? section,
    CancelToken? cancelToken,
  });
}

final class ApiSpeciesGuideRepository implements SpeciesGuideRepository {
  ApiSpeciesGuideRepository(this.client);
  final ApiClient client;
  @override
  Future<SpeciesGuide> load(
    int speciesId, {
    GuideSection? section,
    CancelToken? cancelToken,
  }) async {
    if (speciesId <= 0) throw ArgumentError('A server species ID is required.');
    final result = await client.request<SpeciesGuide>(
      '/api/v1/species/$speciesId/guide',
      queryParameters: section == null
          ? null
          : {'section': section.name.toUpperCase()},
      cancelToken: cancelToken,
      decodeData: SpeciesGuide.fromJson,
    );
    final guide = result.data;
    if (guide == null || guide.speciesId != speciesId) {
      throw const ApiException(ApiFailureKind.invalidResponse);
    }
    return guide;
  }
}
