class ProductDto {
  String sku;
  double pricePf;
  String id;
  String name;
  String description;
  bool hasParciality;
  String imgUrl;

  ProductDto({
    required this.sku,
    required this.pricePf,
    required this.id,
    required this.name,
    required this.description,
    required this.hasParciality,
    required this.imgUrl,
  });

  factory ProductDto.fromJson(Map<String, dynamic> json) {
    final rawPrice = json['price_pf'] ?? json['price'] ?? 0;

    return ProductDto(
      sku: json["sku"]?.toString() ?? '',
      pricePf: rawPrice is num
          ? rawPrice.toDouble()
          : double.tryParse(rawPrice.toString()) ?? 0,
      id: json["id"]?.toString() ?? '',
      name: json["name"]?.toString() ?? '',
      description: json["description"]?.toString() ?? '',
      hasParciality: json["has_parciality"] as bool? ?? false,
      imgUrl: json["img_url"]?.toString() ?? '',
    );
  }
}
