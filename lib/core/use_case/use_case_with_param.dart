import 'package:dartz/dartz.dart';

import '../failure/failures.dart';

abstract class UseCaseWithParam<T, Params> {
  Future<Either<Failure, T>> call(Params params);
}
