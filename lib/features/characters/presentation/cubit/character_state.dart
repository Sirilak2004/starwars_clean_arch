import 'package:equatable/equatable.dart';

import '../../domain/entities/character.dart';

/// All possible states for the Character feature.
abstract class CharacterState extends Equatable {
  const CharacterState();

  @override
  List<Object?> get props => [];
}

/// Initial state — nothing loaded yet.
class CharacterInitial extends CharacterState {
  const CharacterInitial();
}

/// Loading state — data is being fetched.
class CharacterLoading extends CharacterState {
  const CharacterLoading();
}

/// Character list loaded successfully.
class CharacterListLoaded extends CharacterState {
  final List<Character> characters;
  final bool hasReachedMax;
  final int currentPage;

  const CharacterListLoaded({
    required this.characters,
    this.hasReachedMax = false,
    this.currentPage = 1,
  });

  @override
  List<Object?> get props => [characters, hasReachedMax, currentPage];

  CharacterListLoaded copyWith({
    List<Character>? characters,
    bool? hasReachedMax,
    int? currentPage,
  }) {
    return CharacterListLoaded(
      characters: characters ?? this.characters,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      currentPage: currentPage ?? this.currentPage,
    );
  }
}

/// Single character detail loaded.
class CharacterDetailLoaded extends CharacterState {
  final Character character;
  final bool isFavorite;

  const CharacterDetailLoaded({
    required this.character,
    this.isFavorite = false,
  });

  @override
  List<Object?> get props => [character, isFavorite];
}

/// Search results loaded.
class CharacterSearchLoaded extends CharacterState {
  final List<Character> results;
  final String query;

  const CharacterSearchLoaded({
    required this.results,
    required this.query,
  });

  @override
  List<Object?> get props => [results, query];
}

/// Favorites list loaded.
class CharacterFavoritesLoaded extends CharacterState {
  final List<Character> favorites;

  const CharacterFavoritesLoaded({required this.favorites});

  @override
  List<Object?> get props => [favorites];
}

/// Error state.
class CharacterError extends CharacterState {
  final String message;

  const CharacterError({required this.message});

  @override
  List<Object?> get props => [message];
}
