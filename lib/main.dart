import 'package:flutter/material.dart';
import 'pages/home_list_page.dart';

void main() {
  runApp(const PesonaApp());
}

class PesonaApp extends StatelessWidget {
  const PesonaApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryPlum = Color(0xFF2D142C);
    const accentRose = Color(0xFFE15B64);
    const softCream = Color(0xFFFAF6F5);

    return MaterialApp(
      title: 'Pesona — Beauty & Fragrance',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: softCream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: accentRose,
          primary: primaryPlum,
          secondary: accentRose,
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: primaryPlum,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),
      ),
      builder: (context, child) {
        return Container(
          color: const Color(0xFFEDE4E3),
          alignment: Alignment.center,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: child!,
            ),
          ),
        );
      },
      home: const HomeListPage(),
    );
  }
}
