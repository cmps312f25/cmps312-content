import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Progress state tracking per package
class ProgressByPackageNotifier extends Notifier<Map<String, Set<String>>> {
  @override
  Map<String, Set<String>> build() => {};

  /// Update the state using a callback function (replaces StateProvider.update)
  void update(
    Map<String, Set<String>> Function(Map<String, Set<String>>) callback,
  ) {
    state = callback(state);
  }
}

final progressByPackageProvider =
    NotifierProvider<ProgressByPackageNotifier, Map<String, Set<String>>>(
      () => ProgressByPackageNotifier(),
    );

class GamesResetNotifier extends Notifier<int> {
  @override
  int build() => 0;
}

final gamesResetProvider = NotifierProvider<GamesResetNotifier, int>(
  () => GamesResetNotifier(),
);

class PackageResetTicksNotifier extends Notifier<Map<String, int>> {
  @override
  Map<String, int> build() => {};
}

final packageResetTicksProvider =
    NotifierProvider<PackageResetTicksNotifier, Map<String, int>>(
      () => PackageResetTicksNotifier(),
    );
