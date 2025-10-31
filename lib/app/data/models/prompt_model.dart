/// 模板变量模型 - 纯数据类
class TemplateVariable {
  final String name;
  final String description;
  final String defaultValue;
  final bool isRequired;
  final String type;

  TemplateVariable({
    required this.name,
    this.description = "",
    this.defaultValue = "",
    this.isRequired = false,
    this.type = "text",
  });

  /// 从 JSON (Map) 创建 TemplateVariable 实例
  factory TemplateVariable.fromJson(Map<String, dynamic> json) {
    return TemplateVariable(
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      defaultValue: json['defaultValue'] ?? '',
      isRequired: json['isRequired'] ?? false,
      type: json['type'] ?? 'text',
    );
  }

  /// 将 TemplateVariable 实例转换为 JSON (Map)
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'defaultValue': defaultValue,
      'isRequired': isRequired,
      'type': type,
    };
  }
}

/// Prompt 模型 - 纯数据类
class PromptModel {
  final String id;
  final String userId;
  final String title;
  final String description;
  final String content;
  final String category;
  final List<String> tags;
  final String status;
  final bool isPublic;
  final String language;
  final int versionNumber;
  final int likeCount;
  final int favoriteCount;
  final int viewCount;
  final int usageCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String filePath;
  final String fileFormat;
  final Map<String, dynamic> metadata;
  final List<TemplateVariable> templateVariables;

  PromptModel({
    required this.id,
    required this.userId,
    required this.title,
    this.description = "",
    required this.content,
    this.category = "",
    this.tags = const [],
    this.status = "draft",
    this.isPublic = false,
    this.language = "en",
    this.versionNumber = 1,
    this.likeCount = 0,
    this.favoriteCount = 0,
    this.viewCount = 0,
    this.usageCount = 0,
    required this.createdAt,
    required this.updatedAt,
    this.filePath = "",
    this.fileFormat = "md",
    this.metadata = const {},
    this.templateVariables = const [],
  });

  /// 从 JSON (Map) 创建 PromptModel 实例
  factory PromptModel.fromJson(Map<String, dynamic> json) {
    return PromptModel(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      content: json['content'] ?? '',
      category: json['category'] ?? '',
      tags: List<String>.from(json['tags'] ?? []),
      status: json['status'] ?? 'draft',
      isPublic: json['is_public'] ?? false,
      language: json['language'] ?? 'zh',
      versionNumber: json['version_number'] ?? 1,
      likeCount: json['like_count'] ?? 0,
      favoriteCount: json['favorite_count'] ?? 0,
      viewCount: json['view_count'] ?? 0,
      usageCount: json['usage_count'] ?? 0,
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
      filePath: json['filePath'] ?? '',
      fileFormat: json['fileFormat'] ?? 'md',
      metadata: Map<String, dynamic>.from(json['metadata'] ?? {}),
      templateVariables: (json['templateVariables'] as List<dynamic>? ?? [])
          .map((v) => TemplateVariable.fromJson(v as Map<String, dynamic>))
          .toList(),
    );
  }

  /// 将 PromptModel 实例转换为 JSON (Map)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'description': description,
      'content': content,
      'category': category,
      'tags': tags,
      'status': status,
      'is_public': isPublic,
      'language': language,
      'version_number': versionNumber,
      'like_count': likeCount,
      'favorite_count': favoriteCount,
      'view_count': viewCount,
      'usage_count': usageCount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'filePath': filePath,
      'fileFormat': fileFormat,
      'metadata': metadata,
      'templateVariables': templateVariables.map((v) => v.toJson()).toList(),
    };
  }
}
