import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/sequential_event_transformer.dart';
import '../../../domain/entities/category.dart';
import '../../../domain/repositories/category_repository.dart';

part 'category_event.dart';
part 'category_state.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  final CategoryRepository _repository;

  CategoryBloc(this._repository) : super(const CategoryLoading()) {
    on<CategoryEvent>(_onEvent, transformer: sequential());
  }

  Future<void> _onEvent(
    CategoryEvent event,
    Emitter<CategoryState> emit,
  ) async {
    switch (event) {
      case CategoriesRequested():
        await _load(emit);
      case CategoryCreated(:final category):
        await _mutate(emit, () => _repository.save(category));
      case CategoryUpdated(:final category):
        await _mutate(emit, () => _repository.save(category));
      case CategoryDeleted(:final categoryId):
        await _mutate(emit, () => _repository.delete(categoryId));
    }
  }

  Future<void> _mutate(
    Emitter<CategoryState> emit,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } catch (e) {
      emit(CategoryError(e.toString()));
      return;
    }
    await _load(emit);
  }

  Future<void> _load(Emitter<CategoryState> emit) async {
    emit(const CategoryLoading());
    try {
      final categories = await _repository.findAll();
      emit(CategoryLoaded(categories));
    } catch (e) {
      emit(CategoryError(e.toString()));
    }
  }
}
