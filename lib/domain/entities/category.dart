class Category {
  final String id;
  final String name;
  final String? groupName;

  const Category({
    required this.id,
    required this.name,
    this.groupName,
  });

  @override
  bool operator ==(Object other) =>
      other is Category &&
      id == other.id &&
      name == other.name &&
      groupName == other.groupName;

  @override
  int get hashCode => Object.hash(id, name, groupName);
}
