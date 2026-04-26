class UserModel {
  final String id;
  final String phone;
  final String fullName;
  final DateTime? dateOfBirth;
  final String? gender;
  final String? province;
  final String? district;
  final String? email;
  final String? avatarUrl;
  final String role;

  const UserModel({
    required this.id,
    required this.phone,
    required this.fullName,
    this.dateOfBirth,
    this.gender,
    this.province,
    this.district,
    this.email,
    this.avatarUrl,
    this.role = 'patient',
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      phone: json['phone'] as String,
      fullName: json['fullName'] as String,
      dateOfBirth: json['dateOfBirth'] != null
          ? DateTime.parse(json['dateOfBirth'] as String)
          : null,
      gender: json['gender'] as String?,
      province: json['province'] as String?,
      district: json['district'] as String?,
      email: json['email'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      role: json['role'] as String? ?? 'patient',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'phone': phone,
    'fullName': fullName,
    'dateOfBirth': dateOfBirth?.toIso8601String(),
    'gender': gender,
    'province': province,
    'district': district,
    'email': email,
    'avatarUrl': avatarUrl,
    'role': role,
  };
}
