import 'package:equatable/equatable.dart';

/// Contract for single-responsibility application use cases.
abstract interface class UseCase<Output, Params> {
  Future<Output> call(Params params);
}

/// Marker parameter for use cases that require no input arguments.
final class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => const [];
}
