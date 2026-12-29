import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/home_screen.dart';
import 'theme.dart';

void main() {
  runApp(const FeirouzApp());
}

class FeirouzApp extends StatelessWidget {
  const FeirouzApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'فيروز إسلامية',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: feirouzTheme,
      home: const HomeScreen(),
    );
  }
}
