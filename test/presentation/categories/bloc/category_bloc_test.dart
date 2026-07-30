import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taller/domain/entities/category.dart';
import 'package:taller/presentation/categories/bloc/category_bloc.dart';

import '../../../helpers/fake_repositories.dart';

void main() {
  late FakeCategoryRepository repository;

  const groceries = Category(
    id: 'cat-groceries',
    name: 'Élelmiszer',
    groupName: 'Napi kiadások',
  );
  const rent = Category(id: 'cat-rent', name: 'Lakbér', groupName: 'Lakhatás');

  setUp(() {
    repository = FakeCategoryRepository();
  });

  group('CategoryBloc', () {
    blocTest<CategoryBloc, CategoryState>(
      'emits [loading, loaded] with an empty list when there are no categories',
      build: () => CategoryBloc(repository),
      act: (bloc) => bloc.add(const CategoriesRequested()),
      expect: () => [const CategoryLoading(), const CategoryLoaded([])],
    );

    blocTest<CategoryBloc, CategoryState>(
      'emits [loading, loaded] with existing categories',
      build: () => CategoryBloc(repository),
      setUp: () async {
        await repository.save(groceries);
        await repository.save(rent);
      },
      act: (bloc) => bloc.add(const CategoriesRequested()),
      expect: () => [
        const CategoryLoading(),
        const CategoryLoaded([groceries, rent]),
      ],
    );

    blocTest<CategoryBloc, CategoryState>(
      'CategoryCreated saves the category and reloads the list',
      build: () => CategoryBloc(repository),
      act: (bloc) => bloc.add(const CategoryCreated(groceries)),
      expect: () => [
        const CategoryLoading(),
        const CategoryLoaded([groceries]),
      ],
      verify: (_) async {
        expect(await repository.findById(groceries.id), groceries);
      },
    );

    blocTest<CategoryBloc, CategoryState>(
      'CategoryUpdated saves the edited category and reloads the list',
      build: () => CategoryBloc(repository),
      setUp: () async => repository.save(groceries),
      act: (bloc) => bloc.add(
        const CategoryUpdated(
          Category(id: 'cat-groceries', name: 'Bevásárlás', groupName: 'Napi kiadások'),
        ),
      ),
      expect: () => [
        const CategoryLoading(),
        const CategoryLoaded([
          Category(id: 'cat-groceries', name: 'Bevásárlás', groupName: 'Napi kiadások'),
        ]),
      ],
    );

    blocTest<CategoryBloc, CategoryState>(
      'CategoryDeleted removes the category and reloads the list',
      build: () => CategoryBloc(repository),
      setUp: () async {
        await repository.save(groceries);
        await repository.save(rent);
      },
      act: (bloc) => bloc.add(const CategoryDeleted('cat-groceries')),
      expect: () => [
        const CategoryLoading(),
        const CategoryLoaded([rent]),
      ],
    );

    blocTest<CategoryBloc, CategoryState>(
      'emits an error state when the repository fails to load',
      build: () {
        repository.errorToThrow = Exception('db unavailable');
        return CategoryBloc(repository);
      },
      act: (bloc) => bloc.add(const CategoriesRequested()),
      expect: () => [
        const CategoryLoading(),
        const CategoryError('Exception: db unavailable'),
      ],
    );

    blocTest<CategoryBloc, CategoryState>(
      'emits an error state when deleting a category fails',
      build: () {
        repository.errorToThrow = Exception('locked');
        return CategoryBloc(repository);
      },
      act: (bloc) => bloc.add(const CategoryDeleted('cat-groceries')),
      expect: () => [const CategoryError('Exception: locked')],
    );
  });
}
