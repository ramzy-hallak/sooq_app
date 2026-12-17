import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sooq_app/core/presentation/widgets/app_ui.dart';
import 'package:sooq_app/features/categories/presentation/cubit/categories_cubit.dart';
import 'package:sooq_app/features/products/domain/entities/product_entity.dart';
import 'package:sooq_app/features/products/domain/repositories/products_repository.dart';
import 'package:sooq_app/features/products/domain/usecases/create_product.dart';
import 'package:sooq_app/features/products/domain/usecases/delete_product.dart';
import 'package:sooq_app/features/products/domain/usecases/update_product.dart';
import 'package:sooq_app/features/products/presentation/cubit/product_form_cubit.dart';
import 'package:sooq_app/features/products/presentation/cubit/product_details_cubit.dart';
import 'package:sooq_app/features/products/presentation/cubit/product_details_state.dart';
import 'package:sooq_app/features/products/presentation/pages/product_form_page.dart';

class ProductDetailsPage extends StatefulWidget {
  const ProductDetailsPage({super.key, required this.productId});

  final String productId;

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  bool _hasChanges = false;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    context.read<ProductDetailsCubit>().loadProduct(widget.productId);
  }

  Future<void> _editProduct(ProductEntity product) async {
    final repository = context.read<ProductsRepository>();
    final categoriesCubit = context.read<CategoriesCubit>();
    final updatedProduct = await Navigator.of(context).push<ProductEntity>(
      MaterialPageRoute<ProductEntity>(
        builder: (_) => BlocProvider.value(
          value: categoriesCubit,
          child: BlocProvider(
            create: (_) => ProductFormCubit(
              createProduct: CreateProduct(repository),
              updateProduct: UpdateProduct(repository),
            ),
            child: ProductFormPage(initialProduct: product),
          ),
        ),
      ),
    );

    if (updatedProduct != null && mounted) {
      _hasChanges = true;
      await context.read<ProductDetailsCubit>().loadProduct(updatedProduct.id);
    }
  }

  Future<void> _confirmDelete(ProductEntity product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تأكيد حذف المنتج'),
        content: Text('هل أنت متأكد من حذف "${product.name}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isDeleting = true);
    final result = await DeleteProduct(context.read<ProductsRepository>())(
      product.id,
    );
    if (!mounted) return;

    result.fold(
      (failure) => setState(() {
        _isDeleting = false;
        _deleteError = failure.message;
      }),
      (_) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('تم حذف المنتج بنجاح')));
        Navigator.of(context).pop(true);
      },
    );
  }

  String? _deleteError;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_hasChanges);
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('تفاصيل المنتج')),
        body: BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
          builder: (context, state) {
            return switch (state) {
              ProductDetailsInitial() || ProductDetailsLoading() =>
                const Center(child: CircularProgressIndicator()),
              ProductDetailsNotFound(:final message) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.search_off, size: 48),
                      const SizedBox(height: 12),
                      Text(message, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () => Navigator.of(context).pop(_hasChanges),
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('العودة إلى القائمة'),
                      ),
                    ],
                  ),
                ),
              ),
              ProductDetailsError(:final message) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(message, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () =>
                            context.read<ProductDetailsCubit>().retry(),
                        icon: const Icon(Icons.refresh),
                        label: const Text('إعادة المحاولة'),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(_hasChanges),
                        child: const Text('رجوع'),
                      ),
                    ],
                  ),
                ),
              ),
              ProductDetailsLoaded(:final product) => _ProductDetailsContent(
                product: product,
                isDeleting: _isDeleting,
                deleteError: _deleteError,
                onEdit: () => _editProduct(product),
                onDelete: () => _confirmDelete(product),
              ),
            };
          },
        ),
      ),
    );
  }
}

class _ProductDetailsContent extends StatelessWidget {
  const _ProductDetailsContent({
    required this.product,
    required this.isDeleting,
    required this.deleteError,
    required this.onEdit,
    required this.onDelete,
  });

  final ProductEntity product;
  final bool isDeleting;
  final String? deleteError;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (deleteError != null) ...[
          Card(
            color: Theme.of(context).colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                deleteError!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        Text(product.name, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        _InfoRow(label: 'السعر', value: product.price),
        _InfoRow(label: 'الكمية', value: '${product.quantity}'),
        if (product.categoryName != null &&
            product.categoryName!.trim().isNotEmpty)
          _InfoRow(label: 'الفئة', value: product.categoryName!),
        if (product.description != null &&
            product.description!.trim().isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('الوصف', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(product.description!),
        ],
        const SizedBox(height: 24),
        AppResponsiveActions(
          children: [
            OutlinedButton.icon(
              onPressed: isDeleting ? null : onEdit,
              icon: const Icon(Icons.edit_outlined),
              label: const Text('تعديل'),
            ),
            OutlinedButton.icon(
              onPressed: isDeleting ? null : onDelete,
              icon: isDeleting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.delete_outline),
              label: const Text('حذف'),
            ),
          ],
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleSmall),
          Text(value, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}
