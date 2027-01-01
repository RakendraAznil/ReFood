import 'dart:typed_data';

class TenantFood {
  const TenantFood({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
    this.storeName,
    this.imageBytes,
  });

  final int id;
  final String name;
  final int price;
  final int stock;
  final String? storeName;
  final Uint8List? imageBytes;

  TenantFood copyWith({
    String? name,
    int? price,
    int? stock,
    String? storeName,
    Uint8List? imageBytes,
    bool clearImage = false,
  }) {
    return TenantFood(
      id: id,
      name: name ?? this.name,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      storeName: storeName ?? this.storeName,
      imageBytes: clearImage ? null : imageBytes ?? this.imageBytes,
    );
  }
}
