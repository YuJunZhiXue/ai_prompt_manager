/// 标签模型 - 纯数据类
class TagModel {
  final String id;
  final String name;
  final String color;
  final String description;
  final DateTime createdAt;
  final int usageCount;
  final Map<String, dynamic> metadata;

  TagModel({
    required this.id,
    required this.name,
    this.color = "#2196F3",
    this.description = "",
    required this.createdAt,
    this.usageCount = 0,
    this.metadata = const {},
  });

  /// 从 JSON (Map) 创建 TagModel 实例
  factory TagModel.fromJson(Map<String, dynamic> json) {
    return TagModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      color: json['color'] ?? '#2196F3',
      description: json['description'] ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      usageCount: json['usageCount'] ?? 0,
      metadata: Map<String, dynamic>.from(json['metadata'] ?? {}),
    );
  }

  /// 将 TagModel 实例转换为 JSON (Map)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'color': color,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'usageCount': usageCount,
      'metadata': metadata,
    };
  }
}
