import 'package:customer_app/data/models/customer_api_models.dart';

class Session {
  const Session({
    this.id,
    required this.phone,
    required this.name,
    required this.email,
    this.dob,
    this.gender,
    this.isActive = true,
  });

  final String? id;
  final String phone;
  final String name;
  final String? email;
  final String? dob;
  final String? gender;
  final bool isActive;

  Session copyWith({
    String? id,
    String? phone,
    String? name,
    String? email,
    bool clearEmail = false,
    String? dob,
    bool clearDob = false,
    String? gender,
    bool clearGender = false,
    bool? isActive,
  }) {
    return Session(
      id: id ?? this.id,
      phone: phone ?? this.phone,
      name: name ?? this.name,
      email: clearEmail ? null : (email ?? this.email),
      dob: clearDob ? null : (dob ?? this.dob),
      gender: clearGender ? null : (gender ?? this.gender),
      isActive: isActive ?? this.isActive,
    );
  }

  factory Session.fromApiCustomer(CustomerSummaryDto dto) => Session(
        id: dto.id.isNotEmpty ? dto.id : null,
        phone: dto.phone,
        name: dto.name ?? '',
        email: dto.email,
      );

  factory Session.fromApiProfile(
    CustomerProfileDto dto, {
    String? dob,
    String? gender,
  }) =>
      Session(
        id: dto.id.isNotEmpty ? dto.id : null,
        phone: dto.phone,
        name: dto.name ?? '',
        email: dto.email,
        dob: dob,
        gender: gender,
        isActive: dto.isActive,
      );

  factory Session.fromJson(Map<String, dynamic> json) => Session(
        id: json['id'] as String?,
        phone: (json['phone'] as String?) ?? '',
        name: (json['name'] as String?) ?? '',
        email: json['email'] as String?,
        dob: json['dob'] as String?,
        gender: json['gender'] as String?,
        isActive: (json['isActive'] as bool?) ?? true,
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'phone': phone,
        'name': name,
        'email': email,
        if (dob != null) 'dob': dob,
        if (gender != null) 'gender': gender,
        'isActive': isActive,
      };
}
