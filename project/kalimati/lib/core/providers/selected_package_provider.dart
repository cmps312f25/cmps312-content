import 'package:kalimati/core/entities/learning_package.dart';
import 'package:kalimati/core/entities/word.dart';
import 'package:kalimati/core/providers/packages_provider.dart';

import 'package:riverpod/riverpod.dart';

// Provider for managing the selected package
class SelectedPackageNotifier extends Notifier<LearningPackage?> {
  @override
  LearningPackage? build() {
    return null;
  }

  void selectPackage(LearningPackage package) {
    state = package;
  }

  void clearSelection() {
    state = null;
  }

  Future<void> saveWord(Word newWord, {Word? originalWord}) async {
    final selectedPackage = state;
    if (selectedPackage == null) {
      throw StateError('No package selected');
    }

    final updatedWords = List<Word>.from(selectedPackage.words);
    int existingIndex = -1;
    if (originalWord != null) {
      existingIndex = updatedWords.indexWhere(
        (word) => word.text.toLowerCase() == originalWord.text.toLowerCase(),
      );
    } else {
      existingIndex = updatedWords.indexWhere(
        (word) => word.text.toLowerCase() == newWord.text.toLowerCase(),
      );
    }

    if (existingIndex >= 0) {
      updatedWords[existingIndex] = newWord;
    } else {
      updatedWords.add(newWord);
    }

    final updatedPackage = LearningPackage(
      packageId: selectedPackage.packageId,
      author: selectedPackage.author,
      category: selectedPackage.category,
      description: selectedPackage.description,
      iconUrl: selectedPackage.iconUrl,
      keyWords: selectedPackage.keyWords == null
          ? null
          : List<String>.from(selectedPackage.keyWords!),
      language: selectedPackage.language,
      lastUpdateDate: DateTime.now(),
      level: selectedPackage.level,
      title: selectedPackage.title,
      version: selectedPackage.version + 1,
      words: updatedWords,
    );

    await _persistPackage(updatedPackage);
  }

  Future<void> removeWord(Word wordToRemove) async {
    final selectedPackage = state;
    if (selectedPackage == null) {
      throw StateError('No package selected');
    }

    final updatedWords = selectedPackage.words
        .where(
          (word) => word.text.toLowerCase() != wordToRemove.text.toLowerCase(),
        )
        .toList();

    final updatedPackage = LearningPackage(
      packageId: selectedPackage.packageId,
      author: selectedPackage.author,
      category: selectedPackage.category,
      description: selectedPackage.description,
      iconUrl: selectedPackage.iconUrl,
      keyWords: selectedPackage.keyWords == null
          ? null
          : List<String>.from(selectedPackage.keyWords!),
      language: selectedPackage.language,
      lastUpdateDate: DateTime.now(),
      level: selectedPackage.level,
      title: selectedPackage.title,
      version: selectedPackage.version + 1,
      words: updatedWords,
    );

    await _persistPackage(updatedPackage);
  }

  Future<void> updateSelectedPackage(LearningPackage updatedPackage) async {
    await _persistPackage(updatedPackage);
  }

  Future<void> _persistPackage(LearningPackage updatedPackage) async {
    final packagesNotifier = ref.read(packagesProvider.notifier);
    final packages = ref.read(packagesProvider).value ?? [];
    
    final exists = packages.any(
      (pkg) => pkg.packageId == updatedPackage.packageId,
    );

    if (exists) {
      await packagesNotifier.updatePackage(updatedPackage);
    } else {
      await packagesNotifier.addPackage(updatedPackage);
    }

    // Update the selected package in memory
    state = updatedPackage;
  }
}

final selectedPackageProvider =
    NotifierProvider<SelectedPackageNotifier, LearningPackage?>(
  () => SelectedPackageNotifier(),
);

