import 'package:flutter_bloc/flutter_bloc.dart';

class FavoritesCubit extends Cubit<Set<int>> {
  FavoritesCubit() : super(const {});

  bool isFavorite(int productId) => state.contains(productId);

  void toggle(int productId) {
    final updated = Set<int>.of(state);
    if (!updated.remove(productId)) updated.add(productId);
    emit(updated);
  }

  void clear() => emit(const {});
}
