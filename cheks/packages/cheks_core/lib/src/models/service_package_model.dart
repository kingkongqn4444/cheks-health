class ServicePackageModel {
  final String id;
  final String nameVi;
  final String? descriptionVi;
  final String? category;
  final double price;
  final int durationMinutes;
  final List<PackageTestModel> tests;

  const ServicePackageModel({
    required this.id,
    required this.nameVi,
    this.descriptionVi,
    this.category,
    required this.price,
    this.durationMinutes = 30,
    this.tests = const [],
  });

  factory ServicePackageModel.fromJson(Map<String, dynamic> json) {
    return ServicePackageModel(
      id: json['id'] as String,
      nameVi: json['nameVi'] as String,
      descriptionVi: json['descriptionVi'] as String?,
      category: json['category'] as String?,
      price: (json['price'] as num).toDouble(),
      durationMinutes: json['durationMinutes'] as int? ?? 30,
      tests: (json['tests'] as List<dynamic>?)
          ?.map((e) => PackageTestModel.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
    );
  }

  String get formattedPrice {
    final formatted = price.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
    return '${formatted}đ';
  }
}

class PackageTestModel {
  final String id;
  final String testNameVi;
  final String? descriptionVi;

  const PackageTestModel({
    required this.id,
    required this.testNameVi,
    this.descriptionVi,
  });

  factory PackageTestModel.fromJson(Map<String, dynamic> json) {
    return PackageTestModel(
      id: json['id'] as String,
      testNameVi: json['testNameVi'] as String,
      descriptionVi: json['descriptionVi'] as String?,
    );
  }
}
