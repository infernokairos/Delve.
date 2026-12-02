import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firebase_options.dart';
import 'screens/home_screen.dart';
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

    return MaterialApp(
      title: 'delve.',
      debugShowCheckedModeBanner: false,
      theme: themeState.themeData,
      home: const HomeScreen(),
    );
  }
}
