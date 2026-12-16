import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sooq_app/features/products/domain/entities/product_entity.dart';
import 'package:sooq_app/features/products/presentation/cubit/products_cubit.dart';
import 'package:sooq_app/features/products/presentation/cubit/products_state.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key, this.onOpenProductDetails});

  final ValueChanged<String>? onOpenProductDetails;

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<ProductsCubit>().loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المنتجات')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'ابحث عن منتج...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _searchController,
                  builder: (context, value, _) {
                    if (value.text.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        context.read<ProductsCubit>().searchProducts('');
                      },
                    );
                  },
                ),
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (value) {
                context.read<ProductsCubit>().searchProducts(value);
              },
            ),
          ),
          Expanded(
            child: BlocBuilder<ProductsCubit, ProductsState>(
              builder: (context, state) {
                if (state.status == ProductsStatus.loading &&
                    state.products.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state.status == ProductsStatus.failure &&
                    state.products.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            state.errorMessage ??
                                'حدث خطأ أثناء تحميل المنتجات',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () {
                              context.read<ProductsCubit>().loadProducts(
                                page: state.page,
                                limit: state.limit,
                              );
                            },
                            child: const Text('إعادة المحاولة'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (state.products.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: () => context.read<ProductsCubit>().refresh(),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 120),
                        Center(child: Text('لا توجد منتجات مطابقة')),
                      ],
                    ),
                  );
                }

                return Column(
                  children: [
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: () =>
                            context.read<ProductsCubit>().refresh(),
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          itemCount: state.products.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final product = state.products[index];
                            return _ProductCard(
                              product: product,
                              onTap: () =>
                                  widget.onOpenProductDetails?.call(product.id),
                            );
                          },
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton.icon(
                            onPressed: state.page > 1
                                ? () => context
                                      .read<ProductsCubit>()
                                      .loadProducts(
                                        page: state.page - 1,
                                        limit: state.limit,
                                      )
                                : null,
                            icon: const Icon(Icons.chevron_left),
                            label: const Text('السابق'),
                          ),
                          Text(
                            state.totalPages != null
                                ? 'صفحة ${state.page} من ${state.totalPages}'
                                : 'صفحة ${state.page}',
                          ),
                          TextButton.icon(
                            onPressed: state.hasNextPage
                                ? () => context
                                      .read<ProductsCubit>()
                                      .loadProducts(
                                        page: state.page + 1,
                                        limit: state.limit,
                                      )
                                : null,
                            icon: const Icon(Icons.chevron_right),
                            label: const Text('التالي'),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product, this.onTap});

  final ProductEntity product;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text(product.name),
        subtitle:
            (product.description != null &&
                product.description!.trim().isNotEmpty)
            ? Text(
                product.description!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              )
            : null,
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(product.price, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(
              'الكمية: ${product.quantity}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
