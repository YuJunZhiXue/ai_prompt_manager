/// 模板变量模型 - Template Variable Model
/// 表示 Prompt 中的可替换变量
/// Represents replaceable variables in a Prompt template
class TemplateVariable {
  /// 变量名称 - Variable name
  /// The unique identifier for this variable
  final String name;

  /// 变量描述 - Variable description
  /// Human-readable description explaining the purpose of this variable
  final String description;

  /// 默认值 - Default value
  /// The default value to use when the variable is not provided
  final String defaultValue;

  /// 是否必需 - Whether required
  /// Indicates if this variable must be provided by the user
  final bool isRequired;

  /// 变量类型 - Variable type (text, number, boolean, select, multiline)
  /// Defines the input type for this variable (text, number, boolean, select, multiline)
  final String type;

  /// 构造函数 - Constructor
  /// Creates a new TemplateVariable instance
  TemplateVariable({
    required this.name,
    required this.description,
    this.defaultValue = '',
    this.isRequired = false,
    this.type = 'text',
  });

  /// 从 JSON 创建模板变量 - Create TemplateVariable from JSON
  /// Deserializes a TemplateVariable from JSON data
  TemplateVariable.fromJson(Map<String, dynamic>? json)
      : name = json?['name'] ?? '',
        description = json?['description'] ?? '',
        defaultValue = json?['defaultValue'] ?? '',
        isRequired = json?['isRequired'] ?? false,
        type = json?['type'] ?? 'text';

  /// 转换为 JSON - Convert to JSON
  /// Serializes this TemplateVariable to JSON format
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

/// Prompt 模型 - Prompt Model
/// 表示一个完整的 Prompt 对象，包含所有相关信息
/// Represents a complete Prompt object with all related information
/// 
/// 这个类是整个应用的核心数据模型，包含了：
/// This class is the core data model of the application, containing:
/// - 基本信息（标题、描述、内容等）- Basic information (title, description, content, etc.)
/// - 分类和标签 - Categories and tags
/// - 模板变量 - Template variables
/// - 版本控制信息 - Version control information
/// - 权限和可见性设置 - Permission and visibility settings
class PromptModel {
  /// Prompt ID
  /// 唯一标识符，用于数据库存储和引用
  /// Unique identifier for database storage and reference
  final String id;

  /// 用户 ID - User ID
  final String userId;

  /// 标题 - Title
  final String title;

  /// 描述 - Description
  final String description;

  /// 内容 - Content
  final String content;

  /// 分类 - Category
  final String category;

  /// 标签列表 - Tags list
  final List<String> tags;

  /// 状态 - Status (draft, published, archived)
  final String status;

  /// 是否公开 - Is public
  final bool isPublic;

  /// 语言 - Language
  final String language;

  /// 版本号 - Version number
  final int versionNumber;

  /// 点赞数 - Like count
  final int likeCount;

  /// 收藏数 - Favorite count
  final int favoriteCount;

  /// 浏览数 - View count
  final int viewCount;

  /// 创建时间 - Created time
  final DateTime createdAt;

  /// 最后修改时间 - Last modified time
  final DateTime updatedAt;

  /// 文件路径 - File path (保留兼容性)
  final String filePath;

  /// 文件格式 - File format (保留兼容性)
  final String fileFormat;

  /// 元数据 - Metadata (保留兼容性)
  final Map<String, dynamic> metadata;

  /// 使用次数 - Usage count (保留兼容性)
  final int usageCount;

  /// 模板变量列表 - Template variables list (保留兼容性)
  final List<TemplateVariable> templateVariables;

  PromptModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.content,
    required this.tags,
    required this.category,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
    this.status = 'draft',
    this.isPublic = false,
    this.language = 'en',
    this.versionNumber = 1,
    this.likeCount = 0,
    this.favoriteCount = 0,
    this.viewCount = 0,
    this.filePath = '',
    this.fileFormat = 'md',
    this.metadata = const {},
    this.usageCount = 0,
    this.templateVariables = const [],
  });

  /// 从 JSON 创建 Prompt 模型 - Create PromptModel from JSON
  /// Deserializes a PromptModel from JSON data
  PromptModel.fromJson(Map<String, dynamic>? json)
      : id = json?['id'] ?? '',
        title = json?['title'] ?? '',
        description = json?['description'] ?? '',
        content = json?['content'] ?? '',
        category = json?['category'] ?? '',
        tags = (json?['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
        userId = json?['user_id'] ?? json?['userId'] ?? '',
        status = json?['status'] ?? 'draft',
        isPublic = json?['is_public'] ?? json?['isPublic'] ?? false,
        language = json?['language'] ?? 'zh',
        versionNumber = json?['version_number'] ?? json?['versionNumber'] ?? 1,
        likeCount = json?['like_count'] ?? json?['likeCount'] ?? 0,
        favoriteCount = json?['favorite_count'] ?? json?['favoriteCount'] ?? 0,
        viewCount = json?['view_count'] ?? json?['viewCount'] ?? 0,
        usageCount = json?['usage_count'] ?? json?['usageCount'] ?? 0,
        createdAt = json?['created_at'] != null 
            ? DateTime.tryParse(json!['created_at'].toString()) ?? DateTime.now()
            : (json?['createdAt'] != null 
                ? DateTime.tryParse(json!['createdAt'].toString()) ?? DateTime.now()
                : DateTime.now()),
        updatedAt = json?['updated_at'] != null 
            ? DateTime.tryParse(json!['updated_at'].toString()) ?? DateTime.now()
            : (json?['updatedAt'] != null 
                ? DateTime.tryParse(json!['updatedAt'].toString()) ?? DateTime.now()
                : DateTime.now()),
        filePath = json?['filePath'] ?? '',
        fileFormat = json?['fileFormat'] ?? 'md',
        metadata = Map<String, dynamic>.from(json?['metadata'] ?? {}),
        templateVariables = (json?['templateVariables'] as List<dynamic>? ?? 
            json?['variables'] as List<dynamic>? ?? [])
            .map((v) => TemplateVariable.fromJson(v as Map<String, dynamic>?))
            .toList();

  /// 转换为 JSON - Convert to JSON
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
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      // 注意：filePath, fileFormat, metadata, usageCount, templateVariables 
      // 这些字段不存在于 Supabase 数据库中，仅用于本地存储
      // 'filePath': filePath,
      // 'fileFormat': fileFormat,
      // 'metadata': metadata,
      // 'usageCount': usageCount,
      // 'templateVariables': templateVariables.map((v) => v.toJson()).toList(),
    };
  }
}

/// PromptModel 扩展方法 - PromptModel Extension Methods
/// 提供业务逻辑方法，保持 Model 类的纯净性
extension PromptModelExtensions on PromptModel {
  /// 是否收藏 - Whether favorite
  bool getIsFavorite() => metadata['isFavorite'] ?? false;

  /// 格式 - Format
  String getFormat() => fileFormat;

  /// 更新时间 - Updated time (兼容性)
  DateTime getUpdatedAt() => updatedAt;

  /// 是否有模板变量 - Whether has template variables
  bool getHasTemplateVariables() => templateVariables.isNotEmpty;

  /// 内容预览 - Content preview
  String getContentPreview() {
    if (content.isEmpty) return '';
    
    // 移除多余的空白字符并截取前150个字符
    final cleanContent = content.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (cleanContent.length <= 150) {
      return cleanContent;
    }
    
    return '${cleanContent.substring(0, 150)}...';
  }

  /// 增加使用次数 - Increment usage count
  PromptModel incrementUsage() {
    return PromptModel(
      id: id,
      userId: userId,
      title: title,
      content: content,
      tags: tags,
      category: category,
      description: description,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
      status: status,
      isPublic: isPublic,
      language: language,
      versionNumber: versionNumber,
      likeCount: likeCount,
      favoriteCount: favoriteCount,
      viewCount: viewCount,
      filePath: filePath,
      fileFormat: fileFormat,
      metadata: metadata,
      usageCount: usageCount + 1,
      templateVariables: templateVariables,
    );
  }

  /// 切换收藏状态 - Toggle favorite status
  PromptModel toggleFavorite() {
    final newMetadata = Map<String, dynamic>.from(metadata);
    newMetadata['isFavorite'] = !getIsFavorite();

    return PromptModel(
      id: id,
      userId: userId,
      title: title,
      content: content,
      tags: tags,
      category: category,
      description: description,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
      status: status,
      isPublic: isPublic,
      language: language,
      versionNumber: versionNumber,
      likeCount: likeCount,
      favoriteCount: favoriteCount,
      viewCount: viewCount,
      filePath: filePath,
      fileFormat: fileFormat,
      metadata: newMetadata,
      usageCount: usageCount,
      templateVariables: templateVariables,
    );
  }

  /// 获取缺失的必需变量 - Get missing required variables
  List<String> getMissingRequiredVariables(Map<String, String> values) {
    final missing = <String>[];
    for (final variable in templateVariables) {
      if (variable.isRequired) {
        final value = values[variable.name];
        if (value == null || value.trim().isEmpty) {
          missing.add(variable.name);
        }
      }
    }
    return missing;
  }

  /// 替换变量 - Replace variables
  String replaceVariables(Map<String, String> values) {
    String result = content;
    for (final variable in templateVariables) {
      final value = values[variable.name] ?? variable.defaultValue;
      result = result.replaceAll('{{${variable.name}}}', value);
    }
    return result;
  }

  /// 内容长度 - Content length
  int getContentLength() => content.length;

  /// 单词数 - Word count
  int getWordCount() => content.split(RegExp(r'\s+')).length;

  /// 行数 - Line count
  int getLineCount() => content.split('\n').length;

  /// 复制并修改 - Copy with modifications
  PromptModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    String? content,
    String? category,
    List<String>? tags,
    String? status,
    bool? isPublic,
    String? language,
    int? versionNumber,
    int? likeCount,
    int? favoriteCount,
    int? viewCount,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? filePath,
    String? fileFormat,
    Map<String, dynamic>? metadata,
    int? usageCount,
    List<TemplateVariable>? templateVariables,
  }) {
    return PromptModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      content: content ?? this.content,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      status: status ?? this.status,
      isPublic: isPublic ?? this.isPublic,
      language: language ?? this.language,
      versionNumber: versionNumber ?? this.versionNumber,
      likeCount: likeCount ?? this.likeCount,
      favoriteCount: favoriteCount ?? this.favoriteCount,
      viewCount: viewCount ?? this.viewCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      filePath: filePath ?? this.filePath,
      fileFormat: fileFormat ?? this.fileFormat,
      metadata: metadata ?? this.metadata,
      usageCount: usageCount ?? this.usageCount,
      templateVariables: templateVariables ?? this.templateVariables,
    );
  }

  /// 获取统计信息 - Get statistics
  Map<String, dynamic> getStatistics() {
    return {
      '字符数': getContentLength(),
      '单词数': getWordCount(),
      '行数': getLineCount(),
      '标签数': tags.length,
      '模板变量数': templateVariables.length,
      '使用次数': usageCount,
      '创建时间': createdAt.toString().split('.')[0],
      '最后修改': updatedAt.toString().split('.')[0],
      '版本': versionNumber.toString(),
    };
  }

  /// 搜索匹配 - Search matching
  bool matchesSearch(String query) {
    if (query.isEmpty) return true;
    
    final lowerQuery = query.toLowerCase();
    return title.toLowerCase().contains(lowerQuery) ||
           description.toLowerCase().contains(lowerQuery) ||
           content.toLowerCase().contains(lowerQuery) ||
           category.toLowerCase().contains(lowerQuery) ||
           tags.any((tag) => tag.toLowerCase().contains(lowerQuery));
  }

  /// 包含标签 - Contains tags
  bool containsTags(List<String> searchTags) {
    if (searchTags.isEmpty) return true;
    
    return searchTags.every((searchTag) => 
        tags.any((tag) => tag.toLowerCase() == searchTag.toLowerCase()));
  }
}
