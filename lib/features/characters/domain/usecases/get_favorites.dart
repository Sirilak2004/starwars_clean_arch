import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/character.dart';
import '../repositories/character_repository.dart';

/// Use case: Get all locally saved favorite characters.
class GetFavorites extends UseCase<List<Character>, NoParams> {
  final CharacterRepository repository;

  GetFavorites(this.repository);

  @override
  Future<Either<Failure, List<Character>>> call(NoParams params) {
    return repository.getFavorites();
  }
}
