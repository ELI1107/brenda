import 'package:flutter/material.dart';
import 'package:animal_ar/app_theme.dart';
import 'package:animal_ar/data/animal_info.dart';
import 'package:animal_ar/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AnimalDataRepository.loadAnimals();
  runApp(const AnimalArApp());
}

class AnimalArApp extends StatelessWidget {
  const AnimalArApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Identificador de Animales',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system, // sigue el modo del dispositivo
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}