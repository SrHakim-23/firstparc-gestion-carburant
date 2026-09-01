import 'package:flutter/material.dart';

import 'package:First_Parc_Web/src/app/router.dart';
import 'package:First_Parc_Web/src/core/theme/app_theme.dart';

class FirstParcApp extends StatelessWidget {
  const FirstParcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FirstParc',
      theme: AppTheme.light,
      initialRoute: AppRouter.initialRoute,
      routes: AppRouter.routes,
    );
  }
}

