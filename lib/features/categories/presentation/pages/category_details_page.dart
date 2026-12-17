import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sooq_app/core/presentation/widgets/app_ui.dart';

import '../../domain/entities/category_entity.dart';
import '../../domain/repositories/categories_repository.dart';
import '../../domain/usecases/create_category.dart';
import '../../domain/usecases/update_category.dart';
import '../cubit/category_details_cubit.dart';
import '../cubit/category_details_state.dart';
import '../cubit/category_form_cubit.dart';
import 'category_form_page.dart';

class CategoryDetailsPage extends StatefulWidget {
  const CategoryDetailsPage({super.key, required this.categoryId});

  final String categoryId;

  @override
  State<CategoryDetailsPage> createState() => _CategoryDetailsPageState();
}

class _CategoryDetailsPageState extends State<CategoryDetailsPage> {
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<CategoryDetailsCubit>();
    if (cubit.state is CategoryDetailsInitial) {
      cubit.loadCategory(widget.categoryId);
    }
  }

  Future<void> _openEditForm(CategoryEntity category) async {
    final repository = context.read<CategoriesRepository>();
    final updated = await Navigator.of(context).push<CategoryEntity>(
      MaterialPageRoute<CategoryEntity>(
        builder: (_) => BlocProvider(
          create: (_) => CategoryFormCubit(
            createCategory: CreateCategory(repository),
            updateCategory: UpdateCategory(repository),
          ),
          child: CategoryFormPage(initialCategory: category),
        ),
      ),
    );

    if (updated != null && mounted) {
      _hasChanges = true;
      await context.read<CategoryDetailsCubit>().loadCategory(
        widget.categoryId,
      );
    }
  }

  Future<void> _confirmDelete(CategoryEntity category) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تأكيد حذف الفئة'),
        content: Text('هل أنت متأكد من حذف فئة "${category.name}"؟'),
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

    if (confirmed == true && mounted) {
      await context.read<CategoryDetailsCubit>().deleteCategory(category.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        Navigator.of(context).pop(_hasChanges);
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('تفاصيل الفئة')),
        body: BlocConsumer<CategoryDetailsCubit, CategoryDetailsState>(
          listener: (context, state) {
            if (state is CategoryDetailsDeleted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم حذف الفئة بنجاح')),
              );
              Navigator.of(context).pop(true);
            } else if (state is CategoryDetailsLoaded &&
                state.deleteErrorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.deleteErrorMessage!)),
              );
            }
          },
          builder: (context, state) => switch (state) {
            CategoryDetailsInitial() ||
            CategoryDetailsLoading() ||
            CategoryDetailsDeleted() => const Center(
              child: CircularProgressIndicator(),
            ),
            CategoryDetailsNotFound(:final message) => _NotFoundView(
              message: message,
              onBack: () => Navigator.of(context).pop(_hasChanges),
            ),
            CategoryDetailsError(:final message) => _DetailsErrorView(
              message: message,
              onRetry: () => context.read<CategoryDetailsCubit>().loadCategory(
                widget.categoryId,
              ),
              onBack: () => Navigator.of(context).pop(_hasChanges),
            ),
            CategoryDetailsLoaded(
              :final category,
              :final isDeleting,
              :final deleteErrorMessage,
            ) =>
              _CategoryDetailsContent(
                category: category,
                isDeleting: isDeleting,
                deleteErrorMessage: deleteErrorMessage,
                onEdit: () => _openEditForm(category),
                onDelete: () => _confirmDelete(category),
              ),
          },
        ),
      ),
    );
  }
}

class _CategoryDetailsContent extends StatelessWidget {
  const _CategoryDetailsContent({
    required this.category,
    required this.isDeleting,
    required this.deleteErrorMessage,
    required this.onEdit,
    required this.onDelete,
  });

  final CategoryEntity category;
  final bool isDeleting;
  final String? deleteErrorMessage;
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
        if (deleteErrorMessage != null) ...[
          Card(
            color: Theme.of(context).colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsetsDirectional.all(12),
              child: Text(
                deleteErrorMessage!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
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
        AppResponsiveActions(
          children: [
            FilledButton.icon(
              onPressed: isDeleting ? null : onEdit,
              icon: const Icon(Icons.edit_outlined),
              label: const Text('تعديل الفئة'),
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
              label: const Text('حذف الفئة'),
            ),
          ],
        ),
      ],
    );
  }
}

class _NotFoundView extends StatelessWidget {
  const _NotFoundView({required this.message, required this.onBack});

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
            TextButton(onPressed: onBack, child: const Text('رجوع')),
          ],
        ),
      ),
    );
  }
}
