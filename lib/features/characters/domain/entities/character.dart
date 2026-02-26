import 'package:equatable/equatable.dart';

/// Domain entity representing a Star Wars character.
/// This is a pure Dart class — no dependencies on frameworks or packages.
class Character extends Equatable {
  final int id;
  final String name;
  final String height;
  final String mass;
  final String hairColor;
  final String skinColor;
  final String eyeColor;
  final String birthYear;
  final String gender;
  final String homeworld;
  final List<String> films;
  final List<String> vehicles;
  final List<String> starships;
  final String url;

  const Character({
    required this.id,
    required this.name,
    required this.height,
    required this.mass,
    required this.hairColor,
    required this.skinColor,
    required this.eyeColor,
    required this.birthYear,
    required this.gender,
    required this.homeworld,
    required this.films,
    required this.vehicles,
    required this.starships,
    required this.url,
  });

  @override
  List<Object?> get props => [id, name, url];

  @override
  String toString() => 'Character(id: $id, name: $name)';
}
