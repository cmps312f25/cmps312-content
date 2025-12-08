import 'package:kalimati/core/repositories/learning_package_repo.dart';
import 'package:kalimati/core/entities/learning_package.dart';
import 'package:kalimati/core/providers/package_repo_provider.dart';

import 'package:riverpod/riverpod.dart';

// Provider for managing the list of packages
class PackagesNotifier extends AsyncNotifier<List<LearningPackage>> {
  late final LearningPackageRepo packageRepo;

  @override
  Future<List<LearningPackage>> build() async {
    // Simple synchronous access - will throw if database not ready
    packageRepo = ref.read(packageRepoProvider);
    packageRepo.getPackages().listen((packages) {
      state = AsyncData(packages);
    });
    return [];
  }

  Future<void> addPackage(LearningPackage package) async {
    try {
      await packageRepo.addPackage(package);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updatePackage(LearningPackage package) async {
    try {
      await packageRepo.updatePackage(package);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deletePackage(LearningPackage package) async {
    try {
      await packageRepo.deletePackage(package);
    } catch (e) {
      rethrow;
    }
  }

  Future<LearningPackage?> getPackageById(String id) async {
    return await packageRepo.getPackageById(id);
  }
}

final packagesProvider =
    AsyncNotifierProvider<PackagesNotifier, List<LearningPackage>>(
      () => PackagesNotifier(),
    );
