import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sooq_app/core/theme/app_input_decoration.dart';
import 'package:sooq_app/features/categories/presentation/cubit/categories_cubit.dart';
import 'package:sooq_app/features/categories/presentation/cubit/categories_state.dart';
import 'package:sooq_app/features/products/domain/entities/product_entity.dart';
import 'package:sooq_app/features/products/presentation/cubit/products_cubit.dart';
import 'package:sooq_app/features/products/presentation/cubit/products_state.dart';
import 'package:sooq_app/features/products/presentation/pages/product_filter_page.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key, this.onOpenProductDetails});

  final ValueChanged<String>? onOpenProductDetails;

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    final productsCubit = context.read<ProductsCubit>();
    _searchController = TextEditingController(
      text: productsCubit.state.searchQuery,
    );
    // Keep the loaded data and filters when returning to this tab.
    if (productsCubit.state.status == ProductsStatus.initial) {
      productsCubit.loadProducts();
    }

    final categoriesCubit = context.read<CategoriesCubit>();
    if (categoriesCubit.state is CategoriesInitial) {
      categoriesCubit.loadCategories();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openFilters() {
    final productsCubit = context.read<ProductsCubit>();
    final categoriesCubit = context.read<CategoriesCubit>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: productsCubit),
            BlocProvider.value(value: categoriesCubit),
          ],
          child: const ProductFilterPage(),
        ),
      ),
    );
  }

  void _clearAll() {
    _searchController.clear();
    context.read<ProductsCubit>().clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductsCubit>();

    // The shell (HomeShellPage) provides the Scaffold, AppBar and padding.
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                decoration: appInputDecoration(
                  context,
                  hintText: 'ابحث باسم المنتج',
                  suffixIcon: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _searchController,
                    builder: (context, value, _) {
                      if (value.text.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return IconButton(
                        icon: const Icon(Icons.clear),
                        tooltip: 'مسح البحث',
                        onPressed: () {
                          _searchController.clear();
                          cubit.searchProducts('');
                        },
                      );
                    },
                  ),
                ),
                onChanged: cubit.onSearchChanged,
                onSubmitted: cubit.searchProducts,
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 89,
              child: Semantics(
                button: true,
                label: 'تصفية',
                hint: 'فتح خيارات التصفية',
                child: FilledButton.tonal(
                  style: FilledButton.styleFrom(padding: EdgeInsets.zero),
                  onPressed: _openFilters,
                  child: const Text('تصفية'),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 11),
        Expanded(
          child: BlocBuilder<ProductsCubit, ProductsState>(
            builder: (context, state) => _Content(
              state: state,
              onClearAll: _clearAll,
              onOpenDetails: widget.onOpenProductDetails,
            ),
          ),
        ),
      ],
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
    required this.state,
    required this.onClearAll,
    required this.onOpenDetails,
  });

  final ProductsState state;
  final VoidCallback onClearAll;
  final ValueChanged<String>? onOpenDetails;

  bool get _isLoading => state.status == ProductsStatus.loading;

  bool get _hasActiveFilter =>
      state.searchQuery.trim().isNotEmpty ||
      state.categoryId != null ||
      state.minPrice != null ||
      state.maxPrice != null;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductsCubit>();
    final noProducts = state.products.isEmpty;

    if (noProducts && (state.status == ProductsStatus.initial || _isLoading)) {
      return const _LoadingList();
    }

    final categoriesState = context.watch<CategoriesCubit>().state;
    final categoryNames = <String, String>{
      if (categoriesState is CategoriesLoaded)
        for (final category in categoriesState.categories)
          category.id: category.name,
    };

    final children = <Widget>[];

    if (noProducts && state.status == ProductsStatus.failure) {
      children
        ..add(
          _MessageCard(
            title: 'تعذّر تحميل المنتجات',
            message: state.errorMessage ?? 'يمكنك إعادة محاولة الطلب.',
          ),
        )
        ..add(const SizedBox(height: 11))
        ..add(
          FilledButton(
            onPressed: cubit.refresh,
            child: const Text('إعادة المحاولة'),
          ),
        );
    } else if (noProducts) {
      children
        ..add(
          const _MessageCard(
            title: 'لا توجد منتجات مطابقة',
            message: 'جرّب تغيير عبارة البحث أو التصفية.',
          ),
        )
        ..add(const SizedBox(height: 11))
        ..add(
          FilledButton.tonal(
            onPressed: onClearAll,
            child: const Text('مسح البحث والتصفية'),
          ),
        );
    } else {
      final total = state.totalItems ?? state.products.length;

      if (_isLoading) {
        children.add(const LinearProgressIndicator());
        children.add(const SizedBox(height: 11));
      }

      if (_hasActiveFilter) {
        children.add(
          _SummaryCard(text: _summary(categoryNames[state.categoryId], total)),
        );
      } else {
        children.add(
          Text(
            _countLabel(
              total,
              one: 'منتج واحد',
              two: 'منتجان',
              few: 'منتجات',
              many: 'منتجًا',
            ),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        );
      }
      children.add(const SizedBox(height: 11));

      if (state.status == ProductsStatus.failure) {
        children
          ..add(
            _MessageCard(
              title: 'تعذّر تحميل المنتجات',
              message: state.errorMessage ?? 'يمكنك إعادة محاولة الطلب.',
            ),
          )
          ..add(const SizedBox(height: 11))
          ..add(
            FilledButton.tonal(
              onPressed: cubit.refresh,
              child: const Text('إعادة المحاولة'),
            ),
          )
          ..add(const SizedBox(height: 11));
      }

      for (final product in state.products) {
        children
          ..add(
            _ProductCard(
              product: product,
              categoryName: categoryNames[product.categoryId],
              onTap: () => onOpenDetails?.call(product.id),
            ),
          )
          ..add(const SizedBox(height: 11));
      }

      if (_hasActiveFilter) {
        children
          ..add(
            FilledButton.tonal(
              onPressed: onClearAll,
              child: const Text('مسح البحث والتصفية'),
            ),
          )
          ..add(const SizedBox(height: 11));
      }

      children.add(_PaginationBar(state: state, isLoading: _isLoading));
    }

    return RefreshIndicator(
      onRefresh: cubit.refresh,
      child: ListView(
        // A new key starts the list at the top for a new page or query.
        key: ValueKey(
          '${state.page}|${state.searchQuery}|${state.categoryId}|'
          '${state.minPrice}|${state.maxPrice}',
        ),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsetsDirectional.only(bottom: 16),
        children: children,
      ),
    );
  }

  String _summary(String? categoryName, int total) {
    final parts = <String>[
      if (state.searchQuery.trim().isNotEmpty)
        'بحث: ${state.searchQuery.trim()}',
      if (state.categoryId != null) categoryName ?? 'فئة محددة',
      if (state.minPrice != null && state.maxPrice != null)
        'السعر من ${state.minPrice} إلى ${state.maxPrice}'
      else if (state.minPrice != null)
        'السعر من ${state.minPrice}'
      else if (state.maxPrice != null)
        'السعر حتى ${state.maxPrice}',
      _countLabel(
        total,
        one: 'نتيجة واحدة',
        two: 'نتيجتان',
        few: 'نتائج',
        many: 'نتيجة',
      ),
    ];
    return parts.join('  ·  ');
  }
}

String _countLabel(
  int count, {
  required String one,
  required String two,
  required String few,
  required String many,
}) {
  if (count == 1) return one;
  if (count == 2) return two;
  final formatted = NumberFormat.decimalPattern('ar_EG').format(count);
  return count >= 3 && count <= 10 ? '$formatted $few' : '$formatted $many';
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: textTheme.titleMedium),
            const SizedBox(height: 5),
            Text(message, style: textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(14),
        child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.categoryName,
    this.onTap,
  });

  final ProductEntity product;
  final String? categoryName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: onTap != null,
        label: onTap == null ? product.name : 'فتح تفاصيل ${product.name}',
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(product.name, style: textTheme.titleMedium),
                if (categoryName != null) ...[
                  const SizedBox(height: 5),
                  Text(categoryName!, style: textTheme.bodyMedium),
                ],
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('السعر ${product.price}', style: textTheme.titleSmall),
                    Text(
                      'الكمية ${product.quantity}',
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PaginationBar extends StatelessWidget {
  const _PaginationBar({required this.state, required this.isLoading});

  final ProductsState state;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductsCubit>();
    final format = NumberFormat.decimalPattern('ar_EG');
    final totalPages = state.totalPages;
    final label = totalPages != null
        ? '${format.format(state.page)} من ${format.format(totalPages)}'
        : format.format(state.page);

    return Row(
      children: [
        SizedBox(
          width: 108,
          child: FilledButton.tonal(
            onPressed: state.hasPreviousPage && !isLoading
                ? () => cubit.goToPage(state.page - 1)
                : null,
            child: const Text('السابق'),
          ),
        ),
        Expanded(child: Center(child: Text(label))),
        SizedBox(
          width: 108,
          child: FilledButton.tonal(
            onPressed: state.hasNextPage && !isLoading
                ? () => cubit.goToPage(state.page + 1)
                : null,
            child: const Text('التالي'),
          ),
        ),
      ],
    );
  }
}

class _LoadingList extends StatelessWidget {
  const _LoadingList();

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const Text('جارٍ تحميل المنتجات…'),
        for (var i = 0; i < 3; i++) ...const [
          SizedBox(height: 11),
          Card(
            child: Padding(
              padding: EdgeInsetsDirectional.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Bar(width: 120),
                  SizedBox(height: 5),
                  _Bar(width: 206),
                  SizedBox(height: 5),
                  _Bar(width: 82),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 12,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
