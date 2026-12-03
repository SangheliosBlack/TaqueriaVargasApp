class CreateCustomerRequestDto {
  String fullName;
  String phone;
  String email;
  String address;
  String references;

  CreateCustomerRequestDto(
      {required this.fullName,
      required this.phone,
      required this.email,
      required this.address,
      required this.references});

  Map<String, dynamic> toJson() => {
        "nombre": fullName,
        "numero": phone,
        "correo": email,
        "dom_1": address,
        "contacto": references,
      };
}
