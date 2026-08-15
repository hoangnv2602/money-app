import 'package:equatable/equatable.dart';

/// Base failure class
abstract class Failure extends Equatable {
  final String message;
  final int? code;

  const Failure({required this.message, this.code});

  @override
  List<Object?> get props => [message, code];
}

/// Server failure
class ServerFailure extends Failure {
  const ServerFailure({required super.message, super.code});
}

/// Network failure
class NetworkFailure extends Failure {
  const NetworkFailure({super.message = 'Network connection error'});
}

/// Cache failure
class CacheFailure extends Failure {
  const CacheFailure({super.message = 'Cache error'});
}

/// Auth failure
class AuthFailure extends Failure {
  const AuthFailure({super.message = 'Authentication error'});
}

/// Validation failure
class ValidationFailure extends Failure {
  const ValidationFailure({required super.message});
}

/// Unknown failure
class UnknownFailure extends Failure {
  const UnknownFailure({super.message = 'Unknown error occurred'});
}