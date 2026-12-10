import 'package:flutter/material.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/network/app_api_scope.dart';
import 'animal_list_controller.dart';
import 'animal_list_consumer.dart';
import 'pet_list_empty_screen.dart';
import 'pet_list_loading_screen.dart';
import 'pet_list_error_screen.dart';
import 'pet_list_overview_screen.dart';
import 'animal_detail_screen.dart';

final _openingLists = Expando<bool>();
Future<void> openAnimalListScreen(
  BuildContext context, {
  bool selectionOnly = true,
}) async {
  final navigator = Navigator.of(context);
  if (_openingLists[navigator] == true) return;
  _openingLists[navigator] = true;
  try {
    await navigator.push<int>(
      MaterialPageRoute(
        builder: (_) => AnimalListScreen(selectionOnly: selectionOnly),
      ),
    );
  } finally {
    _openingLists[navigator] = false;
  }
}

class AnimalListScreen extends StatelessWidget {
  const AnimalListScreen({this.selectionOnly = false, super.key});
  final bool selectionOnly;
  @override
  Widget build(BuildContext context) {
    final controller = AppApiScope.animalListOf(context);
    if (controller == null) {
      return const PetListLoadingScreen.service(
        content: AnimalListAccessNotice(),
      );
    }
    return AnimalListConsumer(
      controller: controller,
      builder: (context, state) {
        return switch (state.phase) {
          AnimalListPhase.signedOut => const PetListLoadingScreen.service(
            content: AnimalListAccessNotice(),
          ),
          AnimalListPhase.idle ||
          AnimalListPhase.loading => const PetListLoadingScreen.service(),
          AnimalListPhase.error => PetListLoadingScreen.service(
            content: PetListErrorContent(onRetry: () => state.load()),
          ),
          AnimalListPhase.ready =>
            state.animals.isEmpty
                ? const PetListEmptyScreen.service()
                : PetListOverviewScreen.service(
                    animals: state.animals,
                    selectedId: state.selectedId,
                    onSelect: (id) {
                      state.select(id);
                      if (!selectionOnly) {
                        openAnimalDetailScreen(context, id);
                      } else if (Navigator.of(context).canPop()) {
                        Navigator.of(context).pop(id);
                      }
                    },
                  ),
        };
      },
    );
  }
}

class AnimalListAccessNotice extends StatelessWidget {
  const AnimalListAccessNotice({super.key});
  @override
  Widget build(BuildContext context) => const AppCard(
    child: Text(
      '내 개체 목록은 로그인 연결 후 확인할 수 있습니다.',
      key: ValueKey('animal_list_auth_required'),
    ),
  );
}
