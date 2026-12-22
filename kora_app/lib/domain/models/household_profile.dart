class HouseholdProfile {
  const HouseholdProfile({
    this.id = 'kora_hogar',
    this.name = 'Hogar Forero Celemín',
    this.currency = 'COP',
    this.members = const ['john_rueda', 'laura_celemin'],
    this.createdAt = 0,
    this.updatedAt = 0,
  });

  final String id;
  final String name;
  final String currency;
  final List<String> members;
  final int createdAt;
  final int updatedAt;

  HouseholdProfile copyWith({
    String? id,
    String? name,
    String? currency,
    List<String>? members,
    int? createdAt,
    int? updatedAt,
  }) {
    return HouseholdProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      currency: currency ?? this.currency,
      members: members ?? this.members,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'currency': currency,
        'members': members,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  factory HouseholdProfile.fromMap(Map<String, dynamic> map, {String? id}) {
    return HouseholdProfile(
      id: id ?? (map['id'] as String? ?? 'kora_hogar'),
      name: map['name'] as String? ?? 'Hogar Forero Celemín',
      currency: map['currency'] as String? ?? 'COP',
      members: List<String>.from(
        map['members'] ?? const ['john_rueda', 'laura_celemin'],
      ),
      createdAt: (map['createdAt'] as num?)?.toInt() ?? 0,
      updatedAt: (map['updatedAt'] as num?)?.toInt() ?? 0,
    );
  }
}
