import 'dart:io';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:animal_ar/data/animal_info.dart';

const Map<String, String> _labelToAnimalKey = {
  // Domésticos comunes
  'cat': 'cat',
  'kitten': 'cat',
  'tabby': 'cat',
  'dog': 'dog',
  'puppy': 'dog',
  'dog breed': 'dog',
  'bird': 'bird',
  'parrot': 'parrot',
  'parakeet': 'parrot',
  'cockatoo': 'parrot',
  'macaw': 'parrot',
  'rabbit': 'rabbit',
  'bunny': 'rabbit',
  'hamster': 'hamster',
  'gerbil': 'hamster',
  'guinea pig': 'hamster',
  'fish': 'fish',
  'goldfish': 'fish',
  'aquarium fish': 'fish',
  // Granja
  'horse': 'horse',
  'pony': 'horse',
  'foal': 'horse',
  'cattle': 'cattle',
  'cow': 'cattle',
  'bull': 'cattle',
  'sheep': 'sheep',
  'lamb': 'sheep',
  // Reptiles
  'snake': 'snake',
  'serpent': 'snake',
  'turtle': 'turtle',
  'tortoise': 'turtle',
  'frog': 'frog',
  'toad': 'frog',
  'amphibian': 'frog',
  // Salvajes
  'bear': 'bear',
  'polar bear': 'bear',
  'grizzly': 'bear',
  'panda': 'panda',
  'giant panda': 'panda',
  'elephant': 'elephant',
  'wolf': 'wolf',
  'coyote': 'wolf',
  'fox': 'fox',
  'red fox': 'fox',
  'dolphin': 'dolphin',
  'porpoise': 'dolphin',
  'penguin': 'penguin',
  'lion': 'lion',
  'lioness': 'lion',
  'tiger': 'tiger',
  // Genéricos
  'mammal': 'default',
  'animal': 'default',
  'wildlife': 'default',
  'pet': 'default',
};

class AnimalLabelerService {
  static bool get isSupported => Platform.isAndroid || Platform.isIOS;

  ImageLabeler? _labeler;

  Future<void> _ensureLabeler() async {
    if (_labeler != null) return;
    // Umbral más bajo para capturar más candidatos y votar entre ellos
    final options = ImageLabelerOptions(confidenceThreshold: 0.35);
    _labeler = ImageLabeler(options: options);
  }

  Future<AnimalInfo?> identifyFromPath(String path) async {
    if (!isSupported) return null;
    await AnimalDataRepository.loadAnimals();

    final input = InputImage.fromFilePath(path);
    await _ensureLabeler();
    final labels = await _labeler!.processImage(input);
    await _labeler!.close();
    _labeler = null;

    // Sistema de votación: acumular puntos por clave de animal
    final Map<String, double> scores = {};

    for (final label in labels) {
      final text = label.label.toLowerCase();
      final confidence = label.confidence;

      for (final entry in _labelToAnimalKey.entries) {
        if (text.contains(entry.key)) {
          final key = entry.value;
          scores[key] = (scores[key] ?? 0) + confidence;
        }
      }
    }

    if (scores.isEmpty) return null;

    // Elegir la clave con mayor puntuación acumulada
    final bestKey = scores.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;

    if (bestKey == 'default') {
      return AnimalDataRepository.getDefault();
    }

    return AnimalDataRepository.getAnimal(bestKey) ??
        AnimalDataRepository.getDefault();
  }

  void dispose() {
    _labeler?.close();
    _labeler = null;
  }
}