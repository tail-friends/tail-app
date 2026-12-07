import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'core/design_system/design_system.dart';
import 'core/design_system/font_license.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/habitat/presentation/item_purchase_screen.dart';
import 'main.dart' as app;

void main() {
  if (!kDebugMode) {
    app.main();
    return;
  }
  registerDesignSystemLicenses();
  runApp(
    MaterialApp(
      theme: AppTheme.mist,
      debugShowCheckedModeBanner: false,
      home: const ItemPurchaseScreenPreviewHost(),
    ),
  );
}

class ItemPurchaseScreenPreviewHost extends StatefulWidget {
  const ItemPurchaseScreenPreviewHost({super.key});
  @override
  State<ItemPurchaseScreenPreviewHost> createState() => _HostState();
}

class _HostState extends State<ItemPurchaseScreenPreviewHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && kDebugMode) showItemPurchaseScreenPreview(context);
    });
  }

  @override
  Widget build(BuildContext context) => const LoginScreen();
}
