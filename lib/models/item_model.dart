class ApiItem {
  final int id;
  final String title;
  final String category;
  final String brand;
  final String description;
  final String imageUrl;
  final List<String> images;
  final double priceUsd;
  final double discountPercentage;
  final double rating;
  final int reviewsCount;
  final int stock;
  final String sku;
  final String warrantyInfo;
  final String shippingInfo;
  final double weight;
  final String returnPolicy;

  ApiItem({
    required this.id,
    required this.title,
    required this.category,
    required this.brand,
    required this.description,
    required this.imageUrl,
    required this.images,
    required this.priceUsd,
    required this.discountPercentage,
    required this.rating,
    required this.reviewsCount,
    required this.stock,
    required this.sku,
    required this.warrantyInfo,
    required this.shippingInfo,
    required this.weight,
    required this.returnPolicy,
  });

  int get priceIdr {
    final raw = priceUsd * 15500;
    return ((raw / 1000).round() * 1000);
  }

  String get formattedPriceIdr => formatRupiah(priceIdr);

  static String formatRupiah(int amount) {
    final str = amount.toString();
    final buffer = StringBuffer();
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      buffer.write(str[i]);
      count++;
      if (count % 3 == 0 && i != 0) {
        buffer.write('.');
      }
    }
    return 'Rp ${buffer.toString().split('').reversed.join()}';
  }

  String get formattedCategory {
    if (category.isEmpty) return 'Umum';
    return category
        .split('-')
        .map((w) => w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : '')
        .join(' ');
  }

  factory ApiItem.fromJson(Map<String, dynamic> json) {
    final rawImages = (json['images'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .where((e) => e.isNotEmpty)
            .toList() ??
        [];
    final thumb = (json['thumbnail'] ?? '').toString();
    if (rawImages.isEmpty && thumb.isNotEmpty) {
      rawImages.add(thumb);
    }

    final reviewsList = (json['reviews'] as List<dynamic>?) ?? [];

    return ApiItem(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'Produk Tanpa Nama',
      category: json['category'] ?? 'beauty',
      brand: (json['brand'] ?? 'Pesona Choice').toString(),
      description: json['description'] ?? 'Tidak ada deskripsi produk.',
      imageUrl: thumb,
      images: rawImages,
      priceUsd: (json['price'] as num?)?.toDouble() ?? 0.0,
      discountPercentage:
          (json['discountPercentage'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewsCount: reviewsList.isNotEmpty ? reviewsList.length * 24 : 128,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      sku: (json['sku'] ?? 'PSN-${json['id'] ?? 100}').toString(),
      warrantyInfo:
          (json['warrantyInformation'] ?? 'Cruelty-Free & Original').toString(),
      shippingInfo:
          (json['shippingInformation'] ?? '1-2 Hari Kerja').toString(),
      weight: (json['weight'] as num?)?.toDouble() ?? 12.0,
      returnPolicy: (json['returnPolicy'] ?? 'Garansi 30 Hari').toString(),
    );
  }
}

class OrderRecord {
  final String orderId;
  final ApiItem item;
  final int quantity;
  final int totalAmount;
  final String paymentMethod; // BRI, BNI, BCA, QRIS
  final String paymentTitle; // BRI Virtual Account, BNI Virtual Account, BCA Virtual Account, QRIS Instan
  final String paymentCode; // 16-digit VA atau kode referensi QRIS
  final String shippingAddress;
  final DateTime createdAt;
  bool isPaid;
  DateTime? paidAt;

  OrderRecord({
    required this.orderId,
    required this.item,
    required this.quantity,
    required this.totalAmount,
    required this.paymentMethod,
    required this.paymentTitle,
    required this.paymentCode,
    required this.shippingAddress,
    required this.createdAt,
    this.isPaid = false,
    this.paidAt,
  });
}
