import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/character.dart';
import '../../domain/usecases/get_character_detail.dart';
import '../../domain/usecases/get_characters.dart';
import '../../domain/usecases/get_favorites.dart';
import '../../domain/usecases/search_characters.dart';
import '../../domain/usecases/toggle_favorite.dart';
import 'character_state.dart';

/// Cubit that manages all character-related state.
///
/// Uses use cases from the domain layer — no direct dependency
/// on data sources, repositories, or network logic.
class CharacterCubit extends Cubit<CharacterState> {
  final GetCharacters getCharacters;
  final GetCharacterDetail getCharacterDetail;
  final SearchCharacters searchCharacters;
  final ToggleFavorite toggleFavorite;
  final GetFavorites getFavorites;

  CharacterCubit({
    required this.getCharacters,
    required this.getCharacterDetail,
    required this.searchCharacters,
    required this.toggleFavorite,
    required this.getFavorites,
  }) : super(const CharacterInitial());

  /// Fetch the first page of characters.
  Future<void> fetchCharacters() async {
    emit(const CharacterLoading());

    final result = await getCharacters(const GetCharactersParams(page: 1));

    result.fold(
      (failure) => emit(CharacterError(message: failure.message)),
      (characters) => emit(CharacterListLoaded(
        characters: characters,
        currentPage: 1,
        hasReachedMax: characters.length < 10,
      )),
    );
  }

  /// Load more characters (pagination).
  Future<void> loadMoreCharacters() async {
    final currentState = state;
    if (currentState is! CharacterListLoaded || currentState.hasReachedMax) {
      return;
    }

    final nextPage = currentState.currentPage + 1;
    final result = await getCharacters(GetCharactersParams(page: nextPage));

    result.fold(
      (failure) => emit(currentState.copyWith(hasReachedMax: true)),
      (newCharacters) {
        if (newCharacters.isEmpty) {
          emit(currentState.copyWith(hasReachedMax: true));
        } else {
          emit(currentState.copyWith(
            characters: [...currentState.characters, ...newCharacters],
            currentPage: nextPage,
            hasReachedMax: newCharacters.length < 10,
          ));
        }
      },
    );
  }

  /// Fetch detail of a single character.
  Future<void> fetchCharacterDetail(int id) async {
    emit(const CharacterLoading());

    final result = await getCharacterDetail(GetCharacterDetailParams(id: id));

    result.fold(
      (failure) => emit(CharacterError(message: failure.message)),
      (character) async {
        // Also check if it's a favorite
        final favResult = await getFavorites.repository.isFavorite(id);
        final isFav = favResult.fold((_) => false, (value) => value);
        emit(CharacterDetailLoaded(character: character, isFavorite: isFav));
      },
    );
  }

  /// Search characters by query.
  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      await fetchCharacters();
      return;
    }

    emit(const CharacterLoading());

    final result = await searchCharacters(SearchCharactersParams(query: query));

    result.fold(
      (failure) => emit(CharacterError(message: failure.message)),
      (results) => emit(CharacterSearchLoaded(results: results, query: query)),
    );
  }

  /// Toggle favorite status for a character.
  Future<void> toggleFav(Character character) async {
    final result = await toggleFavorite(ToggleFavoriteParams(character: character));

    result.fold(
      (failure) => null, // Silently fail
      (isNowFavorite) {
        final currentState = state;
        if (currentState is CharacterDetailLoaded) {
          emit(CharacterDetailLoaded(
            character: currentState.character,
            isFavorite: isNowFavorite,
          ));
        }
      },
    );
  }

  /// Fetch all favorite characters.
  Future<void> fetchFavorites() async {
    emit(const CharacterLoading());

    final result = await getFavorites(const NoParams());

    result.fold(
      (failure) => emit(CharacterError(message: failure.message)),
      (favorites) => emit(CharacterFavoritesLoaded(favorites: favorites)),
    );
  }
}
