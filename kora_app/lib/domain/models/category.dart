class Category {
  const Category({
    required this.id,
    required this.name,
    this.iconName = 'category',
    this.colorHex = 0xFF64748B,
    this.keywords = const [],
    this.isDefault = false,
    this.sortOrder = 0,
    this.active = true,
  });

  final String id;
  final String name;
  final String iconName;
  final int colorHex;
  final List<String> keywords;
  final bool isDefault;
  final int sortOrder;
  final bool active;

  Category copyWith({
    String? id,
    String? name,
    String? iconName,
    int? colorHex,
    List<String>? keywords,
    bool? isDefault,
    int? sortOrder,
    bool? active,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      iconName: iconName ?? this.iconName,
      colorHex: colorHex ?? this.colorHex,
      keywords: keywords ?? this.keywords,
      isDefault: isDefault ?? this.isDefault,
      sortOrder: sortOrder ?? this.sortOrder,
      active: active ?? this.active,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'iconName': iconName,
        'colorHex': colorHex,
        'keywords': keywords,
        'isDefault': isDefault,
        'sortOrder': sortOrder,
        'active': active,
      };

  factory Category.fromMap(Map<String, dynamic> map, {String? id}) {
    return Category(
      id: id ?? (map['id'] as String? ?? ''),
      name: map['name'] as String? ?? '',
      iconName: map['iconName'] as String? ?? 'category',
      colorHex: (map['colorHex'] as num?)?.toInt() ?? 0xFF64748B,
      keywords: List<String>.from(map['keywords'] ?? const []),
      isDefault: map['isDefault'] as bool? ?? false,
      sortOrder: (map['sortOrder'] as num?)?.toInt() ?? 0,
      active: map['active'] as bool? ?? true,
    );
  }
}
