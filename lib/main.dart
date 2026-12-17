import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/storage/database_helper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.instance.init();
  runApp(const PhysioAssistantApp());
}
