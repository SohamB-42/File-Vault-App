enum ItemType {
  file,
  link,
}

class VaultItem {
  final String id;
  final String folder;
  final String title;
  final ItemType type;
  final String category;
  final String pathOrUrl;
  final String description;
  final List<String> tags;

  final DateTime createdAt;

  VaultItem({
    required this.id,
    required this.folder,
    required this.title,
    required this.type,
    required this.category,
    required this.pathOrUrl,
    required this.description,
    required this.tags,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'folder': folder,
      'title': title,
      'type': type.name, // Enum to string
      'category': category,
      'pathOrUrl': pathOrUrl,
      'description': description,
      'tags': tags,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory VaultItem.fromJson(Map<String, dynamic> json) {
    return VaultItem(
      id: json['id'],
      folder: json['folder'] ?? 'General',
      title: json['title'],
      type: ItemType.values.firstWhere((e) => e.name == json['type'], orElse: () => ItemType.link),
      category: json['category'],
      pathOrUrl: json['pathOrUrl'],
      description: json['description'],
      tags: List<String>.from(json['tags'] ?? []),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
