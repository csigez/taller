enum AccountType { checking, cash, creditCard, savings }

class Account {
  final String id;
  final String name;
  final AccountType type;

  const Account({
    required this.id,
    required this.name,
    required this.type,
  });

  @override
  bool operator ==(Object other) =>
      other is Account &&
      id == other.id &&
      name == other.name &&
      type == other.type;

  @override
  int get hashCode => Object.hash(id, name, type);
}
