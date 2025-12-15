class Car {
  final String id;
  final String brand;
  final String model;
  final int year;
  final double pricePerDay;
  final String imageUrl;
  final bool available;

  Car({
    required this.id,
    required this.brand,
    required this.model,
    required this.year,
    required this.pricePerDay,
    required this.imageUrl,
    this.available = true,
  });

  Car copyWith({
    String? id,
    String? brand,
    String? model,
    int? year,
    double? pricePerDay,
    String? imageUrl,
    bool? available,
  }) {
    return Car(
      id: id ?? this.id,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      year: year ?? this.year,
      pricePerDay: pricePerDay ?? this.pricePerDay,
      imageUrl: imageUrl ?? this.imageUrl,
      available: available ?? this.available,
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "brand": brand,
        "model": model,
        "year": year,
        "pricePerDay": pricePerDay,
        "imageUrl": imageUrl,
        "available": available,
      };

  factory Car.fromJson(Map<String, dynamic> json) => Car(
        id: json["id"],
        brand: json["brand"],
        model: json["model"],
        year: json["year"],
        pricePerDay: json["pricePerDay"].toDouble(),
        imageUrl: json["imageUrl"],
        available: json["available"] ?? true,
      );
}
