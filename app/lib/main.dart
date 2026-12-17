import 'package:flutter/material.dart';
import 'screens.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const OrbitApp());
}

class OrbitApp extends StatefulWidget {
  const OrbitApp({super.key});
  @override
  State<OrbitApp> createState() => _OrbitAppState();
}

class _OrbitAppState extends State<OrbitApp> {
  ThemeMode mode = ThemeMode.dark;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'ORBIT',
    debugShowCheckedModeBanner: false,
    themeMode: mode,
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff6258f5), brightness: Brightness.light), useMaterial3: true, scaffoldBackgroundColor: const Color(0xfff6f6fb)),
    darkTheme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff7567ff), brightness: Brightness.dark, surface: const Color(0xff1b1c28)), scaffoldBackgroundColor: const Color(0xff11111a), cardTheme: const CardThemeData(color: Color(0xff1b1c28), elevation: 0, margin: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(18)), side: BorderSide(color: Color(0xff30313f)))), appBarTheme: const AppBarTheme(backgroundColor: Color(0xff11111a), elevation: 0), useMaterial3: true),
    home: HomeScreen(onTheme: toggle),
  );

  void toggle() => setState(() => mode = mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
}
