import 'package:dartz/dartz.dart';

import '../failure/failures.dart';

abstract class UseCase<T> {
  Future<Either<Failure, T>> call();
}
