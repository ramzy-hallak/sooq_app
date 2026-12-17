import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:sooq_app/core/error/failures.dart';
import 'package:sooq_app/features/categories/domain/entities/category_entity.dart';
import 'package:sooq_app/features/categories/domain/repositories/categories_repository.dart';
import 'package:sooq_app/features/categories/domain/usecases/get_categories.dart';
import 'package:sooq_app/features/categories/domain/usecases/get_category_by_id.dart';
import 'package:sooq_app/features/categories/domain/usecases/delete_category.dart';
import 'package:sooq_app/features/categories/presentation/cubit/categories_cubit.dart';
import 'package:sooq_app/features/categories/presentation/pages/categories_page.dart';
import 'package:sooq_app/features/products/domain/entities/product_entity.dart';
import 'package:sooq_app/features/products/domain/repositories/products_repository.dart';
import 'package:sooq_app/features/products/domain/usecases/create_product.dart';
import 'package:sooq_app/features/products/domain/usecases/delete_product.dart';
import 'package:sooq_app/features/products/domain/usecases/get_product_by_id.dart';
import 'package:sooq_app/features/products/domain/usecases/get_products.dart';
import 'package:sooq_app/features/products/domain/usecases/update_product.dart';
import 'package:sooq_app/features/products/presentation/cubit/product_details_cubit.dart';
import 'package:sooq_app/features/products/presentation/cubit/product_form_cubit.dart';
import 'package:sooq_app/features/products/presentation/cubit/products_cubit.dart';
import 'package:sooq_app/features/products/presentation/pages/product_details_page.dart';
import 'package:sooq_app/features/products/presentation/pages/product_filter_page.dart';
import 'package:sooq_app/features/products/presentation/pages/product_form_page.dart';
import 'package:sooq_app/features/products/presentation/pages/products_page.dart'
    as ui;

class _FakeCategoriesRepository implements CategoriesRepository {
  _FakeCategoriesRepository(this.categories);

  final Either<Failure, List<CategoryEntity>> categories;

  @override
  Future<Either<Failure, List<CategoryEntity>>> getCategories() async =>
      categories;

  @override
  Future<Either<Failure, CategoryEntity>> getCategoryById(String id) async =>
      const Right(_category);

  @override
  Future<Either<Failure, CategoryEntity>> createCategory({
    required String name,
    String? description,
  }) async => const Right(_category);

  @override
  Future<Either<Failure, CategoryEntity>> updateCategory({
    required String id,
    required String name,
    String? description,
  }) async => const Right(_category);

  @override
  Future<Either<Failure, Unit>> deleteCategory(String id) async =>
      const Right(unit);
}

class _FakeProductsRepository implements ProductsRepository {
  _FakeProductsRepository({required this.products, this.product = _product});

  final Either<Failure, ProductsPage> products;
  final ProductEntity product;
  final List<GetProductsParams> requests = [];

  @override
  Future<Either<Failure, ProductsPage>> getProducts({
    int page = 1,
    int limit = 10,
    String? search,
    String? categoryId,
    num? minPrice,
    num? maxPrice,
  }) async {
    requests.add(
      GetProductsParams(
        page: page,
        limit: limit,
        search: search,
        categoryId: categoryId,
        minPrice: minPrice,
        maxPrice: maxPrice,
      ),
    );
    return products;
  }

  @override
  Future<Either<Failure, ProductEntity>> getProductById(String id) async =>
      Right(product);

  @override
  Future<Either<Failure, ProductEntity>> createProduct({
    required String name,
    String? description,
    required num price,
    required int quantity,
    required String categoryId,
  }) async => Right(product);

  @override
  Future<Either<Failure, ProductEntity>> updateProduct({
    required String id,
    required String name,
    String? description,
    required num price,
    required int quantity,
    required String categoryId,
  }) async => Right(product);

  @override
  Future<Either<Failure, Unit>> deleteProduct(String id) async =>
      const Right(unit);
}

const _category = CategoryEntity(
  id: 'category-1',
  name: 'Books',
  description: 'Reading',
);

const _product = ProductEntity(
  id: 'product-1',
  name: 'Flutter Book',
  price: '20',
  quantity: 3,
  categoryId: 'category-1',
  categoryName: 'Books',
);

const _productsPage = ProductsPage(
  items: [_product],
  pagination: {'page': 1, 'limit': 10, 'total': 1, 'totalPages': 1},
);

Future<CategoriesCubit> _loadCategories(
  _FakeCategoriesRepository repository,
) async {
  final cubit = CategoriesCubit(getCategories: GetCategories(repository));
  await cubit.loadCategories();
  return cubit;
}

void main() {
  testWidgets('categories list renders a repository-backed category', (
    tester,
  ) async {
    final repository = _FakeCategoriesRepository(const Right([_category]));
    final cubit = await _loadCategories(repository);
    addTearDown(cubit.close);
    String? openedId;

    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          home: Scaffold(
            body: CategoriesPage(onOpenCategoryDetails: (id) => openedId = id),
          ),
        ),
      ),
    );

    expect(find.text('Books'), findsOneWidget);
    await tester.tap(find.text('Books'));
    expect(openedId, _category.id);
  });

  testWidgets('categories list exposes an empty state', (tester) async {
    final cubit = await _loadCategories(
      _FakeCategoriesRepository(const Right([])),
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: const MaterialApp(home: Scaffold(body: CategoriesPage())),
      ),
    );

    expect(find.text('لا توجد فئات بعد'), findsOneWidget);
    expect(find.text('إضافة فئة'), findsOneWidget);
  });

  testWidgets('products list exposes an empty state from its repository', (
    tester,
  ) async {
    final productsRepository = _FakeProductsRepository(
      products: const Right(
        ProductsPage(items: [], pagination: {'page': 1, 'totalPages': 1}),
      ),
    );
    final productsCubit = ProductsCubit(
      getProducts: GetProducts(productsRepository),
    );
    final categoriesCubit = await _loadCategories(
      _FakeCategoriesRepository(const Right([])),
    );
    addTearDown(productsCubit.close);
    addTearDown(categoriesCubit.close);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: productsCubit),
          BlocProvider.value(value: categoriesCubit),
        ],
        child: const MaterialApp(home: Scaffold(body: ui.ProductsPage())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('لا توجد منتجات مطابقة'), findsOneWidget);
    expect(productsRepository.requests, hasLength(1));
  });

  testWidgets('products list exposes a retry action on repository failure', (
    tester,
  ) async {
    final productsRepository = _FakeProductsRepository(
      products: const Left(ServerFailure('Network unavailable')),
    );
    final productsCubit = ProductsCubit(
      getProducts: GetProducts(productsRepository),
    );
    final categoriesCubit = await _loadCategories(
      _FakeCategoriesRepository(const Right([])),
    );
    addTearDown(productsCubit.close);
    addTearDown(categoriesCubit.close);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: productsCubit),
          BlocProvider.value(value: categoriesCubit),
        ],
        child: const MaterialApp(home: Scaffold(body: ui.ProductsPage())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('تعذّر تحميل المنتجات'), findsOneWidget);
    expect(find.text('Network unavailable'), findsOneWidget);
    expect(find.text('إعادة المحاولة'), findsOneWidget);
  });

  testWidgets('product form displays required-field validation', (
    tester,
  ) async {
    final categoriesCubit = await _loadCategories(
      _FakeCategoriesRepository(const Right([_category])),
    );
    final productsRepository = _FakeProductsRepository(
      products: const Right(_productsPage),
    );
    final formCubit = ProductFormCubit(
      createProduct: CreateProduct(productsRepository),
      updateProduct: UpdateProduct(productsRepository),
    );
    addTearDown(categoriesCubit.close);
    addTearDown(formCubit.close);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: categoriesCubit),
          BlocProvider.value(value: formCubit),
        ],
        child: const MaterialApp(home: ProductFormPage()),
      ),
    );

    await tester.ensureVisible(find.text('إضافة المنتج'));
    await tester.tap(find.text('إضافة المنتج'));
    await tester.pump();

    expect(find.text('يرجى إدخال اسم المنتج'), findsOneWidget);
    expect(find.text('يرجى إدخال سعر صحيح'), findsOneWidget);
    expect(find.text('يرجى إدخال كمية صحيحة'), findsOneWidget);
  });

  testWidgets('product details render the selected product', (tester) async {
    final repository = _FakeProductsRepository(
      products: const Right(_productsPage),
    );
    final cubit = ProductDetailsCubit(
      getProductById: GetProductById(repository),
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: const MaterialApp(
          home: ProductDetailsPage(productId: 'product-1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Flutter Book'), findsOneWidget);
    expect(find.text('Books'), findsOneWidget);
    expect(find.text('تعديل'), findsOneWidget);
    expect(find.text('حذف'), findsOneWidget);
  });

  testWidgets('product filter exposes category and price controls', (
    tester,
  ) async {
    final categoriesCubit = await _loadCategories(
      _FakeCategoriesRepository(const Right([_category])),
    );
    final productsCubit = ProductsCubit(
      getProducts: GetProducts(
        _FakeProductsRepository(products: const Right(_productsPage)),
      ),
    );
    addTearDown(categoriesCubit.close);
    addTearDown(productsCubit.close);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: categoriesCubit),
          BlocProvider.value(value: productsCubit),
        ],
        child: const MaterialApp(home: ProductFilterPage()),
      ),
    );

    expect(find.text('تصفية المنتجات'), findsOneWidget);
    expect(find.text('الفئة'), findsOneWidget);
    expect(find.text('الحد الأدنى'), findsOneWidget);
    expect(find.text('الحد الأعلى'), findsOneWidget);
    expect(find.text('عرض النتائج'), findsOneWidget);
  });
}
