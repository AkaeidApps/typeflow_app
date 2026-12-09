import 'package:flutter/material.dart';

import '../features/home/presentation/home_shell.dart';
import 'theme/typeflow_theme.dart';

class TypeflowApp extends StatefulWidget {
  const TypeflowApp({super.key});

  @override
  State<TypeflowApp> createState() => _TypeflowAppState();
}

class _TypeflowAppState extends State<TypeflowApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() => setState(() {
        _themeMode = _themeMode == ThemeMode.light
            ? ThemeMode.dark
            : ThemeMode.light;
      });

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'TypeFlow — Typing Speed Test',
        debugShowCheckedModeBanner: false,
        theme: TypeflowTheme.light(),
        darkTheme: TypeflowTheme.dark(),
        themeMode: _themeMode,
        home: TypingHomePage(onToggleTheme: _toggleTheme),
      );
}
