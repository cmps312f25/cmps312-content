import 'package:kalimati/core/providers/database_provider.dart';
import 'package:kalimati/features/auth/repository/auth_repo_local_db.dart';
import 'package:riverpod/riverpod.dart';
import 'package:kalimati/core/entities/user.dart';
import 'package:kalimati/features/auth/repository/auth_repo_contract.dart';

// Auth Repository Provider - lazily initialized when database is ready
final authRepoProvider = Provider<AuthRepo>((ref) {
  // Watch the database provider - will rebuild when database is available
  final dbAsync = ref.watch(databaseProvider);

  // If database is not ready yet, throw error (handled by AsyncNotifier)
  return dbAsync.when(
    data: (db) => AuthRepoLocalDb(db.userDao),
    loading: () => throw StateError('Database is still loading'),
    error: (err, stack) => throw err,
  );
});

// Auth Notifier Provider
final authNotifierProvider = NotifierProvider<AuthNotifier, User?>(
  AuthNotifier.new,
);

// Current User Provider
final currentUserProvider = Provider<User?>(
  (ref) => ref.watch(authNotifierProvider),
);

// Is Authenticated Provider
final isAuthenticatedProvider = Provider<bool>(
  (ref) => ref.watch(authNotifierProvider) != null,
);

class AuthNotifier extends Notifier<User?> {
  @override
  User? build() => null;

  // Simple synchronous access - throws if database not ready
  AuthRepo get _repo => ref.read(authRepoProvider);

  // Sign in
  Future<void> signIn({required String email, required String password}) async {
    state = await _repo.signIn(email: email, password: password);
  }

  // Sign out
  void signOut() => state = null;
}
