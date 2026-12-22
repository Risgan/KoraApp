enum MemberProfile {
  johnRueda(
    id: 'john_rueda',
    displayName: 'John Rueda',
    firstName: 'John',
    initials: 'JR',
  ),
  lauraCelemin(
    id: 'laura_celemin',
    displayName: 'Laura Celemín',
    firstName: 'Laura',
    initials: 'LC',
  );

  const MemberProfile({
    required this.id,
    required this.displayName,
    required this.firstName,
    required this.initials,
  });

  final String id;
  final String displayName;
  final String firstName;
  final String initials;

  static MemberProfile? fromId(String? id) {
    for (final m in values) {
      if (m.id == id) return m;
    }
    return null;
  }
}
