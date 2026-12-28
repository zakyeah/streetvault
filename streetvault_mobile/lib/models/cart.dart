class CartItem {
  final int id;
  final int variantId;
  final int quantity;
  final VariantInfo? variant;

  CartItem({
    required this.id,
    required this.variantId,
    required this.quantity,
    this.variant,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        id: json['id'],
        variantId: json['variant_id'],
        quantity: json['quantity'] ?? 1,
        variant: json['variant'] != null
            ? VariantInfo.fromJson(json['variant'])
            : null,
      );

  double get lineTotal => (variant?.product?.price ?? 0) * quantity;
}

class VariantInfo {
  final int id;
  final String sku;
  final String? size;
  final String? color;
  final int stock;
  final ProductInfo? product;

  VariantInfo({
    required this.id,
    required this.sku,
    this.size,
    this.color,
    required this.stock,
    this.product,
  });

  factory VariantInfo.fromJson(Map<String, dynamic> json) => VariantInfo(
        id: json['id'],
        sku: json['sku'] ?? '',
        size: json['size'],
        color: json['color'],
        stock: json['stock'] ?? 0,
        product: json['product'] != null
            ? ProductInfo.fromJson(json['product'])
            : null,
      );
}

class ProductInfo {
  final int id;
  final String name;
  final double price;
  final String conditionType;
  final List<ImageInfo> images;

  ProductInfo({
    required this.id,
    required this.name,
    required this.price,
    required this.conditionType,
    required this.images,
  });

  factory ProductInfo.fromJson(Map<String, dynamic> json) => ProductInfo(
        id: json['id'],
        name: json['name'] ?? '',
        price: double.parse((json['price'] ?? 0).toString()),
        conditionType: json['condition_type'] ?? 'NEW',
        images: (json['images'] as List? ?? [])
            .map((e) => ImageInfo.fromJson(e))
            .toList(),
      );

  String? get primaryImage {
    if (images.isEmpty) return null;
    final p = images.firstWhere((i) => i.isPrimary, orElse: () => images.first);
    return p.imagePath;
  }
}

class ImageInfo {
  final String imagePath;
  final bool isPrimary;
  ImageInfo({required this.imagePath, required this.isPrimary});
  factory ImageInfo.fromJson(Map<String, dynamic> json) => ImageInfo(
        imagePath: json['image_path'] ?? '',
        isPrimary: json['is_primary'] ?? false,
      );
}