import 'package:flutter/material.dart';

import 'presentation/expenses/expenses_route.dart';

class MasroofApp extends StatelessWidget {
  const MasroofApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Masroof',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      home: const ExpensesRoute(),
    );
  }
}
