import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../services/storage_service.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  final StorageService _storage;

  ThemeCubit(this._storage, {required bool initialDarkMode})
      : super(initialDarkMode ? ThemeMode.dark : ThemeMode.light);

  Future<void> setDarkMode(bool isDark) async {
    emit(isDark ? ThemeMode.dark : ThemeMode.light);
    await _storage.saveDarkMode(isDark);
  }
}
