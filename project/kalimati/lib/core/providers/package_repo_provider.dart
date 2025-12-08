import 'package:kalimati/core/providers/database_provider.dart';
import 'package:kalimati/core/repositories/learning_package_local_db.dart';
import 'package:kalimati/core/repositories/learning_package_repo.dart';
import 'package:riverpod/riverpod.dart';

// Package Repository Provider - lazily initialized when database is ready
final packageRepoProvider = Provider<LearningPackageRepo>((ref) {
  // Watch the database provider - will rebuild when database is available
  final dbAsync = ref.watch(databaseProvider);

  // If database is not ready yet, throw error
  return dbAsync.when(
    data: (db) => LearningPackageLocalDb(db.learningPackageDao),
    loading: () => throw StateError('Database is still loading'),
    error: (err, stack) => throw err,
  );
});
