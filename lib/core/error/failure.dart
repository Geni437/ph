import 'package:freezed_annotation/freezed_annotation.dart';

part 'failure.freezed.dart';

/// Every recoverable error surfaced to the presentation layer is one of
/// these cases. Repositories/data-sources must translate raw exceptions
/// (Dio, Postgrest, etc.) into a [Failure] via `ExceptionMapper` before
/// they ever reach a ViewModel — no raw exception should cross that layer
/// boundary.
///
/// Implements [Exception] (a zero-method marker interface) because
/// providers unwrap a failed `Result<T>` by throwing the `Failure` itself
/// so it surfaces through the provider's own `AsyncValue.error` — this
/// satisfies `only_throw_errors` for that deliberate pattern.
@freezed
sealed class Failure with _$Failure implements Exception {
  const factory Failure.network({String? message}) = NetworkFailure;

  const factory Failure.server({String? message, int? statusCode}) =
      ServerFailure;

  const factory Failure.cache({String? message}) = CacheFailure;

  const factory Failure.validation({required String message}) =
      ValidationFailure;

  const factory Failure.unexpected({String? message}) = UnexpectedFailure;
}
