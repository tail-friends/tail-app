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
import '../../features/records/data/log_repository.dart';
import '../auth/auth_runtime.dart';
import '../auth/token_store.dart';
import '../../features/auth/data/oauth_gateway.dart';
import '../../features/auth/presentation/auth_controller.dart';

/// App-owned dependencies. Construction never sends a request.
class AppApiDependencies {
  AppApiDependencies({
    required ApiConfiguration configuration,
    TokenStore? tokenStore,
    OAuthGateway? oauthGateway,
    HttpClientAdapter? publicAdapter,
    HttpClientAdapter? authenticatedAdapter,
  }) {
    _configure(
      configuration,
      tokenStore: tokenStore,
      oauthGateway: oauthGateway,
      publicAdapter: publicAdapter,
      authenticatedAdapter: authenticatedAdapter,
    );
  }

  AppApiDependencies.fromEnvironment() {
    try {
      _configure(ApiConfiguration.fromEnvironment());
    } on ArgumentError {
      speciesRepository = const _UnconfiguredSpeciesRepository();
      animalRepository = const _UnconfiguredAnimalRepository();
    }
  }

  void _configure(
    ApiConfiguration configuration, {
    TokenStore? tokenStore,
    OAuthGateway? oauthGateway,
    HttpClientAdapter? publicAdapter,
    HttpClientAdapter? authenticatedAdapter,
  }) {
    _client = ApiClient(configuration: configuration, adapter: publicAdapter);
    auth = AuthController(
      AuthRuntime(
        configuration: configuration,
        publicClient: _client!,
        store: tokenStore,
        adapter: authenticatedAdapter,
      ),
      oauthGateway ?? AndroidOAuthGateway(),
    );
    speciesRepository = ApiSpeciesRepository(_client!);
    guideRepository = ApiSpeciesGuideRepository(_client!);
    animalRepository = ApiAnimalRepository(
      auth!.runtime.authenticatedClient,
      isAuthenticated: () => auth!.canUseApis,
    );
    enclosureRepository = ApiEnclosureRepository(
      auth!.runtime.authenticatedClient,
      isAuthenticated: () => auth!.canUseApis,
    );
    logRepository = ApiLogRepository(
      auth!.runtime.authenticatedClient,
      isAuthenticated: () => auth!.canUseApis,
      sessionIdentity: () => auth!.sessionIdentity,
    );
    auth!.addListener(_sessionChanged);
  }

  ApiClient? _client;
  AuthController? auth;
  void _sessionChanged() {
    animalListController.setSession(
      auth?.canUseApis == true ? auth!.sessionIdentity : null,
    );
  }

  late final SpeciesRepository speciesRepository;
  SpeciesGuideRepository? guideRepository;
  // Capabilities open only after profile and required consents are verified.
  AnimalRepository? animalRepository;
  EnclosureRepository? enclosureRepository;
  LogRepository? logRepository;
  late final animalListController = AnimalListController(animalRepository!);
  late final EnclosureListController? enclosureListController =
      enclosureRepository == null
      ? null
      : EnclosureListController(enclosureRepository!, animalListController);

  void dispose() {
    enclosureListController?.dispose();
    auth?.removeListener(_sessionChanged);
    auth?.dispose();
    auth?.runtime.dispose();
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
    this.logRepository,
    this.auth,
    required super.child,
    super.key,
  });

  final SpeciesRepository speciesRepository;
  final SpeciesGuideRepository? guideRepository;
  final AnimalRepository? animalRepository;
  final AnimalListController? animalListController;
  final EnclosureListController? enclosureListController;
  final LogRepository? logRepository;
  static EnclosureListController? enclosuresOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<AppApiScope>()
      ?.enclosureListController;
  final AuthController? auth;
  static AuthController? authOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppApiScope>()?.auth;
  static AnimalListController? animalListOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<AppApiScope>()
      ?.animalListController;
  static AnimalRepository? animalsOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<AppApiScope>()
      ?.animalRepository;

  static LogRepository? logsOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppApiScope>()?.logRepository;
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
      logRepository != oldWidget.logRepository ||
      auth != oldWidget.auth ||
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
