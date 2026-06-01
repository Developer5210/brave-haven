import 'package:app/app/routes/app_router.dart';
import 'package:flutter/material.dart';

import 'app_lifecycle_manager.dart';
import 'routes/route_names.dart';
import 'themes/app_theme.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Brave Haven',
      scaffoldMessengerKey: GlobalKey<ScaffoldMessengerState>(),
      theme: AppTheme.getTheme(context),
      routerConfig: AppRouter.router,
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return SecureAppLifecycleManager(
          key: lifecycleManagerKey,
          clearStackOnBackground: true,
          autoLockDuration: const Duration(minutes: 5),
          onAppPaused: () {
            debugPrint('🔒 Clearing navigation stack - returning to notes');
            AppRouter.router.go(MyRouteNames.notes);
          },
          onAppResumed: () {
            debugPrint('🔓 App resumed');
          },
          // Add security overlay - this will be shown in the app switcher
          securityOverlay: Container(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 80,
                    color: Theme.of(context).primaryColor,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Notes',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your notes are secure',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
