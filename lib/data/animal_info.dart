import 'dart:convert';
import 'package:flutter/services.dart';

class AnimalInfo {
  final String nombre;
  final String emoji;
  final String especie;
  final String habitat;
  final String dieta;
  final String esperanzaVida;
  final String nivelPeligro;
  final String descripcion;
  final List<String> cuidados;
  final List<String> curiosidades;

  const AnimalInfo({
    required this.nombre,
    required this.emoji,
    required this.especie,
    required this.habitat,
    required this.dieta,
    required this.esperanzaVida,
    required this.nivelPeligro,
    required this.descripcion,
    required this.cuidados,
    required this.curiosidades,
  });

  factory AnimalInfo.fromJson(Map<String, dynamic> json) {
    return AnimalInfo(
      nombre: json['nombre'] as String? ?? 'Animal',
      emoji: json['emoji'] as String? ?? '🐾',
      especie: json['especie'] as String? ?? 'Desconocida',
      habitat: json['habitat'] as String? ?? 'Desconocido',
      dieta: json['dieta'] as String? ?? 'Desconocida',
      esperanzaVida: json['esperanza_vida'] as String? ?? 'Desconocida',
      nivelPeligro: json['nivel_peligro'] as String? ?? 'No evaluado',
      descripcion: json['descripcion'] as String? ?? '',
      cuidados: (json['cuidados'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      curiosidades: (json['curiosidades'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }
}

class AnimalDataRepository {
  static Map<String, AnimalInfo>? _cache;

  static Future<Map<String, AnimalInfo>> loadAnimals() async {
    if (_cache != null) return _cache!;
    final String jsonString =
        await rootBundle.loadString('assets/data/animales.json');
    final Map<String, dynamic> decoded =
        jsonDecode(jsonString) as Map<String, dynamic>;
    _cache = decoded.map(
      (key, value) =>
          MapEntry(key, AnimalInfo.fromJson(value as Map<String, dynamic>)),
    );
    return _cache!;
  }

  static AnimalInfo? getAnimal(String key) => _cache?[key.toLowerCase()];
  static AnimalInfo getDefault() => _cache!['default']!;

  // Todos los animales excepto 'default', ordenados por nombre
  static List<AnimalInfo> getAllAnimals() {
    if (_cache == null) return [];
    return _cache!.entries
        .where((e) => e.key != 'default')
        .map((e) => e.value)
        .toList()
      ..sort((a, b) => a.nombre.compareTo(b.nombre));
  }
}