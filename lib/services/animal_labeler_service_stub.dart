import 'package:animal_ar/data/animal_info.dart';

/// Implementación stub para plataformas donde ML Kit no está disponible (web, etc.).
class AnimalLabelerService {
  static bool get isSupported => false;

  Future<AnimalInfo?> identifyFromPath(String path) async => null;

  void dispose() {}
}
