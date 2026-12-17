import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_input_decoration.dart';

import '../../domain/entities/category_entity.dart';
import '../cubit/category_form_cubit.dart';
import '../cubit/category_form_state.dart';

class CategoryFormPage extends StatefulWidget {
  const CategoryFormPage({super.key, this.initialCategory});

  /// إذا كانت null فالنموذج في وضع الإضافة، وإلا ففي وضع التعديل
  final CategoryEntity? initialCategory;

  @override
  State<CategoryFormPage> createState() => _CategoryFormPageState();
}

class _CategoryFormPageState extends State<CategoryFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;

  bool get _isEditing => widget.initialCategory != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.initialCategory?.name ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.initialCategory?.description ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _onSubmit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    context.read<CategoryFormCubit>().submit(
      categoryId: widget.initialCategory?.id,
      name: _nameController.text,
      description: _descriptionController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CategoryFormCubit, CategoryFormState>(
      listener: (context, state) {
        if (state is CategoryFormSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.isEditing
                    ? 'تم تعديل الفئة بنجاح'
                    : 'تمت إضافة الفئة بنجاح',
              ),
            ),
          );
          Navigator.of(context).pop(state.category);
        }
      },
      builder: (context, state) {
        final isSubmitting = state is CategoryFormSubmitting;
        final failure = state is CategoryFormFailure ? state : null;
        final nameServerError = failure?.errorForField('name');
        final descriptionServerError = failure?.errorForField('description');

        return Scaffold(
          appBar: AppBar(title: Text(_isEditing ? 'تعديل الفئة' : 'إضافة فئة')),
          body: SafeArea(
            child: Form(
              key: _formKey,
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsetsDirectional.all(16),
                children: [
                  if (failure != null &&
                      nameServerError == null &&
                      descriptionServerError == null) ...[
                    Card(
                      color: Theme.of(context).colorScheme.errorContainer,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.all(12),
                        child: Text(
                          failure.message,
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onErrorContainer,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextFormField(
                    controller: _nameController,
                    enabled: !isSubmitting,
                    textInputAction: TextInputAction.next,
                    decoration: appInputDecoration(
                      context,
                      labelText: 'اسم الفئة *',
                      hintText: 'مثال: Accessories',
                    ),
                    forceErrorText: nameServerError,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'يرجى إدخال اسم الفئة';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descriptionController,
                    enabled: !isSubmitting,
                    maxLines: 3,
                    textInputAction: TextInputAction.done,
                    decoration: appInputDecoration(
                      context,
                      labelText: 'الوصف (اختياري)',
                      hintText: 'مثال: Useful accessories',
                    ),
                    forceErrorText: descriptionServerError,
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: isSubmitting ? null : _onSubmit,
                    child: isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_isEditing ? 'حفظ التعديلات' : 'إضافة الفئة'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
