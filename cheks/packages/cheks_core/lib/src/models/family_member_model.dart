class FamilyMemberModel {
  final String id;
  final String ownerId;
  final String fullName;
  final String? relationship;
  final DateTime? dateOfBirth;
  final String? gender;
  final double? heightCm;
  final double? weightKg;
  final List<String> medicalConditions;
  final List<String> allergies;
  final List<String> medications;
  final String? avatarUrl;

  const FamilyMemberModel({
    required this.id,
    required this.ownerId,
    required this.fullName,
    this.relationship,
    this.dateOfBirth,
    this.gender,
    this.heightCm,
    this.weightKg,
    this.medicalConditions = const [],
    this.allergies = const [],
    this.medications = const [],
    this.avatarUrl,
  });

  factory FamilyMemberModel.fromJson(Map<String, dynamic> json) {
    return FamilyMemberModel(
      id: json['id'] as String,
      ownerId: json['ownerId'] as String,
      fullName: json['fullName'] as String,
      relationship: json['relationship'] as String?,
      dateOfBirth: json['dateOfBirth'] != null ? DateTime.parse(json['dateOfBirth'] as String) : null,
      gender: json['gender'] as String?,
      heightCm: (json['heightCm'] as num?)?.toDouble(),
      weightKg: (json['weightKg'] as num?)?.toDouble(),
      medicalConditions: (json['medicalConditions'] as List<dynamic>?)?.cast<String>() ?? [],
      allergies: (json['allergies'] as List<dynamic>?)?.cast<String>() ?? [],
      medications: (json['medications'] as List<dynamic>?)?.cast<String>() ?? [],
      avatarUrl: json['avatarUrl'] as String?,
    );
  }

  String get relationshipVi {
    switch (relationship) {
      case 'spouse': return 'Vợ/Chồng';
      case 'child': return 'Con';
      case 'parent': return 'Bố/Mẹ';
      case 'sibling': return 'Anh/Chị/Em';
      default: return relationship ?? 'Khác';
    }
  }
}
