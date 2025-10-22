/// 提示词版本模型
/// 对应 Supabase 数据库中的 prompt_versions 表
class PromptVersionModel {
  /// 版本ID
  String id = "";
  /// 提示词ID
  String promptId = "";
  /// 用户ID
  String userId = "";
  /// 版本号
  int versionNumber = 1;
  /// 标题
  String title = "";
  /// 内容
  String content = "";
  /// 描述
  String description = "";
  /// 变更摘要
  String changeSummary = "";
  /// 创建时间
  String createdAt = "";

  PromptVersionModel({
    required this.id,
    required this.promptId,
    required this.userId,
    required this.versionNumber,
    required this.title,
    required this.content,
  });

  PromptVersionModel.fromJson(Map<dynamic, dynamic> json) {
    id = json["id"] ?? "";
    promptId = json["prompt_id"] ?? "";
    userId = json["user_id"] ?? "";
    versionNumber = json["version_number"] ?? 1;
    title = json["title"] ?? "";
    content = json["content"] ?? "";
    description = json["description"] ?? "";
    changeSummary = json["change_summary"] ?? "";
    createdAt = json["created_at"] ?? "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["id"] = id;
    data["prompt_id"] = promptId;
    data["user_id"] = userId;
    data["version_number"] = versionNumber;
    data["title"] = title;
    data["content"] = content;
    data["description"] = description;
    data["change_summary"] = changeSummary;
    data["created_at"] = createdAt;
    return data;
  }
}