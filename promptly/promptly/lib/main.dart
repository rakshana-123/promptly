import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/view_model.dart';
import 'features/detail.dart';
import 'features/home.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('user');
  final prefs = await SharedPreferences.getInstance();
  runApp(ProviderScope(overrides: [prefsProvider.overrideWithValue(prefs)], child: const PromptlyApp()));
}

final _router = GoRouter(routes: [
  GoRoute(path: '/', builder: (_, __) => const Splash()),
  GoRoute(path: '/home', builder: (_, __) => const Shell()),
  GoRoute(path: '/prompt/:id', builder: (_, s) => DetailScreen(s.pathParameters['id']!)),
]);

ThemeData _theme(Brightness b) {
  final dark = b == Brightness.dark;
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6366F1), brightness: b).copyWith(
      primary: const Color(0xFF6366F1), onPrimary: Colors.white, secondary: const Color(0xFF22C55E),
      surface: dark ? const Color(0xFF0F172A) : Colors.white,
      surfaceContainerLow: dark ? const Color(0xFF1E293B) : null),
    cardColor: dark ? const Color(0xFF1E293B) : null,
  );
}

class PromptlyApp extends ConsumerWidget {
  const PromptlyApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
        title: 'Promptly',
        debugShowCheckedModeBanner: false,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        themeMode: ref.watch(libraryProvider).theme,
        routerConfig: _router,
      );
}

class Splash extends StatefulWidget {
  const Splash({super.key});
  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) context.go('/home');
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Image.asset('assets/images/icon.png', width: 120),
            const SizedBox(height: 16),
            const Text('Promptly', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700)),
            const Text('Discover. Copy. Create.'),
          ]).animate().fadeIn(duration: 600.ms),
        ),
      );
}
