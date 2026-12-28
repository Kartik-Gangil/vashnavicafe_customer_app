class Category {
  const Category({
    required this.id,
    required this.name,
    required this.itemCount,
    required this.emoji,
  });
  final String id;
  final String name;
  final int itemCount;
  final String emoji;

  factory Category.fromJson(Map<String, dynamic> json) => Category(
        id: json['id'] as String,
        name: json['name'] as String,
        itemCount: json['itemCount'] as int,
        emoji: json['emoji'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'itemCount': itemCount,
        'emoji': emoji,
      };
}
