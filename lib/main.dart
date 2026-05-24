import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/board_provider.dart';
import 'screens/board_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => BoardProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kanban',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF6366F1),
        cardTheme: const CardThemeData(color: Colors.white),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF1E293B),
        ),
      ),
      home: const BoardScreen(),
    );
  }
}
