class ProductEntity {
  const ProductEntity({
    required this.id,
    required this.name,
    required this.price,
    required this.quantity,
    this.description,
    this.categoryId,
    this.imageUrl,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final String price;
  final int quantity;
  final String? description;
  final String? categoryId;
  final String? imageUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;
}
