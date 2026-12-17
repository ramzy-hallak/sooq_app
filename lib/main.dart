import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'features/categories/domain/usecases/delete_category.dart';
import 'core/network/dio_client.dart';
import 'core/theme/app_theme.dart';
import 'features/categories/data/datasources/categories_remote_data_source.dart';
import 'features/categories/data/repositories/categories_repository_impl.dart';
import 'features/categories/domain/repositories/categories_repository.dart';
import 'features/categories/domain/usecases/get_categories.dart';
import 'features/categories/presentation/cubit/categories_cubit.dart';
import 'features/categories/presentation/pages/categories_page.dart';
import 'features/products/data/datasources/products_remote_data_source.dart';
import 'features/products/data/repositories/products_repository_impl.dart';
import 'features/products/domain/repositories/products_repository.dart'
    hide ProductsPage;
import 'features/products/domain/entities/product_entity.dart';
import 'features/products/domain/usecases/create_product.dart';
import 'features/products/domain/usecases/update_product.dart';
import 'features/products/domain/usecases/get_products.dart';
import 'features/products/presentation/cubit/products_cubit.dart';
import 'features/products/presentation/pages/products_page.dart';
import 'features/products/presentation/cubit/product_form_cubit.dart';
import 'features/products/presentation/pages/product_form_page.dart';
import 'l10n/app_localizations.dart';
import 'features/categories/domain/usecases/get_category_by_id.dart';
import 'features/categories/presentation/cubit/category_details_cubit.dart';

import 'features/products/domain/usecases/get_product_by_id.dart';
import 'features/products/presentation/cubit/product_details_cubit.dart';
import 'features/products/presentation/pages/product_details_page.dart';
import 'features/categories/presentation/pages/category_details_page.dart';

void main() {
  final dioClient = DioClient();
  runApp(MyApp(dioClient: dioClient));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.dioClient});

  final DioClient dioClient;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: dioClient,
      child: MultiRepositoryProvider(
        providers: [
          RepositoryProvider<CategoriesRepository>(
            create: (_) => CategoriesRepositoryImpl(
              remoteDataSource: CategoriesRemoteDataSource(
                dioClient: dioClient,
              ),
            ),
          ),
          RepositoryProvider<ProductsRepository>(
            create: (_) => ProductsRepositoryImpl(
              remoteDataSource: ProductsRemoteDataSource(dioClient: dioClient),
            ),
          ),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) => CategoriesCubit(
                getCategories: GetCategories(
                  context.read<CategoriesRepository>(),
                ),
              ),
            ),
            BlocProvider(
              create: (context) => ProductsCubit(
                getProducts: GetProducts(context.read<ProductsRepository>()),
              ),
            ),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
            theme: AppTheme.lightTheme,
            locale: const Locale('ar'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const HomeShellPage(),
          ),
        ),
      ),
    );
  }
}

class HomeShellPage extends StatefulWidget {
  const HomeShellPage({super.key});

  @override
  State<HomeShellPage> createState() => _HomeShellPageState();
}

class _HomeShellPageState extends State<HomeShellPage> {
  int _selectedIndex = 0;

  Future<ProductEntity?> _openProductForm() {
    final repository = context.read<ProductsRepository>();
    final categoriesCubit = context.read<CategoriesCubit>();
    return Navigator.of(context).push<ProductEntity>(
      MaterialPageRoute<ProductEntity>(
        builder: (_) => BlocProvider.value(
          value: categoriesCubit,
          child: BlocProvider(
            create: (_) => ProductFormCubit(
              createProduct: CreateProduct(repository),
              updateProduct: UpdateProduct(repository),
            ),
            child: const ProductFormPage(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pages = <Widget>[
      ProductsPage(
        onOpenProductDetails: (productId) async {
          final repository = context.read<ProductsRepository>();
          final hasChanges = await Navigator.of(context).push<bool>(
            MaterialPageRoute<bool>(
              builder: (_) => BlocProvider(
                create: (_) => ProductDetailsCubit(
                  getProductById: GetProductById(repository),
                ),
                child: ProductDetailsPage(productId: productId),
              ),
            ),
          );
          if (hasChanges == true && context.mounted) {
            await context.read<ProductsCubit>().refreshAfterMutation();
          }
        },
      ),
      CategoriesPage(
        onOpenCategoryDetails: (categoryId) async {
          final repository = context.read<CategoriesRepository>();
          final hasChanges = await Navigator.of(context).push<bool>(
            MaterialPageRoute<bool>(
              builder: (_) => BlocProvider(
                create: (_) => CategoryDetailsCubit(
                  getCategoryById: GetCategoryById(repository),
                  deleteCategory: DeleteCategory(repository),
                ),
                child: CategoryDetailsPage(categoryId: categoryId),
              ),
            ),
          );

          if (hasChanges == true && context.mounted) {
            await context.read<CategoriesCubit>().refreshCategories();
          }
        },
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectedIndex == 0 ? l10n.productsTab : l10n.categoriesTab,
        ),
        actions: [
          if (_selectedIndex == 0)
            IconButton(
              onPressed: () async {
                final product = await _openProductForm();
                if (product != null && context.mounted) {
                  await context.read<ProductsCubit>().refreshAfterMutation();
                }
              },
              icon: const Icon(Icons.add),
              tooltip: l10n.addProduct,
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 24),
        child: pages[_selectedIndex],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.inventory_2_outlined),
            selectedIcon: const Icon(Icons.inventory_2),
            label: l10n.productsTab,
          ),
          NavigationDestination(
            icon: const Icon(Icons.category_outlined),
            selectedIcon: const Icon(Icons.category),
            label: l10n.categoriesTab,
          ),
        ],
      ),
    );
  }
}
