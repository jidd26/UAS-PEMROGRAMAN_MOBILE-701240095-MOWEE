import 'package:flutter/material.dart';
import 'theme/app_theme.dart';

void main() => runApp(const MoweeApp());

class MoweeApp extends StatelessWidget {
  const MoweeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mowee',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: const Scaffold(body: Center(child: Text('Mowee'))),
    );
  }
}