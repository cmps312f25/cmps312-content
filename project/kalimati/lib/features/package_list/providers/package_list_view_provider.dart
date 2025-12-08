import 'package:flutter_riverpod/flutter_riverpod.dart';

/// View mode for package list
enum PackageListView {
  all,
  myPackages,
}

/// Provider for managing the selected view in package list
class PackageListViewNotifier extends Notifier<PackageListView> {
  @override
  PackageListView build() => PackageListView.all;

  void selectView(PackageListView view) {
    state = view;
  }

  void resetToAllPackages() {
    state = PackageListView.all;
  }
}

final packageListViewProvider =
    NotifierProvider<PackageListViewNotifier, PackageListView>(
  () => PackageListViewNotifier(),
);

