/// 版本数据模型 - 纯数据类
class VersionModel {
  final String id;
  final String promptId;
  final int versionNumber;
  final String title;
  final String content;
  final List<String> tags;
  final String category;
  final String description;
  final DateTime createdAt;
  final String changeLog;
  final String filePath;
  final Map<String, dynamic> metadata;

  VersionModel({
    required this.id,
    required this.promptId,
    required this.versionNumber,
    required this.title,
    required this.content,
    this.tags = const [],
    this.category = "",
    this.description = "",
    required this.createdAt,
    this.changeLog = "",
    this.filePath = "",
    this.metadata = const {},
  });

  /// 从 JSON (Map) 创建 VersionModel 实例
  factory VersionModel.fromJson(Map<String, dynamic> json) {
    return VersionModel(
      id: json['id'] ?? '',
      promptId: json['promptId'] ?? '',
      versionNumber: json['versionNumber'] ?? 1,
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      tags: List<String>.from(json['tags'] ?? []),
      category: json['category'] ?? '',
      description: json['description'] ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      changeLog: json['changeLog'] ?? '',
      filePath: json['filePath'] ?? '',
      metadata: Map<String, dynamic>.from(json['metadata'] ?? {}),
    );
  }

  /// 将 VersionModel 实例转换为 JSON (Map)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'promptId': promptId,
      'versionNumber': versionNumber,
      'title': title,
      'content': content,
      'tags': tags,
      'category': category,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'changeLog': changeLog,
      'filePath': filePath,
      'metadata': metadata,
    };
  }
}
