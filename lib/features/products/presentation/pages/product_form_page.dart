import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_input_decoration.dart';
import '../../../categories/domain/entities/category_entity.dart';
import '../../../categories/domain/repositories/categories_repository.dart';
import '../../../categories/domain/usecases/create_category.dart';
import '../../../categories/domain/usecases/update_category.dart';
import '../../../categories/presentation/cubit/categories_cubit.dart';
import '../../../categories/presentation/cubit/categories_state.dart';
import '../../../categories/presentation/cubit/category_form_cubit.dart';
import '../../../categories/presentation/pages/category_form_page.dart';
import '../../domain/entities/product_entity.dart';
import '../cubit/product_form_cubit.dart';
import '../cubit/product_form_state.dart';

class ProductFormPage extends StatefulWidget {
  const ProductFormPage({super.key, this.initialProduct});

  final ProductEntity? initialProduct;

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _quantityController;
  String? _categoryId;
  bool _isAddingCategory = false;

  bool get _isEditing => widget.initialProduct != null;

  @override
  void initState() {
    super.initState();
    final product = widget.initialProduct;
    _nameController = TextEditingController(text: product?.name ?? '');
    _descriptionController = TextEditingController(
      text: product?.description ?? '',
    );
    _priceController = TextEditingController(text: product?.price ?? '');
    _quantityController = TextEditingController(
      text: product?.quantity.toString() ?? '',
    );
    _categoryId = product?.categoryId;

    final categoriesCubit = context.read<CategoriesCubit>();
    if (categoriesCubit.state is CategoriesInitial) {
      categoriesCubit.loadCategories();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _addCategory() async {
    if (_isAddingCategory) return;
    setState(() => _isAddingCategory = true);

    final repository = context.read<CategoriesRepository>();
    final savedCategory = await Navigator.of(context).push<CategoryEntity>(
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

    if (!mounted) return;
    if (savedCategory == null) {
      setState(() => _isAddingCategory = false);
      return;
    }

    await context.read<CategoriesCubit>().refreshCategories();
    if (mounted) {
      setState(() {
        _categoryId = savedCategory.id;
        _isAddingCategory = false;
      });
    }
  }

  void _onSubmit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final price = num.tryParse(_priceController.text.trim());
    final quantity = int.tryParse(_quantityController.text.trim());
    final categoryId = _categoryId;
    if (price == null || quantity == null || categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى التحقق من بيانات المنتج والفئة')),
      );
      return;
    }

    context.read<ProductFormCubit>().submit(
      productId: widget.initialProduct?.id,
      name: _nameController.text,
      description: _descriptionController.text,
      price: price,
      quantity: quantity,
      categoryId: categoryId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProductFormCubit, ProductFormState>(
      listener: (context, state) {
        if (state is ProductFormSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.isEditing
                    ? 'تم تعديل المنتج بنجاح'
                    : 'تمت إضافة المنتج بنجاح',
              ),
            ),
          );
          Navigator.of(context).pop(state.product);
        }
      },
      builder: (context, formState) {
        final isSubmitting = formState is ProductFormSubmitting;
        final failure = formState is ProductFormFailure ? formState : null;
        final categoriesState = context.watch<CategoriesCubit>().state;
        final hasCategories =
            categoriesState is CategoriesLoaded &&
            categoriesState.categories.isNotEmpty;

        return Scaffold(
          appBar: AppBar(
            title: Text(_isEditing ? 'تعديل المنتج' : 'إضافة منتج'),
          ),
          body: SafeArea(
            child: Form(
              key: _formKey,
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsetsDirectional.all(16),
                children: [
                  if (failure != null) ...[
                    _ErrorCard(message: failure.message),
                    const SizedBox(height: 12),
                  ],
                  TextFormField(
                    controller: _nameController,
                    enabled: !isSubmitting,
                    textInputAction: TextInputAction.next,
                    decoration: appInputDecoration(
                      context,
                      labelText: 'اسم المنتج *',
                    ),
                    forceErrorText: failure?.errorForField('name'),
                    onChanged: (_) =>
                        context.read<ProductFormCubit>().clearFailure(),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'يرجى إدخال اسم المنتج'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _descriptionController,
                    enabled: !isSubmitting,
                    maxLines: 3,
                    textInputAction: TextInputAction.next,
                    decoration: appInputDecoration(
                      context,
                      labelText: 'الوصف (اختياري)',
                    ),
                    forceErrorText: failure?.errorForField('description'),
                    onChanged: (_) =>
                        context.read<ProductFormCubit>().clearFailure(),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _priceController,
                    enabled: !isSubmitting,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.next,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    ],
                    decoration: appInputDecoration(
                      context,
                      labelText: 'السعر *',
                    ),
                    forceErrorText: failure?.errorForField('price'),
                    onChanged: (_) =>
                        context.read<ProductFormCubit>().clearFailure(),
                    validator: (value) {
                      final price = num.tryParse(value?.trim() ?? '');
                      if (price == null || !price.isFinite) {
                        return 'يرجى إدخال سعر صحيح';
                      }
                      if (price < 0) return 'السعر لا يمكن أن يكون سالباً';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _quantityController,
                    enabled: !isSubmitting,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: appInputDecoration(
                      context,
                      labelText: 'الكمية *',
                    ),
                    forceErrorText: failure?.errorForField('quantity'),
                    onChanged: (_) =>
                        context.read<ProductFormCubit>().clearFailure(),
                    validator: (value) {
                      final quantity = int.tryParse(value?.trim() ?? '');
                      if (quantity == null) return 'يرجى إدخال كمية صحيحة';
                      if (quantity < 0) {
                        return 'الكمية لا يمكن أن تكون سالبة';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  _categoryInput(
                    context,
                    categoriesState,
                    isSubmitting: isSubmitting,
                    failure: failure,
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: isSubmitting || !hasCategories
                        ? null
                        : _onSubmit,
                    child: isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_isEditing ? 'حفظ التعديلات' : 'إضافة المنتج'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _categoryInput(
    BuildContext context,
    CategoriesState state, {
    required bool isSubmitting,
    required ProductFormFailure? failure,
  }) {
    final categoryError = failure?.errorForField('categoryId');
    return switch (state) {
      CategoriesInitial() || CategoriesLoading() => const Padding(
        padding: EdgeInsetsDirectional.symmetric(vertical: 20),
        child: Center(child: CircularProgressIndicator()),
      ),
      CategoriesError(:final message) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            message,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: isSubmitting
                ? null
                : context.read<CategoriesCubit>().refreshCategories,
            icon: const Icon(Icons.refresh),
            label: const Text('إعادة تحميل الفئات'),
          ),
        ],
      ),
      CategoriesEmpty() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('لا توجد فئات. أضف فئة أولاً لتتمكن من حفظ المنتج.'),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: isSubmitting || _isAddingCategory ? null : _addCategory,
            icon: _isAddingCategory
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.add),
            label: const Text('إضافة فئة'),
          ),
        ],
      ),
      CategoriesLoaded(:final categories) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<String>(
            initialValue:
                categories.any((category) => category.id == _categoryId)
                ? _categoryId
                : null,
            decoration: appInputDecoration(context, labelText: 'الفئة *'),
            forceErrorText: categoryError,
            items: [
              for (final category in categories)
                DropdownMenuItem<String>(
                  value: category.id,
                  child: Text(category.name),
                ),
            ],
            onChanged: isSubmitting
                ? null
                : (categoryId) {
                    setState(() => _categoryId = categoryId);
                    context.read<ProductFormCubit>().clearFailure();
                  },
            validator: (categoryId) =>
                categoryId == null ? 'يرجى اختيار فئة' : null,
          ),
          if (_categoryId != null &&
              !categories.any((category) => category.id == _categoryId)) ...[
            const SizedBox(height: 6),
            const Text(
              'الفئة المرتبطة بهذا المنتج لم تعد متاحة. اختر فئة أخرى.',
            ),
          ],
        ],
      ),
    };
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.errorContainer,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(12),
        child: Text(message, style: TextStyle(color: colors.onErrorContainer)),
      ),
    );
  }
}
