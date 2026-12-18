import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../services/storage_service.dart';

/// Global store for the app theme. The state is the current ThemeMode.
/// The starting value comes from disk (read in main() BEFORE runApp),
/// so the very first frame is already drawn in the right theme.
class ThemeCubit extends Cubit<ThemeMode> {
  final StorageService _storage;

  ThemeCubit(this._storage, {required bool initialDarkMode})
      : super(initialDarkMode ? ThemeMode.dark : ThemeMode.light);

  /// Updates the UI immediately AND saves the choice to disk.
  Future<void> setDarkMode(bool isDark) async {
    emit(isDark ? ThemeMode.dark : ThemeMode.light);
    await _storage.saveDarkMode(isDark);
  }
}
