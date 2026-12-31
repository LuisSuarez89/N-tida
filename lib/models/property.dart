class Property {
  const Property({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.propertyType,
    required this.area,
    required this.bedrooms,
    required this.bathrooms,
    this.addressDetails = '',
  });

  final String id;
  final String name;
  final String address;
  final String addressDetails;
  final String city;
  final String propertyType;
  final int area;
  final int bedrooms;
  final int bathrooms;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'address': address,
    'addressDetails': addressDetails,
    'city': city,
    'propertyType': propertyType,
    'area': area,
    'bedrooms': bedrooms,
    'bathrooms': bathrooms,
  };

  factory Property.fromJson(Map<String, dynamic> json) => Property(
    id: json['id'] as String,
    name: json['name'] as String,
    address: json['address'] as String,
    addressDetails: json['addressDetails'] as String? ?? '',
    city: json['city'] as String,
    propertyType: json['propertyType'] as String,
    area: json['area'] as int,
    bedrooms: json['bedrooms'] as int,
    bathrooms: json['bathrooms'] as int,
  );
}
