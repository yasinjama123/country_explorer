import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/details_screen.dart'; // ✅ Added import for details page

void main() {
  runApp(const CountryExplorerApp());
}

class CountryExplorerApp extends StatelessWidget {
  const CountryExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Country Explorer',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
      routes: {
        '/detail': (context) => const DetailsScreen(), // ✅ Added route
      },
    );
  }
}
