import 'package:flutter/material.dart';

import 'screens/splash_screen.dart';

void main() {

  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    const TodoApp(),
  );
}

class TodoApp extends StatelessWidget {

  const TodoApp({
    super.key,
  });

  @override
  Widget build(BuildContext context) {

    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: "Todo App",

      theme: ThemeData(
        useMaterial3: true,

        colorSchemeSeed:
        Colors.indigo,

        inputDecorationTheme:
        const InputDecorationTheme(
          filled: true,
        ),
      ),

      home:
      const SplashScreen(),
    );
  }
}