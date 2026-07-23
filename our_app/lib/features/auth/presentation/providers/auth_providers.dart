import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSource();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final repo = AuthRepositoryImpl(ref.watch(authRemoteDataSourceProvider));
  ref.onDispose(repo.dispose);
  return repo;
});

/// Live auth state — the router watches this to decide whether to show the
/// auth flow or the app shell.
final authStateChangesProvider = StreamProvider<AppUser?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges();
});

final authControllerProvider = AsyncNotifierProvider<AuthController, void>(
  AuthController.new,
);

/// Drives sign-up/sign-in/sign-out actions. `state` carries loading/error
/// for whichever action last ran, so screens can show a spinner on the
/// button and a snackbar on failure via `ref.listen`.
class AuthController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  Future<bool> signUpWithEmail({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard<void>(
      () => _repository.signUpWithEmail(
        fullName: fullName,
        email: email,
        phoneNumber: phoneNumber,
        password: password,
      ),
    );
    state = result;
    return !result.hasError;
  }

  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard<void>(
      () => _repository.signInWithEmail(email: email, password: password),
    );
    state = result;
    return !result.hasError;
  }

  Future<bool> signInWithGoogle() async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard<void>(_repository.signInWithGoogle);
    state = result;
    return !result.hasError;
  }

  Future<bool> sendPasswordResetEmail(String email) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard<void>(
      () => _repository.sendPasswordResetEmail(email),
    );
    state = result;
    return !result.hasError;
  }

  Future<void> signOut() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard<void>(_repository.signOut);
  }
}
