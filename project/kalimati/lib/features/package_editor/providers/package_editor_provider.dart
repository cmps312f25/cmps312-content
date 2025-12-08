import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kalimati/core/entities/learning_package.dart';
import 'package:kalimati/core/providers/selected_package_provider.dart';
import 'package:kalimati/core/providers/packages_provider.dart';
import 'package:uuid/uuid.dart';

/// State for package editor
class PackageEditorState {
  final LearningPackage? package;
  final bool isEditing;
  final bool isSaving;
  final String? errorMessage;
  final Map<String, String> validationErrors;

  const PackageEditorState({
    this.package,
    required this.isEditing,
    this.isSaving = false,
    this.errorMessage,
    this.validationErrors = const {},
  });

  PackageEditorState copyWith({
    LearningPackage? package,
    bool? isEditing,
    bool? isSaving,
    String? errorMessage,
    Map<String, String>? validationErrors,
  }) {
    return PackageEditorState(
      package: package ?? this.package,
      isEditing: isEditing ?? this.isEditing,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage,
      validationErrors: validationErrors ?? this.validationErrors,
    );
  }
}

/// Provider for package editor
class PackageEditorNotifier extends Notifier<PackageEditorState> {
  @override
  PackageEditorState build() {
    return const PackageEditorState(isEditing: false);
  }

  void initialize(LearningPackage? package) {
    state = PackageEditorState(
      package: package,
      isEditing: package != null,
    );
  }

  Map<String, String> validateForm({
    required String title,
    required String description,
    required String level,
    required String language,
  }) {
    final errors = <String, String>{};

    if (title.trim().isEmpty) {
      errors['title'] = 'Title is required';
    }
    if (description.trim().isEmpty) {
      errors['description'] = 'Description is required';
    }
    if (level.trim().isEmpty) {
      errors['level'] = 'Level is required';
    }
    if (language.trim().isEmpty) {
      errors['language'] = 'Language is required';
    }

    return errors;
  }

  Future<LearningPackage?> savePackage({
    required String title,
    required String description,
    required String level,
    required String language,
    required String category,
    required String authorId,
  }) async {
    // Validate
    final errors = validateForm(
      title: title,
      description: description,
      level: level,
      language: language,
    );

    if (errors.isNotEmpty) {
      state = state.copyWith(
        validationErrors: errors,
        errorMessage: 'Please fix the errors',
      );
      return null;
    }

    try {
      state = state.copyWith(isSaving: true, errorMessage: null);

      final package = state.isEditing
          ? state.package!.copyWith(
              title: title,
              description: description,
              level: level,
              language: language,
              category: category,
              lastUpdateDate: DateTime.now(),
              version: state.package!.version + 1,
            )
          : LearningPackage(
              packageId: const Uuid().v4(),
              title: title,
              description: description,
              level: level,
              language: language,
              category: category,
              authorId: authorId,
              creationDate: DateTime.now(),
              lastUpdateDate: DateTime.now(),
              version: 1,
              words: [],
            );

      if (state.isEditing) {
        await ref.read(packagesProvider.notifier).updatePackage(package);
        await ref.read(selectedPackageProvider.notifier).selectPackage(package);
      } else {
        await ref.read(packagesProvider.notifier).addPackage(package);
        await ref.read(selectedPackageProvider.notifier).selectPackage(package);
      }

      state = state.copyWith(isSaving: false);
      return package;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Failed to save package: $e',
      );
      return null;
    }
  }
}

final packageEditorProvider =
    NotifierProvider<PackageEditorNotifier, PackageEditorState>(
  () => PackageEditorNotifier(),
);

