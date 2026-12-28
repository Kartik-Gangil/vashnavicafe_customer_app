class RegistrationDraft {
  const RegistrationDraft({
    required this.phone,
    this.name,
    this.email,
  });
  final String phone;
  final String? name;
  final String? email;

  factory RegistrationDraft.fromJson(Map<String, dynamic> json) => RegistrationDraft(
        phone: json['phone'] as String,
        name: json['name'] as String?,
        email: json['email'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'phone': phone,
        'name': name,
        'email': email,
      };
}
