import 'package:flutter/widgets.dart';
import 'package:dio/dio.dart';
import '../../features/guide/data/species_guide_repository.dart';

import '../../features/pets/data/species_repository.dart';
import '../../features/pets/domain/species.dart';
import 'api_client.dart';
import 'api_configuration.dart';

/// App-owned dependencies. Construction never sends a request.
class AppApiDependencies {
  AppApiDependencies({required ApiConfiguration configuration}) {
    _client = ApiClient(configuration: configuration);
    speciesRepository = ApiSpeciesRepository(_client!);
    guideRepository = ApiSpeciesGuideRepository(_client!);
  }

  AppApiDependencies.fromEnvironment() {
    try {
      _client = ApiClient(configuration: ApiConfiguration.fromEnvironment());
      speciesRepository = ApiSpeciesRepository(_client!);
      guideRepository = ApiSpeciesGuideRepository(_client!);
    } on ArgumentError {
      speciesRepository = const _UnconfiguredSpeciesRepository();
    }
  }

  ApiClient? _client;
  late final SpeciesRepository speciesRepository;
  SpeciesGuideRepository? guideRepository;

  void dispose() => _client?.close(force: true);
}

class AppApiScope extends InheritedWidget {
  const AppApiScope({
    required this.speciesRepository,
    this.guideRepository,
    required super.child,
    super.key,
  });

  final SpeciesRepository speciesRepository;
  final SpeciesGuideRepository? guideRepository;
  static SpeciesGuideRepository? guideOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<AppApiScope>()
      ?.guideRepository;

  static SpeciesRepository? speciesOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<AppApiScope>()
      ?.speciesRepository;

  @override
  bool updateShouldNotify(AppApiScope oldWidget) =>
      speciesRepository != oldWidget.speciesRepository ||
      guideRepository != oldWidget.guideRepository;
}

class _UnconfiguredSpeciesRepository implements SpeciesRepository {
  const _UnconfiguredSpeciesRepository();

  @override
  Future<List<Species>> load({CancelToken? cancelToken}) async {
    throw StateError('Approved API environment is not configured.');
  }
}
