import 'package:flutter/material.dart';
import 'pet_delete_screen.dart';

/// Reuses the merged 05-2 form shell; editing stays in local Debug state.
class PetInfoEditScreen extends StatelessWidget {
  const PetInfoEditScreen.preview({super.key});
  @override
  Widget build(BuildContext context) => const PetDeleteScreen.infoEditPreview();
}
