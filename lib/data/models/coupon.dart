class Coupon {
  const Coupon({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.code,
    required this.color,
    required this.emoji,
  });
  final String id;
  final String title;
  final String subtitle;
  final String code;
  final String color;
  final String emoji;

  factory Coupon.fromJson(Map<String, dynamic> json) => Coupon(
        id: json['id'] as String,
        title: json['title'] as String,
        subtitle: json['subtitle'] as String,
        code: json['code'] as String,
        color: json['color'] as String,
        emoji: json['emoji'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'code': code,
        'color': color,
        'emoji': emoji,
      };
}
