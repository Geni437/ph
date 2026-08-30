import 'package:supabase_flutter/supabase_flutter.dart';

/// Thin wrapper over `SupabaseClient.auth`. Throws raw exceptions — never
/// catches — matching the "throw only in datasources" rule; the repository
/// is responsible for converting exceptions into a `Failure`.
class AuthRemoteDataSource {
  AuthRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<AuthResponse> signInWithPassword({
    required String email,
    required String password,
  }) => _client.auth.signInWithPassword(email: email, password: password);

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required Map<String, dynamic> data,
  }) => _client.auth.signUp(email: email, password: password, data: data);

  Future<void> signOut() => _client.auth.signOut();

  Future<void> resetPasswordForEmail(String email, {String? redirectTo}) =>
      _client.auth.resetPasswordForEmail(email, redirectTo: redirectTo);

  Future<UserResponse> updateUserPassword(String newPassword) =>
      _client.auth.updateUser(UserAttributes(password: newPassword));

  Future<AuthSessionUrlResponse> getSessionFromUrl(Uri url) =>
      _client.auth.getSessionFromUrl(url);

  Stream<AuthState> get onAuthStateChange => _client.auth.onAuthStateChange;

  User? get currentUser => _client.auth.currentUser;
}
