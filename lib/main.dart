import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '/page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(CurrencyConverterApp(prefs: prefs));
}

class CurrencyConverterApp extends StatelessWidget {
  final SharedPreferences prefs;

  const CurrencyConverterApp({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Конвертер валют',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: ConverterPage(prefs: prefs),
    );
  }
}