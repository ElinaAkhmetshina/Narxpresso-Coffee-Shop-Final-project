import 'package:flutter_bloc/flutter_bloc.dart';

import '../../services/storage_service.dart';

class FavoritesCubit extends Cubit<Set<int>> {
  final StorageService _storage;

  FavoritesCubit(this._storage, {Set<int> initialIds = const {}}) : super(initialIds);

  bool isFavorite(int productId) => state.contains(productId);

  void toggle(int productId) {
    final updated = Set<int>.of(state);
    if (!updated.remove(productId)) updated.add(productId);
    emit(updated);
  }

  void clear() => emit(const {});

  @override
  void onChange(Change<Set<int>> change) {
    super.onChange(change);
    _storage.saveFavorites(change.nextState);
  }
}
