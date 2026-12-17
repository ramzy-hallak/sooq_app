import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/categories_cubit.dart';
import '../cubit/categories_state.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/repositories/categories_repository.dart';
import '../../domain/usecases/create_category.dart';
import '../../domain/usecases/update_category.dart';
import '../cubit/category_form_cubit.dart';
import 'category_form_page.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key, this.onOpenCategoryDetails});

  /// يستقبل UUID الخاص بالفئة لفتح شاشة التفاصيل
  final ValueChanged<String>? onOpenCategoryDetails;

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<CategoriesCubit>();
    if (cubit.state is CategoriesInitial) cubit.loadCategories();
  }

  @override
  Widget build(BuildContext context) {
    // No Scaffold here: HomeShellPage already provides it with the AppBar.
    return BlocBuilder<CategoriesCubit, CategoriesState>(
      builder: (context, state) => switch (state) {
        CategoriesInitial() || CategoriesLoading() => const _LoadingList(),
        CategoriesEmpty() => const _EmptyView(),
        CategoriesError(:final message) => _ErrorView(message: message),
        CategoriesLoaded(:final categories) => RefreshIndicator(
          onRefresh: () => context.read<CategoriesCubit>().refreshCategories(),
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsetsDirectional.only(bottom: 16),
            // Index 0 is the "add" button, as in the design.
            itemCount: categories.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return const Padding(
                  padding: EdgeInsetsDirectional.only(bottom: 11),
                  child: _AddButton(),
                );
              }
              final category = categories[index - 1];
              final isLast = index == categories.length;
              return Padding(
                padding: EdgeInsetsDirectional.only(bottom: isLast ? 0 : 11),
                child: _InfoCard(
                  title: category.name,
                  subtitle: category.description?.trim(),
                  onTap: widget.onOpenCategoryDetails == null
                      ? null
                      : () => widget.onOpenCategoryDetails!(category.id),
                ),
              );
            },
          ),
        ),
      },
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, this.subtitle, this.onTap});

  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final subtitle = this.subtitle;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: onTap != null,
        label: onTap == null ? title : 'فتح تفاصيل $title',
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(title, style: textTheme.titleMedium),
                      if (subtitle != null && subtitle.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Text(
                          subtitle,
                          style: textTheme.bodyMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: 8),
                  const Icon(Icons.chevron_right),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: () async {
          final repository = context.read<CategoriesRepository>();
          final created = await Navigator.of(context).push<CategoryEntity>(
            MaterialPageRoute<CategoryEntity>(
              builder: (_) => BlocProvider(
                create: (_) => CategoryFormCubit(
                  createCategory: CreateCategory(repository),
                  updateCategory: UpdateCategory(repository),
                ),
                child: const CategoryFormPage(),
              ),
            ),
          );

          if (created != null && context.mounted) {
            await context.read<CategoriesCubit>().refreshCategories();
          }
        },
        child: const Text('إضافة فئة'),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => context.read<CategoriesCubit>().refreshCategories(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          _InfoCard(title: 'لا توجد فئات بعد'),
          SizedBox(height: 11),
          _AddButton(),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        _InfoCard(title: 'تعذّر تحميل الفئات', subtitle: message),
        const SizedBox(height: 11),
        FilledButton(
          onPressed: () => context.read<CategoriesCubit>().loadCategories(),
          child: const Text('إعادة المحاولة'),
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
        const Text('جارٍ تحميل الفئات…'),
        for (var i = 0; i < 3; i++) ...const [
          SizedBox(height: 11),
          Card(
            child: Padding(
              padding: EdgeInsetsDirectional.all(14),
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
