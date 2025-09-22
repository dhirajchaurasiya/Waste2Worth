class MarketplaceItem {
  final String id;
  final String sellerId;
  final String sellerName;
  final String sellerPhone;
  final String address;
  final double weight; // in kg
  final double? pricePerKg;
  final double? latitude;
  final double? longitude;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final MarketplaceItemStatus status;

  const MarketplaceItem({
    required this.id,
    required this.sellerId,
    required this.sellerName,
    required this.sellerPhone,
    required this.address,
    required this.weight,
    this.pricePerKg,
    this.latitude,
    this.longitude,
    required this.createdAt,
    this.updatedAt,
    this.status = MarketplaceItemStatus.available,
  });

  factory MarketplaceItem.fromMap(Map<String, dynamic> map, String documentId) {
    return MarketplaceItem(
      id: documentId,
      sellerId: map['sellerId'] ?? '',
      sellerName: map['sellerName'] ?? '',
      sellerPhone: map['sellerPhone'] ?? '',
      address: map['address'] ?? '',
      weight: (map['weight'] ?? 0).toDouble(),
      pricePerKg: map['pricePerKg']?.toDouble(),
      latitude: map['latitude']?.toDouble(),
      longitude: map['longitude']?.toDouble(),
      createdAt: map['createdAt'] is DateTime
          ? map['createdAt'] as DateTime
          : map['createdAt']?.toDate() ?? DateTime.now(),
      updatedAt: map['updatedAt'] is DateTime
          ? map['updatedAt'] as DateTime
          : map['updatedAt']?.toDate(),
      status: MarketplaceItemStatus.values.firstWhere(
        (status) => status.name == map['status'],
        orElse: () => MarketplaceItemStatus.available,
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'sellerId': sellerId,
      'sellerName': sellerName,
      'sellerPhone': sellerPhone,
      'address': address,
      'weight': weight,
      'pricePerKg': pricePerKg,
      'latitude': latitude,
      'longitude': longitude,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'status': status.name,
    };
  }

  MarketplaceItem copyWith({
    String? id,
    String? sellerId,
    String? sellerName,
    String? sellerPhone,
    String? address,
    double? weight,
    double? pricePerKg,
    double? latitude,
    double? longitude,
    DateTime? createdAt,
    DateTime? updatedAt,
    MarketplaceItemStatus? status,
  }) {
    return MarketplaceItem(
      id: id ?? this.id,
      sellerId: sellerId ?? this.sellerId,
      sellerName: sellerName ?? this.sellerName,
      sellerPhone: sellerPhone ?? this.sellerPhone,
      address: address ?? this.address,
      weight: weight ?? this.weight,
      pricePerKg: pricePerKg ?? this.pricePerKg,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      status: status ?? this.status,
    );
  }
}

enum MarketplaceItemStatus {
  available,
  reserved,
  sold,
  expired,
}
