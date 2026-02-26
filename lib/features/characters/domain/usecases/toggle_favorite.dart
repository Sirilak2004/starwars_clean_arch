import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/character.dart';
import '../repositories/character_repository.dart';

/// Use case: Toggle a character as favorite (add or remove).
class ToggleFavorite extends UseCase<bool, ToggleFavoriteParams> {
  final CharacterRepository repository;

  ToggleFavorite(this.repository);

  @override
  Future<Either<Failure, bool>> call(ToggleFavoriteParams params) {
    return repository.toggleFavorite(params.character);
  }
}

class ToggleFavoriteParams extends Equatable {
  final Character character;

  const ToggleFavoriteParams({required this.character});

  @override
  List<Object?> get props => [character];
}
