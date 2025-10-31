
/// 提示词版本模型 - 纯数据类
/// 对应 Supabase 数据库中的 prompt_versions 表
class PromptVersionModel {
  final String id;
  final String promptId;
  final String userId;
  final int versionNumber;
  final String title;
  final String content;
  final String description;
  final String changeSummary;
  final String createdAt;

  PromptVersionModel({
    required this.id,
    required this.promptId,
    required this.userId,
    this.versionNumber = 1,
    required this.title,
    required this.content,
    this.description = "",
    this.changeSummary = "",
    required this.createdAt,
  });

  /// 从 JSON (Map) 创建 PromptVersionModel 实例
  factory PromptVersionModel.fromJson(Map<String, dynamic> json) {
    return PromptVersionModel(
      id: json["id"] ?? "",
      promptId: json["prompt_id"] ?? "",
      userId: json["user_id"] ?? "",
      versionNumber: json["version_number"] ?? 1,
      title: json["title"] ?? "",
      content: json["content"] ?? "",
      description: json["description"] ?? "",
      changeSummary: json["change_summary"] ?? "",
      createdAt: json["created_at"] ?? "",
    );
  }

  /// 将 PromptVersionModel 实例转换为 JSON (Map)
  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "prompt_id": promptId,
      "user_id": userId,
      "version_number": versionNumber,
      "title": title,
      "content": content,
      "description": description,
      "change_summary": changeSummary,
      "created_at": createdAt,
    };
  }
}
