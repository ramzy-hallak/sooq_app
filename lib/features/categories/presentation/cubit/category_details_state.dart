import '../../domain/entities/category_entity.dart';

sealed class CategoryDetailsState {
  const CategoryDetailsState();
}

class CategoryDetailsInitial extends CategoryDetailsState {
  const CategoryDetailsInitial();
}

class CategoryDetailsLoading extends CategoryDetailsState {
  const CategoryDetailsLoading();
}

class CategoryDetailsLoaded extends CategoryDetailsState {
  const CategoryDetailsLoaded(this.category);

  final CategoryEntity category;
}

class CategoryDetailsNotFound extends CategoryDetailsState {
  const CategoryDetailsNotFound(this.message);

  final String message;
}

class CategoryDetailsError extends CategoryDetailsState {
  const CategoryDetailsError(this.message);

  final String message;
}
