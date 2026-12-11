import 'package:flutter/widgets.dart';
import 'package:dio/dio.dart';
import '../../features/guide/data/species_guide_repository.dart';

import '../../features/pets/data/species_repository.dart';
import '../../features/pets/data/animal_repository.dart';
import '../../features/pets/data/animal_update_request.dart';
import '../../features/pets/data/animal_home_dto.dart';
import '../../features/pets/data/animal_cooling_dto.dart';
import '../../features/pets/domain/animal_home_selection.dart';
import '../../features/pets/domain/species.dart';
import '../../features/pets/domain/animal_summary.dart';
import '../../features/pets/domain/animal_detail.dart';
import '../../features/pets/presentation/animal_list_controller.dart';
import 'api_client.dart';
import 'api_configuration.dart';
import '../../features/habitat/data/enclosure_repository.dart';
import '../../features/habitat/presentation/enclosure_list_controller.dart';

/// App-owned dependencies. Construction never sends a request.
class AppApiDependencies {
  AppApiDependencies({required ApiConfiguration configuration}) {
    _client = ApiClient(configuration: configuration);
    enclosureRepository = ApiEnclosureRepository(
      _client!,
      isAuthenticated: () => false,
    );
    speciesRepository = ApiSpeciesRepository(_client!);
    guideRepository = ApiSpeciesGuideRepository(_client!);
    animalRepository = ApiAnimalRepository(
      _client!,
      isAuthenticated: () => false,
    );
  }

  AppApiDependencies.fromEnvironment() {
    try {
      _client = ApiClient(configuration: ApiConfiguration.fromEnvironment());
      enclosureRepository = ApiEnclosureRepository(
        _client!,
        isAuthenticated: () => false,
      );
      speciesRepository = ApiSpeciesRepository(_client!);
      guideRepository = ApiSpeciesGuideRepository(_client!);
      animalRepository = ApiAnimalRepository(
        _client!,
        isAuthenticated: () => false,
      );
    } on ArgumentError {
      speciesRepository = const _UnconfiguredSpeciesRepository();
      animalRepository = const _UnconfiguredAnimalRepository();
    }
  }

  ApiClient? _client;
  late final SpeciesRepository speciesRepository;
  SpeciesGuideRepository? guideRepository;
  // Remains closed until an approved real login/session client is composed.
  AnimalRepository? animalRepository;
  EnclosureRepository? enclosureRepository;
  late final animalListController = AnimalListController(animalRepository!);
  late final EnclosureListController? enclosureListController =
      enclosureRepository == null
      ? null
      : EnclosureListController(enclosureRepository!, animalListController);

  void dispose() {
    enclosureListController?.dispose();
    animalListController.dispose();
    _client?.close(force: true);
  }
}

class AppApiScope extends InheritedWidget {
  const AppApiScope({
    required this.speciesRepository,
    this.guideRepository,
    this.animalRepository,
    this.animalListController,
    this.enclosureListController,
    required super.child,
    super.key,
  });

  final SpeciesRepository speciesRepository;
  final SpeciesGuideRepository? guideRepository;
  final AnimalRepository? animalRepository;
  final AnimalListController? animalListController;
  final EnclosureListController? enclosureListController;
  static EnclosureListController? enclosuresOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<AppApiScope>()
      ?.enclosureListController;
  static AnimalListController? animalListOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<AppApiScope>()
      ?.animalListController;
  static AnimalRepository? animalsOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<AppApiScope>()
      ?.animalRepository;
  static SpeciesGuideRepository? guideOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<AppApiScope>()
      ?.guideRepository;

  static SpeciesRepository? speciesOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<AppApiScope>()
      ?.speciesRepository;

  @override
  bool updateShouldNotify(AppApiScope oldWidget) =>
      speciesRepository != oldWidget.speciesRepository ||
      guideRepository != oldWidget.guideRepository ||
      animalRepository != oldWidget.animalRepository ||
      enclosureListController != oldWidget.enclosureListController ||
      animalListController != oldWidget.animalListController;
}

class _UnconfiguredSpeciesRepository implements SpeciesRepository {
  const _UnconfiguredSpeciesRepository();

  @override
  Future<List<Species>> load({CancelToken? cancelToken}) async {
    throw StateError('Approved API environment is not configured.');
  }
}

class _UnconfiguredAnimalRepository implements AnimalRepository {
  @override
  bool get canChangeCooling => false;
  @override
  Future<AnimalCooling?> changeCooling(
    int animalId,
    AnimalCoolingRequest request, {
    CancelToken? cancelToken,
  }) async => throw const AnimalAuthenticationRequired();
  const _UnconfiguredAnimalRepository();
  @override
  bool get canCreate => false;
  @override
  bool get canRead => false;
  @override
  bool get canUpdate => false;
  @override
  bool get canDelete => false;
  @override
  bool get canChangeHome => false;
  @override
  Future<AnimalHomeSelection> changeHome(
    int id,
    AnimalHomeRequest request, {
    CancelToken? cancelToken,
  }) async => throw const AnimalAuthenticationRequired();
  @override
  Future<void> delete(int animalId, {CancelToken? cancelToken}) async =>
      throw const AnimalAuthenticationRequired();
  @override
  Future<AnimalDetail> update(
    int animalId,
    AnimalUpdateRequest request, {
    CancelToken? cancelToken,
  }) async => throw const AnimalAuthenticationRequired();
  @override
  Future<AnimalDetail> detail(int animalId, {CancelToken? cancelToken}) async =>
      throw const AnimalAuthenticationRequired();
  @override
  Future<List<AnimalSummary>> load({CancelToken? cancelToken}) async =>
      throw const AnimalAuthenticationRequired();
  @override
  Future<AnimalCreateResponse> create(
    AnimalCreateRequest request, {
    CancelToken? cancelToken,
  }) async {
    throw const AnimalAuthenticationRequired();
  }
}
