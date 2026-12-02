import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'themes/theme_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (_) {
    // Allow local offline fallback if Firebase init is unavailable in tests.
  }

  runApp(
    const ProviderScope(
      child: DelveApp(),
    ),
  );
}

class DelveApp extends ConsumerWidget {
  const DelveApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(themeProvider);
    final auth = ref.watch(authProvider);

    Widget entryScreen;
    if (auth.isInitializing) {
      entryScreen = const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    } else if (auth.canEnterApp) {
      entryScreen = const HomeScreen(key: ValueKey('home_shell'));
    } else {
      entryScreen = const LoginScreen(key: ValueKey('login_screen'));
    }

    return MaterialApp(
      title: 'delve.',
      debugShowCheckedModeBanner: false,
      theme: themeState.themeData,
      home: entryScreen,
    );
  }
}
