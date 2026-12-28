class Address {
  final int id;
  final String recipientName;
  final String phone;
  final String fullAddress;
  final String city;
  final String province;
  final String postalCode;
  final bool isDefault;

  Address({
    required this.id,
    required this.recipientName,
    required this.phone,
    required this.fullAddress,
    required this.city,
    required this.province,
    required this.postalCode,
    required this.isDefault,
  });

  factory Address.fromJson(Map<String, dynamic> json) => Address(
        id: json['id'],
        recipientName: json['recipient_name'] ?? '',
        phone: json['phone'] ?? '',
        fullAddress: json['full_address'] ?? '',
        city: json['city'] ?? '',
        province: json['province'] ?? '',
        postalCode: json['postal_code'] ?? '',
        isDefault: json['is_default'] ?? false,
      );
}