import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:sooq_app/core/error/failures.dart';
import 'package:sooq_app/features/categories/domain/entities/category_entity.dart';
import 'package:sooq_app/features/categories/domain/repositories/categories_repository.dart';
import 'package:sooq_app/features/categories/domain/usecases/create_category.dart';
import 'package:sooq_app/features/categories/domain/usecases/delete_category.dart';
import 'package:sooq_app/features/categories/domain/usecases/get_categories.dart';
import 'package:sooq_app/features/categories/domain/usecases/get_category_by_id.dart';
import 'package:sooq_app/features/categories/domain/usecases/update_category.dart';
import 'package:sooq_app/features/categories/presentation/cubit/categories_cubit.dart';
import 'package:sooq_app/features/categories/presentation/cubit/categories_state.dart';
import 'package:sooq_app/features/categories/presentation/cubit/category_details_cubit.dart';
import 'package:sooq_app/features/categories/presentation/cubit/category_details_state.dart';
import 'package:sooq_app/features/categories/presentation/cubit/category_form_cubit.dart';
import 'package:sooq_app/features/categories/presentation/cubit/category_form_state.dart';

class FakeCategoriesRepository implements CategoriesRepository {
  Either<Failure, List<CategoryEntity>>? categoriesResult;
  Either<Failure, CategoryEntity>? categoryByIdResult;
  Either<Failure, CategoryEntity>? createResult;
  Either<Failure, CategoryEntity>? updateResult;
  Either<Failure, Unit>? deleteResult;
  Completer<Either<Failure, CategoryEntity>>? createCompleter;
  int createCalls = 0;

  @override
  Future<Either<Failure, List<CategoryEntity>>> getCategories() async {
    return categoriesResult!;
  }

  @override
  Future<Either<Failure, CategoryEntity>> getCategoryById(String id) async {
    return categoryByIdResult!;
  }

  @override
  Future<Either<Failure, CategoryEntity>> createCategory({
    required String name,
    String? description,
  }) async {
    createCalls++;
    return createCompleter?.future ?? createResult!;
  }

  @override
  Future<Either<Failure, CategoryEntity>> updateCategory({
    required String id,
    required String name,
    String? description,
  }) async {
    return updateResult!;
  }

  @override
  Future<Either<Failure, Unit>> deleteCategory(String id) async {
    return deleteResult!;
  }
}

void main() {
  late FakeCategoriesRepository fakeRepository;

  const sampleCategory = CategoryEntity(
    id: '11111111-1111-1111-1111-111111111111',
    name: 'Accessories',
    description: 'Useful accessories',
  );

  setUp(() {
    fakeRepository = FakeCategoriesRepository();
  });

  group('CategoriesCubit', () {
    test(
      'يصدر CategoriesLoading ثم CategoriesEmpty عندما تعود القائمة فارغة',
      () async {
        fakeRepository.categoriesResult = const Right([]);
        final cubit = CategoriesCubit(
          getCategories: GetCategories(fakeRepository),
        );

        final states = <CategoriesState>[];
        final sub = cubit.stream.listen(states.add);

        await cubit.loadCategories();
        await Future<void>.delayed(Duration.zero);

        expect(states, [isA<CategoriesLoading>(), isA<CategoriesEmpty>()]);

        await sub.cancel();
        await cubit.close();
      },
    );

    test(
      'يصدر CategoriesLoading ثم CategoriesError عند فشل جلب الفئات',
      () async {
        fakeRepository.categoriesResult = const Left(
          ServerFailure('تعذّر الاتصال بالخادم'),
        );
        final cubit = CategoriesCubit(
          getCategories: GetCategories(fakeRepository),
        );

        final states = <CategoriesState>[];
        final sub = cubit.stream.listen(states.add);

        await cubit.loadCategories();
        await Future<void>.delayed(Duration.zero);

        expect(states, [
          isA<CategoriesLoading>(),
          isA<CategoriesError>().having(
            (s) => s.message,
            'message',
            'تعذّر الاتصال بالخادم',
          ),
        ]);

        await sub.cancel();
        await cubit.close();
      },
    );
  });

  group('CategoryFormCubit (Create & Update)', () {
    test('a pending category submission is sent only once', () async {
      fakeRepository.createCompleter =
          Completer<Either<Failure, CategoryEntity>>();
      final cubit = CategoryFormCubit(
        createCategory: CreateCategory(fakeRepository),
        updateCategory: UpdateCategory(fakeRepository),
      );
      addTearDown(cubit.close);

      final firstSubmit = cubit.submit(name: 'Accessories');
      final duplicateSubmit = cubit.submit(name: 'Accessories');

      expect(fakeRepository.createCalls, 1);
      expect(cubit.state, isA<CategoryFormSubmitting>());

      fakeRepository.createCompleter!.complete(const Right(sampleCategory));
      await Future.wait([firstSubmit, duplicateSubmit]);

      expect(fakeRepository.createCalls, 1);
      expect(cubit.state, isA<CategoryFormSuccess>());
    });

    test(
      'يصدر CategoryFormSubmitting ثم CategoryFormSuccess عند نجاح الإضافة',
      () async {
        fakeRepository.createResult = const Right(sampleCategory);
        final cubit = CategoryFormCubit(
          createCategory: CreateCategory(fakeRepository),
          updateCategory: UpdateCategory(fakeRepository),
        );

        final states = <CategoryFormState>[];
        final sub = cubit.stream.listen(states.add);

        await cubit.submit(
          name: 'Accessories',
          description: 'Useful accessories',
        );
        await Future<void>.delayed(Duration.zero);

        expect(states, [
          isA<CategoryFormSubmitting>(),
          isA<CategoryFormSuccess>()
              .having((s) => s.isEditing, 'isEditing', false)
              .having((s) => s.category.name, 'name', 'Accessories'),
        ]);

        await sub.cancel();
        await cubit.close();
      },
    );

    test(
      'يصدر CategoryFormSubmitting ثم CategoryFormSuccess عند نجاح التعديل',
      () async {
        const updatedCategory = CategoryEntity(
          id: '11111111-1111-1111-1111-111111111111',
          name: 'Smart Accessories',
          description: 'Updated description',
        );
        fakeRepository.updateResult = const Right(updatedCategory);
        final cubit = CategoryFormCubit(
          createCategory: CreateCategory(fakeRepository),
          updateCategory: UpdateCategory(fakeRepository),
        );

        final states = <CategoryFormState>[];
        final sub = cubit.stream.listen(states.add);

        await cubit.submit(
          categoryId: sampleCategory.id,
          name: 'Smart Accessories',
          description: 'Updated description',
        );
        await Future<void>.delayed(Duration.zero);

        expect(states, [
          isA<CategoryFormSubmitting>(),
          isA<CategoryFormSuccess>()
              .having((s) => s.isEditing, 'isEditing', true)
              .having((s) => s.category.name, 'name', 'Smart Accessories'),
        ]);

        await sub.cancel();
        await cubit.close();
      },
    );

    test(
      'يصدر CategoryFormFailure مع أخطاء الحقول عند فشل التحقق من الخادم (400)',
      () async {
        fakeRepository.createResult = const Left(
          ValidationFailure(
            'بيانات غير صالحة',
            fieldErrors: {
              'body.name': 'اسم الفئة مستخدم مسبقاً',
              'body.description': 'الوصف طويل جداً',
            },
          ),
        );
        final cubit = CategoryFormCubit(
          createCategory: CreateCategory(fakeRepository),
          updateCategory: UpdateCategory(fakeRepository),
        );

        final states = <CategoryFormState>[];
        final sub = cubit.stream.listen(states.add);

        await cubit.submit(name: 'Accessories');
        await Future<void>.delayed(Duration.zero);

        expect(states, [
          isA<CategoryFormSubmitting>(),
          isA<CategoryFormFailure>()
              .having(
                (s) => s.errorForField('name'),
                'name error',
                'اسم الفئة مستخدم مسبقاً',
              )
              .having(
                (s) => s.errorForField('description'),
                'description error',
                'الوصف طويل جداً',
              ),
        ]);

        await sub.cancel();
        await cubit.close();
      },
    );
  });

  group('CategoryDetailsCubit (Details & Delete)', () {
    test(
      'يصدر CategoryDetailsNotFound عند إرجاع NotFoundFailure (404)',
      () async {
        fakeRepository.categoryByIdResult = const Left(
          NotFoundFailure('الفئة غير موجودة'),
        );
        final cubit = CategoryDetailsCubit(
          getCategoryById: GetCategoryById(fakeRepository),
          deleteCategory: DeleteCategory(fakeRepository),
        );

        final states = <CategoryDetailsState>[];
        final sub = cubit.stream.listen(states.add);

        await cubit.loadCategory('00000000-0000-0000-0000-000000000000');
        await Future<void>.delayed(Duration.zero);

        expect(states, [
          isA<CategoryDetailsLoading>(),
          isA<CategoryDetailsNotFound>(),
        ]);

        await sub.cancel();
        await cubit.close();
      },
    );

    test('يصدر CategoryDetailsDeleted عند نجاح حذف الفئة', () async {
      fakeRepository.categoryByIdResult = const Right(sampleCategory);
      fakeRepository.deleteResult = const Right(unit);
      final cubit = CategoryDetailsCubit(
        getCategoryById: GetCategoryById(fakeRepository),
        deleteCategory: DeleteCategory(fakeRepository),
      );

      await cubit.loadCategory(sampleCategory.id);

      final states = <CategoryDetailsState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.deleteCategory(sampleCategory.id);
      await Future<void>.delayed(Duration.zero);

      expect(states, [
        isA<CategoryDetailsLoaded>().having(
          (s) => s.isDeleting,
          'isDeleting',
          true,
        ),
        isA<CategoryDetailsDeleted>(),
      ]);

      await sub.cancel();
      await cubit.close();
    });

    test(
      'يبقي السجل ظاهراً ويعرض رسالة الخادم عند رفض حذف فئة مرتبطة بمنتجات',
      () async {
        fakeRepository.categoryByIdResult = const Right(sampleCategory);
        fakeRepository.deleteResult = const Left(
          ServerFailure('لا يمكن حذف الفئة لأنها مرتبطة بمنتجات'),
        );
        final cubit = CategoryDetailsCubit(
          getCategoryById: GetCategoryById(fakeRepository),
          deleteCategory: DeleteCategory(fakeRepository),
        );

        await cubit.loadCategory(sampleCategory.id);

        final states = <CategoryDetailsState>[];
        final sub = cubit.stream.listen(states.add);

        await cubit.deleteCategory(sampleCategory.id);
        await Future<void>.delayed(Duration.zero);

        expect(states, [
          isA<CategoryDetailsLoaded>().having(
            (s) => s.isDeleting,
            'isDeleting',
            true,
          ),
          isA<CategoryDetailsLoaded>()
              .having((s) => s.isDeleting, 'isDeleting', false)
              .having((s) => s.category.id, 'category kept', sampleCategory.id)
              .having(
                (s) => s.deleteErrorMessage,
                'deleteErrorMessage',
                'لا يمكن حذف الفئة لأنها مرتبطة بمنتجات',
              ),
        ]);

        await sub.cancel();
        await cubit.close();
      },
    );
  });
}
