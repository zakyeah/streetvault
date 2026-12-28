class Product {
  final int id;
  final String name;
  final String slug;
  final String? brand;
  final String? description;
  final double price;
  final String conditionType;
  final String? conditionGrade;
  final String? conditionNote;
  final bool isFeatured;
  final bool isActive;
  final CategoryInfo? category;
  final List<ProductImage> images;
  final List<ProductVariant> variants;

  Product({
    required this.id,
    required this.name,
    required this.slug,
    this.brand,
    this.description,
    required this.price,
    required this.conditionType,
    this.conditionGrade,
    this.conditionNote,
    required this.isFeatured,
    required this.isActive,
    this.category,
    required this.images,
    required this.variants,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'],
        name: json['name'] ?? '',
        slug: json['slug'] ?? '',
        brand: json['brand'],
        description: json['description'],
        price: double.parse((json['price'] ?? 0).toString()),
        conditionType: json['condition_type'] ?? 'NEW',
        conditionGrade: json['condition_grade'],
        conditionNote: json['condition_note'],
        isFeatured: json['is_featured'] ?? false,
        isActive: json['is_active'] ?? true,
        category: json['category'] != null
            ? CategoryInfo.fromJson(json['category'])
            : null,
        images: (json['images'] as List? ?? [])
            .map((e) => ProductImage.fromJson(e))
            .toList(),
        variants: (json['variants'] as List? ?? [])
            .map((e) => ProductVariant.fromJson(e))
            .toList(),
      );

  String? get primaryImage {
    if (images.isEmpty) return null;
    final primary = images.firstWhere(
      (i) => i.isPrimary,
      orElse: () => images.first,
    );
    return primary.imagePath;
  }

  int get totalStock => variants.fold(0, (sum, v) => sum + v.stock);
}

class CategoryInfo {
  final int id;
  final String name;
  final String slug;
  CategoryInfo({required this.id, required this.name, required this.slug});
  factory CategoryInfo.fromJson(Map<String, dynamic> json) => CategoryInfo(
        id: json['id'],
        name: json['name'] ?? '',
        slug: json['slug'] ?? '',
      );
}

class ProductImage {
  final int id;
  final String imagePath;
  final bool isPrimary;
  ProductImage({required this.id, required this.imagePath, required this.isPrimary});
  factory ProductImage.fromJson(Map<String, dynamic> json) => ProductImage(
        id: json['id'],
        imagePath: json['image_path'] ?? '',
        isPrimary: json['is_primary'] ?? false,
      );
}

class ProductVariant {
  final int id;
  final String sku;
  final String? size;
  final String? color;
  final int stock;
  ProductVariant({
    required this.id,
    required this.sku,
    this.size,
    this.color,
    required this.stock,
  });
  factory ProductVariant.fromJson(Map<String, dynamic> json) => ProductVariant(
        id: json['id'],
        sku: json['sku'] ?? '',
        size: json['size'],
        color: json['color'],
        stock: json['stock'] ?? 0,
      );
}