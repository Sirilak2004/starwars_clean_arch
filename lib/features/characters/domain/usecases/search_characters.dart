import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/character.dart';
import '../repositories/character_repository.dart';

/// Use case: Search Star Wars characters by name query.
class SearchCharacters extends UseCase<List<Character>, SearchCharactersParams> {
  final CharacterRepository repository;

  SearchCharacters(this.repository);

  @override
  Future<Either<Failure, List<Character>>> call(SearchCharactersParams params) {
    return repository.searchCharacters(params.query);
  }
}

class SearchCharactersParams extends Equatable {
  final String query;

  const SearchCharactersParams({required this.query});

  @override
  List<Object?> get props => [query];
}
