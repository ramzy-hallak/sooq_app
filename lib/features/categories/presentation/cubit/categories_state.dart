import '../../domain/entities/category_entity.dart';

sealed class CategoriesState {
  const CategoriesState();
}

class CategoriesInitial extends CategoriesState {
  const CategoriesInitial();
}

class CategoriesLoading extends CategoriesState {
  const CategoriesLoading();
}

class CategoriesLoaded extends CategoriesState {
  const CategoriesLoaded(this.categories);
  final List<CategoryEntity> categories;
}

class CategoriesEmpty extends CategoriesState {
  const CategoriesEmpty();
}

class CategoriesError extends CategoriesState {
  const CategoriesError(this.message);
  final String message;
}
