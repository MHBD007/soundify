import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/token_storage.dart';
import '../data/auth_repository.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

/// App-wide login state. The router listens to it for the login guard.
class AuthController extends Notifier<AuthStatus> {
  @override
  AuthStatus build() => AuthStatus.unknown;

  /// Called by the splash screen: a stored refresh token means "logged in".
  /// (An expired access token is renewed lazily by AuthInterceptor.)
  Future<void> bootstrap() async {
    final has = await ref.read(tokenStorageProvider).hasSession();
    state = has ? AuthStatus.authenticated : AuthStatus.unauthenticated;
  }

  /// Call after login saved the tokens.
  void markAuthenticated() => state = AuthStatus.authenticated;

  /// User pressed "log out": tell the server, clear tokens, go to login.
  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = AuthStatus.unauthenticated;
  }

  /// Used by the interceptor when the refresh token itself is rejected
  /// (no server call: the session is already dead).
  Future<void> forceLogout() async {
    await ref.read(tokenStorageProvider).clear();
    state = AuthStatus.unauthenticated;
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthStatus>(AuthController.new);
