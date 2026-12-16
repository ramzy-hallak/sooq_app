import '../../domain/entities/product_entity.dart';

class ProductModel extends ProductEntity {
  const ProductModel({
    required super.id,
    required super.name,
    required super.price,
    required super.quantity,
    super.categoryId,
    super.categoryName,
    super.description,
    super.createdAt,
    super.updatedAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final category = json['category'];
    String? catId;
    String? catName;

    if (category is Map<String, dynamic>) {
      catId = (category['id'] ?? category['_id'])?.toString();
      final rawCatName = (category['name'] ?? category['title'])
          ?.toString()
          .trim();
      if (rawCatName != null && rawCatName.isNotEmpty) {
        catName = rawCatName;
      }
    } else {
      catId = (json['categoryId'] ?? json['category_id'])?.toString();
      final rawCatName = (json['categoryName'] ?? json['category_name'])
          ?.toString()
          .trim();
      if (rawCatName != null && rawCatName.isNotEmpty) {
        catName = rawCatName;
      }
    }

    final rawQty = json['quantity'] ?? json['stock'] ?? 0;
    final qty = rawQty is int
        ? rawQty
        : (rawQty is num
              ? rawQty.toInt()
              : (int.tryParse(rawQty.toString().trim()) ?? 0));

    final rawPrice = json['price'];
    final priceText = rawPrice == null ? '' : rawPrice.toString().trim();

    final rawDesc = json['description'];
    final descText = rawDesc == null ? null : rawDesc.toString();

    return ProductModel(
      id: (json['id'] ?? json['_id'] ?? '').toString().trim(),
      name: (json['name'] ?? json['title'] ?? '').toString().trim(),
      price: priceText,
      quantity: qty,
      categoryId: catId,
      categoryName: catName,
      description: descText,
      createdAt: _toDate(json['createdAt'] ?? json['created_at']),
      updatedAt: _toDate(json['updatedAt'] ?? json['updated_at']),
    );
  }
  Map<String, dynamic> toWriteJson() {
    final trimmedDesc = description?.trim();
    final trimmedPrice = price.trim();
    final num? numericPrice = num.tryParse(trimmedPrice);

    return <String, dynamic>{
      'name': name.trim(),
      'price': numericPrice ?? trimmedPrice,
      'quantity': quantity,
      if (categoryId != null && categoryId!.trim().isNotEmpty)
        'categoryId': categoryId!.trim(),
      if (trimmedDesc != null && trimmedDesc.isNotEmpty)
        'description': trimmedDesc,
    };
  }

  static DateTime? _toDate(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    return DateTime.tryParse(v.toString().trim());
  }
}
