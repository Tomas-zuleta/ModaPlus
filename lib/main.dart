import 'package:flutter/material.dart';

import 'dart:async';

import 'package:flutter/services.dart';

import 'pages/auth_gate.dart';
import 'services/auth_session_controller.dart';
import 'services/backend_config.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'data/app_store.dart';
import 'services/app_preferences.dart';
import 'models/user_role.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppPreferences.instance.load();
  final initialization = Supabase.initialize(
    url: BackendConfig.url,
    publishableKey: BackendConfig.publishableKey,
  );
  final auth = AuthSessionController.instance;
  auth.attach(Supabase.instance.client);
  await initialization;
  auth.addListener(() {
    if (auth.phase == SessionPhase.signedOut ||
        auth.phase == SessionPhase.recovery) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        appNavigatorKey.currentState?.popUntil((route) => route.isFirst);
      });
    }
  });
  runApp(const ModaPlusApp());
  unawaited(auth.restore());
}

class ModaPlusApp extends StatelessWidget {
  const ModaPlusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        AppPreferences.instance,
        AppStore.instance,
      ]),
      builder: (context, _) {
        final isClient = AppStore.instance.session?.role == UserRole.client;
        return MaterialApp(
          title: 'Moda Plus',
          navigatorKey: appNavigatorKey,
          debugShowCheckedModeBanner: false,
          themeMode: ThemeMode.light,
          theme: isClient ? clientTheme() : modaPlusTheme(),
          builder: (context, child) {
            final reduceMotion = !AppPreferences.instance.animations;
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: const SystemUiOverlayStyle(
                statusBarColor: Colors.white,
                statusBarIconBrightness: Brightness.dark,
                statusBarBrightness: Brightness.light,
                systemNavigationBarColor: Colors.white,
                systemNavigationBarIconBrightness: Brightness.dark,
              ),
              child: MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(disableAnimations: reduceMotion),
                child: child ?? const SizedBox.shrink(),
              ),
            );
          },
          home: const AuthGate(),
        );
      },
    );
  }
}
