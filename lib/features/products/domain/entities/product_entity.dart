class ProductEntity {
  const ProductEntity({
    required this.id,
    required this.name,
    required this.price,
    required this.quantity,
    this.categoryId,
    this.categoryName,
    this.description,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final String price;
  final int quantity;
  final String? categoryId;
  final String? categoryName;
  final String? description;
  final DateTime? createdAt;
  final DateTime? updatedAt;
}
