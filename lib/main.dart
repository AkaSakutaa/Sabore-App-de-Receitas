import 'package:flutter/material.dart';

import 'pages/detalhes_page.dart';
import 'pages/principal_page.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Saborê',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.deepOrange,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFFF8F0),
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => const PrincipalPage(),
        '/detalhes': (_) => const DetalhesPage(),
      },
    );
  }
}