import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/network/dio_client.dart';
import 'core/theme/app_theme.dart';
import 'features/categories/data/datasources/categories_remote_data_source.dart';
import 'features/categories/data/repositories/categories_repository_impl.dart';
import 'features/categories/domain/repositories/categories_repository.dart';
import 'features/categories/domain/usecases/get_categories.dart';
import 'features/categories/presentation/cubit/categories_cubit.dart';
import 'features/categories/presentation/pages/categories_page.dart';
import 'l10n/app_localizations.dart';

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
      child: RepositoryProvider<CategoriesRepository>(
        create: (_) => CategoriesRepositoryImpl(
          // Match this line to your data source constructor.
          remoteDataSource: CategoriesRemoteDataSource(dioClient: dioClient),
        ),
        child: BlocProvider(
          create: (context) => CategoriesCubit(
            getCategories: GetCategories(context.read<CategoriesRepository>()),
          ),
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pages = <Widget>[
      const ProductsPlaceholderPage(),
      const CategoriesPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectedIndex == 0 ? l10n.productsTab : l10n.categoriesTab,
        ),
        actions: [
          if (_selectedIndex == 0)
            IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const AddProductPlaceholderPage(),
                  ),
                );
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

class ProductsPlaceholderPage extends StatelessWidget {
  const ProductsPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      children: [
        Card(
          child: ListTile(
            title: const Text('منتج تجريبي'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ProductDetailsPlaceholderPage(),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Text(l10n.noData),
      ],
    );
  }
}

class ProductDetailsPlaceholderPage extends StatelessWidget {
  const ProductDetailsPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).productDetails)),
      body: const Padding(
        padding: EdgeInsetsDirectional.all(16),
        child: Text('صفحة تفاصيل المنتج'),
      ),
    );
  }
}

class AddProductPlaceholderPage extends StatelessWidget {
  const AddProductPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).addProduct)),
      body: const Padding(
        padding: EdgeInsetsDirectional.all(16),
        child: Text('نموذج إضافة منتج'),
      ),
    );
  }
}
