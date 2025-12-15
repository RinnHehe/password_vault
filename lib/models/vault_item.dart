class VaultItem {
  final int? id;
  final String title;
  final String? username;
  final String passwordEncrypted;
  final String? notes;
  final String createdAt;

  VaultItem({
    this.id,
    required this.title,
    this.username,
    required this.passwordEncrypted,
    this.notes,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'username': username,
      'password_encrypted': passwordEncrypted,
      'notes': notes,
      'created_at': createdAt,
    };
  }

  factory VaultItem.fromMap(Map<String, dynamic> map) {
    return VaultItem(
      id: map['id'],
      title: map['title'],
      username: map['username'],
      passwordEncrypted: map['password_encrypted'],
      notes: map['notes'],
      createdAt: map['created_at'],
    );
  }
}
