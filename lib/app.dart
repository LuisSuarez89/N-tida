import 'package:flutter/material.dart';

import 'core/app_config.dart';
import 'core/app_theme.dart';
import 'data/app_controller.dart';
import 'features/auth/auth_screen.dart';
import 'features/customer/customer_shell.dart';

class NitidaApp extends StatelessWidget {
  const NitidaApp({required this.controller, super.key});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.businessName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          if (controller.currentUser == null) {
            return AuthScreen(controller: controller);
          }
          return CustomerShell(controller: controller);
        },
      ),
    );
  }
}
