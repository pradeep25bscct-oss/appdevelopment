import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/supabase_config.dart';
import 'providers/vault_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.publishableKey,
    );
    SupabaseConfig.isInitialized = true;
  } catch (_) {
    // Allow app to launch cleanly in offline / guest mode if Supabase cannot initialize.
    SupabaseConfig.isInitialized = false;
  }

  final controller = VaultController();
  await controller.load();
  runApp(AntenatalVaultApp(controller: controller));
}
