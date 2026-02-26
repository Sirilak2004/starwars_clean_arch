import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/character.dart';
import '../repositories/character_repository.dart';

/// Use case: Fetch detail of a single Star Wars character by ID.
class GetCharacterDetail extends UseCase<Character, GetCharacterDetailParams> {
  final CharacterRepository repository;

  GetCharacterDetail(this.repository);

  @override
  Future<Either<Failure, Character>> call(GetCharacterDetailParams params) {
    return repository.getCharacterDetail(params.id);
  }
}

class GetCharacterDetailParams extends Equatable {
  final int id;

  const GetCharacterDetailParams({required this.id});

  @override
  List<Object?> get props => [id];
}
