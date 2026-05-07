import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'constants.dart';
import 'screens/title_screen.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const ProviderScope(child: NisaApp()));
}

class NisaApp extends StatelessWidget {
  const NisaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '新NISA積立シミュレーター',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: const ColorScheme.dark(surface: AppColors.bg),
        scaffoldBackgroundColor: AppColors.bg,
        fontFamily: 'sans-serif',
      ),
      home: const _Root(),
    );
  }
}

class _Root extends StatefulWidget {
  const _Root();

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  bool _started = false;

  @override
  Widget build(BuildContext context) {
    if (!_started) {
      return TitleScreen(onStart: () => setState(() => _started = true));
    }
    return HomeScreen(onBack: () => setState(() => _started = false));
  }
}
