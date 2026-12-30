class UserProfile {
  const UserProfile({
    required this.firstName,
    required this.lastName,
    required this.email,
    this.documentType = 'Cédula de ciudadanía',
    this.documentNumber = '',
    this.phone = '',
  });

  final String firstName;
  final String lastName;
  final String email;
  final String documentType;
  final String documentNumber;
  final String phone;

  String get fullName => '$firstName $lastName'.trim();
}
