import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'core/design_system/design_system.dart';
import 'core/design_system/font_license.dart';
import 'core/network/app_api_scope.dart';
import 'features/auth/presentation/privacy_consent_sheet.dart';
import 'features/auth/presentation/terms_preview_screen.dart';
import 'features/design_system_preview/design_system_preview_screen.dart';
import 'features/home/presentation/home_screen.dart';
import 'features/notifications/presentation/notification_screen.dart';
import 'features/pets/presentation/pet_registration_screen.dart';
import 'features/records/presentation/feeding_record_preview_screen.dart';
import 'features/guide/presentation/husbandry_guide_screen.dart';
import 'features/pets/presentation/animal_list_screen.dart';
import 'features/habitat/presentation/enclosure_list_screen.dart';
import 'features/auth/presentation/auth_gate.dart';

void main() {
  registerDesignSystemLicenses();
  runApp(const TailFriendsApp());
}

class TailFriendsApp extends StatefulWidget {
  const TailFriendsApp({super.key});

  @override
  State<TailFriendsApp> createState() => _TailFriendsAppState();
}

class _TailFriendsAppState extends State<TailFriendsApp> {
  late final AppApiDependencies _api = AppApiDependencies.fromEnvironment();

  @override
  void dispose() {
    _api.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppApiScope(
      speciesRepository: _api.speciesRepository,
      guideRepository: _api.guideRepository,
      animalRepository: _api.animalRepository,
      animalListController: _api.animalListController,
      enclosureListController: _api.enclosureListController,
      logRepository: _api.logRepository,
      auth: _api.auth,
      child: MaterialApp(
        title: 'Tail Friends',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.mist,
        home: const AuthGate(),
        routes: {
          '/animals': (_) => const AnimalListScreen(),
          '/enclosures': (_) => const EnclosureListScreen(),
          '/species-guide': (_) => const HusbandryGuideScreen.service(),
          if (kDebugMode)
            '/notifications-preview': (_) => const NotificationScreen.preview(),
          if (kDebugMode)
            '/feeding-record-preview': (_) =>
                const FeedingRecordPreviewScreen(),
          if (kDebugMode) '/terms-preview': (_) => const TermsPreviewScreen(),
          if (kDebugMode)
            '/consent-preview': (_) => const PrivacyConsentPreviewScreen(),
          if (kDebugMode)
            '/design-system-preview': (_) => const DesignSystemPreviewScreen(),
          if (kDebugMode)
            '/pet-registration-preview': (_) =>
                const PetRegistrationScreen.preview(),
          if (kDebugMode) '/home-preview': (_) => const HomeScreen.preview(),
        },
      ),
    );
  }
}
