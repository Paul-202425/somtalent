import 'dart:async';

import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote) {
    // Cache the latest user so `currentUser` can be read synchronously
    // (e.g. by the router's redirect logic) without awaiting a stream.
    _subscription = _remote.authStateChanges().listen((user) {
      _cachedUser = user;
    });
  }

  final AuthRemoteDataSource _remote;
  AppUser? _cachedUser;
  late final StreamSubscription<AppUser?> _subscription;

  @override
  Stream<AppUser?> authStateChanges() => _remote.authStateChanges();

  @override
  AppUser? get currentUser => _cachedUser;

  @override
  Future<AppUser> signUpWithEmail({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    final user = await _remote.signUpWithEmail(
      fullName: fullName,
      email: email,
      phoneNumber: phoneNumber,
      password: password,
    );
    _cachedUser = user;
    return user;
  }

  @override
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final user = await _remote.signInWithEmail(
      email: email,
      password: password,
    );
    _cachedUser = user;
    return user;
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    final user = await _remote.signInWithGoogle();
    _cachedUser = user;
    return user;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) {
    return _remote.sendPasswordResetEmail(email);
  }

  @override
  Future<void> signOut() async {
    await _remote.signOut();
    _cachedUser = null;
  }

  void dispose() {
    _subscription.cancel();
  }
}
