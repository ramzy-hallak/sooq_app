import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/category_entity.dart';
import '../cubit/category_details_cubit.dart';
import '../cubit/category_details_state.dart';

class CategoryDetailsPage extends StatefulWidget {
  const CategoryDetailsPage({
    super.key,
    required this.categoryId,
    this.onEditCategory,
    this.onDeleteCategory,
  });

  final String categoryId;

  /// نقاط دخول جاهزة للمهمة الرابعة (تعديل / حذف فئة)
  final ValueChanged<CategoryEntity>? onEditCategory;
  final ValueChanged<CategoryEntity>? onDeleteCategory;

  @override
  State<CategoryDetailsPage> createState() => _CategoryDetailsPageState();
}

class _CategoryDetailsPageState extends State<CategoryDetailsPage> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<CategoryDetailsCubit>();
    if (cubit.state is CategoryDetailsInitial) {
      cubit.loadCategory(widget.categoryId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل الفئة'),
      ),
      body: BlocBuilder<CategoryDetailsCubit, CategoryDetailsState>(
        builder: (context, state) => switch (state) {
          CategoryDetailsInitial() || CategoryDetailsLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
          CategoryDetailsNotFound(:final message) => _NotFoundView(
              message: message,
              onBack: () => Navigator.of(context).maybePop(),
            ),
          CategoryDetailsError(:final message) => _DetailsErrorView(
              message: message,
              onRetry: () => context
                  .read<CategoryDetailsCubit>()
                  .loadCategory(widget.categoryId),
              onBack: () => Navigator.of(context).maybePop(),
            ),
          CategoryDetailsLoaded(:final category) => _CategoryDetailsContent(
              category: category,
              onEdit: widget.onEditCategory != null
                  ? () => widget.onEditCategory!(category)
                  : () => _showPendingAction(context, 'تعديل الفئة قيد التنفيذ'),
              onDelete: widget.onDeleteCategory != null
                  ? () => widget.onDeleteCategory!(category)
                  : () => _showPendingAction(context, 'حذف الفئة قيد التنفيذ'),
            ),
        },
      ),
    );
  }

  void _showPendingAction(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }
}

class _CategoryDetailsContent extends StatelessWidget {
  const _CategoryDetailsContent({
    required this.category,
    required this.onEdit,
    required this.onDelete,
  });

  final CategoryEntity category;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final description = category.description?.trim();
    final hasDescription = description != null && description.isNotEmpty;

    return ListView(
      padding: const EdgeInsetsDirectional.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('الاسم', style: textTheme.labelMedium),
                const SizedBox(height: 4),
                Text(category.name, style: textTheme.titleLarge),
                const SizedBox(height: 16),
                Text('الوصف', style: textTheme.labelMedium),
                const SizedBox(height: 4),
                Text(
                  hasDescription ? description : 'لا يوجد وصف لهذه الفئة',
                  style: textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                // TODO: open edit category form in Task 4.
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined),
                label: const Text('تعديل الفئة'),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: OutlinedButton.icon(
                // TODO: confirm and delete category in Task 4.
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
                label: const Text('حذف الفئة'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _NotFoundView extends StatelessWidget {
  const _NotFoundView({
    required this.message,
    required this.onBack,
  });

  final String message;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off_rounded, size: 52),
            const SizedBox(height: 12),
            Text(
              'الفئة غير موجودة (404)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back),
              label: const Text('العودة إلى القائمة'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailsErrorView extends StatelessWidget {
  const _DetailsErrorView({
    required this.message,
    required this.onRetry,
    required this.onBack,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة المحاولة'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: onBack,
              child: const Text('رجوع'),
            ),
          ],
        ),
      ),
    );
  }
}