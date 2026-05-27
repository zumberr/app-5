import 'package:flutter/material.dart';

import 'vistas/inicio.dart';
import 'vistas/login.dart';

void main() {
  runApp(const MonedasApp());
}

class MonedasApp extends StatelessWidget {
  const MonedasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Monedas App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF166534)),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        useMaterial3: true,
      ),
      routes: {
        '/login': (context) => const Login(),
        '/inicio': (context) => const Inicio(),
      },
      initialRoute: '/login',
    );
  }
}
