import 'package:flutter/widgets.dart';

import 'app.dart';
import 'data/app_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = await AppController.create();
  runApp(NitidaApp(controller: controller));
}
