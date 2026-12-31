import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'providers/vault_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = VaultController();
  await controller.load();
  runApp(AntenatalVaultApp(controller: controller));
}
