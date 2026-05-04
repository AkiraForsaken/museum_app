import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';

import 'firebase_options.dart';
import 'providers/museum_providers.dart';
import 'routes/app_router.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Skip Firebase on Linux desktop — used as a fast UI vibe target only;
  // mobile (Android/iOS) and web targets get full Firebase auth.
  final isDesktopPreview =
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.linux ||
          defaultTargetPlatform == TargetPlatform.macOS);
  if (!isDesktopPreview) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  runApp(const ProviderScope(child: MuseumAppRoot()));
}

class MuseumAppRoot extends ConsumerStatefulWidget {
  const MuseumAppRoot({super.key});

  @override
  ConsumerState<MuseumAppRoot> createState() => _MuseumAppRootState();
}

class _MuseumAppRootState extends ConsumerState<MuseumAppRoot> {
  StreamSubscription<User?>? _authSubscription;

  @override
  void initState() {
    super.initState();
    _authSubscription = AuthService.authStateChanges.listen((_) {
      ref.invalidate(currentUserProvider);
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const MyApp();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Museum Companion',
      theme: AppTheme.light,
      routerConfig: router,
    );
  }
}
