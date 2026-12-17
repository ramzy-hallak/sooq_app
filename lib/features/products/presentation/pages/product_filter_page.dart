import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sooq_app/core/theme/app_input_decoration.dart';
import 'package:sooq_app/features/categories/domain/entities/category_entity.dart';
import 'package:sooq_app/features/categories/presentation/cubit/categories_cubit.dart';
import 'package:sooq_app/features/categories/presentation/cubit/categories_state.dart';
import 'package:sooq_app/features/products/presentation/cubit/products_cubit.dart';

class ProductFilterPage extends StatefulWidget {
  const ProductFilterPage({super.key});

  @override
  State<ProductFilterPage> createState() => _ProductFilterPageState();
}

class _ProductFilterPageState extends State<ProductFilterPage> {
  late final TextEditingController _minController;
  late final TextEditingController _maxController;
  String? _categoryId;
  String? _minError;
  String? _maxError;
  String? _rangeError;

  @override
  void initState() {
    super.initState();
    final state = context.read<ProductsCubit>().state;
    _categoryId = state.categoryId;
    _minController = TextEditingController(text: state.minPrice?.toString());
    _maxController = TextEditingController(text: state.maxPrice?.toString());

    final categoriesCubit = context.read<CategoriesCubit>();
    if (categoriesCubit.state is CategoriesInitial) {
      categoriesCubit.loadCategories();
    }
  }

  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  num? _parse(String text) => text.isEmpty ? null : num.tryParse(text);

  void _apply() {
    final minText = _minController.text.trim();
    final maxText = _maxController.text.trim();
    final minPrice = _parse(minText);
    final maxPrice = _parse(maxText);

    final minError = minText.isNotEmpty && minPrice == null
        ? 'أدخل رقماً صحيحاً'
        : null;
    final maxError = maxText.isNotEmpty && maxPrice == null
        ? 'أدخل رقماً صحيحاً'
        : null;
    final rangeError = (minError == null && maxError == null)
        ? ProductsCubit.validatePriceRange(minPrice, maxPrice)
        : null;

    if (minError != null || maxError != null || rangeError != null) {
      setState(() {
        _minError = minError;
        _maxError = maxError;
        _rangeError = rangeError;
      });
      return;
    }

    context.read<ProductsCubit>().applyFilters(
      categoryId: _categoryId,
      minPrice: minPrice,
      maxPrice: maxPrice,
    );
    Navigator.of(context).pop();
  }

  void _clear() {
    context.read<ProductsCubit>().applyFilters();
    Navigator.of(context).pop();
  }

  Future<void> _pickCategory() async {
    final categoriesCubit = context.read<CategoriesCubit>();
    final result = await Navigator.of(context).push<({String? id})>(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: categoriesCubit,
          child: _CategoryPickerPage(selectedId: _categoryId),
        ),
      ),
    );
    if (result != null && mounted) {
      setState(() => _categoryId = result.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesState = context.watch<CategoriesCubit>().state;
    final categories = categoriesState is CategoriesLoaded
        ? categoriesState.categories
        : const <CategoryEntity>[];
    final selectedName = categories
        .where((category) => category.id == _categoryId)
        .map((category) => category.name)
        .firstOrNull;
    final categoryLabel = _categoryId == null
        ? 'كل الفئات'
        : (selectedName ?? 'فئة محددة');

    return Scaffold(
      appBar: AppBar(title: const Text('تصفية المنتجات')),
      body: SafeArea(
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 24,
            vertical: 16,
          ),
          children: [
            _LabeledField(
              label: 'الفئة',
              child: Semantics(
                button: true,
                label: 'الفئة: $categoryLabel',
                hint: 'افتح قائمة اختيار الفئة',
                child: InkWell(
                  borderRadius: BorderRadius.circular(13),
                  onTap: _pickCategory,
                  child: InputDecorator(
                    decoration: appInputDecoration(
                      context,
                      suffixIcon: const Icon(
                        Icons.keyboard_arrow_down,
                        semanticLabel: null,
                      ),
                    ),
                    child: Text(categoryLabel),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 11),
            LayoutBuilder(
              builder: (context, constraints) {
                final fields = <Widget>[
                  _LabeledField(
                    label: 'من سعر',
                    child: TextField(
                      controller: _minController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: appInputDecoration(
                        context,
                        hintText: 'الحد الأدنى',
                        errorText: _minError,
                      ),
                    ),
                  ),
                  _LabeledField(
                    label: 'إلى سعر',
                    child: TextField(
                      controller: _maxController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: appInputDecoration(
                        context,
                        hintText: 'الحد الأعلى',
                        errorText: _maxError,
                      ),
                    ),
                  ),
                ];
                if (constraints.maxWidth < 420) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      fields[0],
                      const SizedBox(height: 11),
                      fields[1],
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: fields[0]),
                    const SizedBox(width: 10),
                    Expanded(child: fields[1]),
                  ],
                );
              },
            ),
            if (_rangeError != null) ...[
              const SizedBox(height: 6),
              Text(
                _rangeError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 22),
            FilledButton(onPressed: _apply, child: const Text('عرض النتائج')),
            const SizedBox(height: 11),
            FilledButton.tonal(
              onPressed: _clear,
              child: const Text('مسح التصفية'),
            ),
          ],
        ),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 4),
        child,
      ],
    );
  }
}

class _CategoryPickerPage extends StatelessWidget {
  const _CategoryPickerPage({required this.selectedId});

  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('اختر فئة')),
      body: BlocBuilder<CategoriesCubit, CategoriesState>(
        builder: (context, state) {
          if (state is CategoriesLoaded || state is CategoriesEmpty) {
            final categories = state is CategoriesLoaded
                ? state.categories
                : const <CategoryEntity>[];
            return ListView(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 24),
              children: [
                _CategoryOption(
                  name: 'كل الفئات',
                  selected: selectedId == null,
                  onTap: () => Navigator.of(context).pop((id: null)),
                ),
                for (final category in categories)
                  _CategoryOption(
                    name: category.name,
                    selected: selectedId == category.id,
                    onTap: () => Navigator.of(context).pop((id: category.id)),
                  ),
              ],
            );
          }
          if (state is CategoriesError) {
            return Center(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.message, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () =>
                          context.read<CategoriesCubit>().loadCategories(),
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              ),
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}

class _CategoryOption extends StatelessWidget {
  const _CategoryOption({
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 11),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          title: Text(name, style: Theme.of(context).textTheme.titleMedium),
          trailing: selected ? const Icon(Icons.check) : null,
          onTap: onTap,
        ),
      ),
    );
  }
}
