import 'failure.dart';

/// Human-readable text for a [Failure] — shared across features (first
/// used by `AuthErrorBanner`, promoted here once `giving` needed the same
/// mapping) so every screen shows the same wording for the same failure.
String failureMessage(Failure failure) => switch (failure) {
  NetworkFailure(:final message) =>
    message ?? 'Unable to reach the server. Check your connection.',
  ServerFailure(:final message) =>
    message ?? 'Something went wrong. Please try again.',
  CacheFailure(:final message) => message ?? 'Something went wrong.',
  ValidationFailure(:final message) => message,
  UnexpectedFailure(:final message) =>
    message ?? 'Something unexpected happened.',
};
