import '../../domain/entities/character.dart';

/// Data model for Star Wars character.
/// Extends the domain entity with JSON serialization capabilities.
class CharacterModel extends Character {
  const CharacterModel({
    required super.id,
    required super.name,
    required super.height,
    required super.mass,
    required super.hairColor,
    required super.skinColor,
    required super.eyeColor,
    required super.birthYear,
    required super.gender,
    required super.homeworld,
    required super.films,
    required super.vehicles,
    required super.starships,
    required super.url,
  });

  /// Parse ID from SWAPI URL: "https://swapi.dev/api/people/1/" → 1
  static int _extractId(String url) {
    final uri = Uri.parse(url);
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    return int.tryParse(segments.last) ?? 0;
  }

  /// Create from SWAPI JSON response (works for both swapi.dev and swapi.info).
  factory CharacterModel.fromJson(Map<String, dynamic> json) {
    final url = json['url'] as String? ?? '';
    return CharacterModel(
      id: json['id'] as int? ?? _extractId(url),
      name: json['name'] as String? ?? 'Unknown',
      height: json['height'] as String? ?? 'unknown',
      mass: json['mass'] as String? ?? 'unknown',
      hairColor: json['hair_color'] as String? ?? 'unknown',
      skinColor: json['skin_color'] as String? ?? 'unknown',
      eyeColor: json['eye_color'] as String? ?? 'unknown',
      birthYear: json['birth_year'] as String? ?? 'unknown',
      gender: json['gender'] as String? ?? 'unknown',
      homeworld: json['homeworld'] as String? ?? '',
      films: _parseStringList(json['films']),
      vehicles: _parseStringList(json['vehicles']),
      starships: _parseStringList(json['starships']),
      url: url,
    );
  }

  /// Convert to JSON map for local caching.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'height': height,
      'mass': mass,
      'hair_color': hairColor,
      'skin_color': skinColor,
      'eye_color': eyeColor,
      'birth_year': birthYear,
      'gender': gender,
      'homeworld': homeworld,
      'films': films,
      'vehicles': vehicles,
      'starships': starships,
      'url': url,
    };
  }

  /// Create from locally cached JSON (same format as toJson).
  factory CharacterModel.fromCacheJson(Map<String, dynamic> json) {
    return CharacterModel(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? 'Unknown',
      height: json['height'] as String? ?? 'unknown',
      mass: json['mass'] as String? ?? 'unknown',
      hairColor: json['hair_color'] as String? ?? 'unknown',
      skinColor: json['skin_color'] as String? ?? 'unknown',
      eyeColor: json['eye_color'] as String? ?? 'unknown',
      birthYear: json['birth_year'] as String? ?? 'unknown',
      gender: json['gender'] as String? ?? 'unknown',
      homeworld: json['homeworld'] as String? ?? '',
      films: _parseStringList(json['films']),
      vehicles: _parseStringList(json['vehicles']),
      starships: _parseStringList(json['starships']),
      url: json['url'] as String? ?? '',
    );
  }

  static List<String> _parseStringList(dynamic value) {
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    return [];
  }

  /// Convert domain entity to model (for caching purposes).
  factory CharacterModel.fromEntity(Character character) {
    return CharacterModel(
      id: character.id,
      name: character.name,
      height: character.height,
      mass: character.mass,
      hairColor: character.hairColor,
      skinColor: character.skinColor,
      eyeColor: character.eyeColor,
      birthYear: character.birthYear,
      gender: character.gender,
      homeworld: character.homeworld,
      films: character.films,
      vehicles: character.vehicles,
      starships: character.starships,
      url: character.url,
    );
  }
}
