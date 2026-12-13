import '../../domain/entities/category_entity.dart';

class CategoryModel extends CategoryEntity {
  const CategoryModel({required super.id, required super.name});

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final rawName = json['name'] ?? json['title'] ?? '';
    return CategoryModel(id: '${json['id'] ?? ''}', name: '$rawName');
  }
}
