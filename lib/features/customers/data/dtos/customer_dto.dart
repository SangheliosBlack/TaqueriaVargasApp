class CustomerDto {
  String id;
  String fullName;
  String phone;
  String email;
  String customerCode;
  String address;
  String references;
  int loyaltyPoints;
  DateTime createdAt;

  CustomerDto(
      {required this.id,
      required this.fullName,
      required this.phone,
      required this.email,
      required this.customerCode,
      required this.address,
      required this.references,
      required this.loyaltyPoints,
      required this.createdAt});

  factory CustomerDto.fromJson(Map<String, dynamic> json) => CustomerDto(
        id: json["id"]?.toString() ?? "",
        fullName:
            json["nombre"]?.toString() ?? json["full_name"]?.toString() ?? "",
        phone: json["numero"]?.toString() ?? json["phone"]?.toString() ?? "",
        email: json["correo"]?.toString() ?? json["email"]?.toString() ?? "",
        customerCode: json["customerCode"]?.toString() ?? "",
        address: json["dom_1"]?.toString() ?? json["address"]?.toString() ?? "",
        references: json["contacto"]?.toString() ??
            json["references"]?.toString() ??
            "",
        loyaltyPoints: (json["loyaltyPoints"] as num?)?.toInt() ?? 0,
        createdAt: DateTime.tryParse(json["createdAt"]?.toString() ?? "") ??
            DateTime.now(),
      );
}
