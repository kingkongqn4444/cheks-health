import 'service_package_model.dart';
import 'family_member_model.dart';

enum BookingStatus {
  pending('pending', 'Chờ xác nhận'),
  confirmed('confirmed', 'Đã xác nhận'),
  arriving('arriving', 'Đang đến'),
  sampling('sampling', 'Đang lấy mẫu'),
  completed('completed', 'Hoàn thành'),
  cancelled('cancelled', 'Đã hủy');

  const BookingStatus(this.apiValue, this.labelVi);
  final String apiValue;
  final String labelVi;

  static BookingStatus fromApi(String value) {
    return BookingStatus.values.firstWhere((e) => e.apiValue == value);
  }

  bool get isActive => this != cancelled && this != completed;
}

class BookingModel {
  final String id;
  final String userId;
  final String? familyMemberId;
  final String packageId;
  final String? technicianId;
  final Map<String, dynamic> addressSnapshot;
  final DateTime scheduledDate;
  final String timeSlot;
  final BookingStatus status;
  final String? noteForTechnician;
  final double totalPrice;
  final DateTime createdAt;
  final ServicePackageModel? package;
  final FamilyMemberModel? familyMember;

  const BookingModel({
    required this.id,
    required this.userId,
    this.familyMemberId,
    required this.packageId,
    this.technicianId,
    required this.addressSnapshot,
    required this.scheduledDate,
    required this.timeSlot,
    required this.status,
    this.noteForTechnician,
    required this.totalPrice,
    required this.createdAt,
    this.package,
    this.familyMember,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      familyMemberId: json['familyMemberId'] as String?,
      packageId: json['packageId'] as String,
      technicianId: json['technicianId'] as String?,
      addressSnapshot: Map<String, dynamic>.from(json['addressSnapshot'] as Map),
      scheduledDate: DateTime.parse(json['scheduledDate'] as String),
      timeSlot: json['timeSlot'] as String,
      status: BookingStatus.fromApi(json['status'] as String),
      noteForTechnician: json['noteForTechnician'] as String?,
      totalPrice: (json['totalPrice'] as num).toDouble(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      package: json['package'] != null
          ? ServicePackageModel.fromJson(json['package'] as Map<String, dynamic>)
          : null,
      familyMember: json['familyMember'] != null
          ? FamilyMemberModel.fromJson(json['familyMember'] as Map<String, dynamic>)
          : null,
    );
  }

  String get addressDisplay => addressSnapshot['addressLine'] as String? ?? '';

  String get formattedPrice {
    final formatted = totalPrice.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
    return '${formatted}đ';
  }
}
