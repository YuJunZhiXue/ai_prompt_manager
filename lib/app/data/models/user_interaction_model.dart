/// 用户交互模型
/// 对应 Supabase 数据库中的 user_interactions 表
class UserInteractionModel {
  /// 交互ID
  String id = "";
  /// 用户ID
  String userId = "";
  /// 提示词ID
  String promptId = "";
  /// 交互类型（like, favorite, view, usage）
  String interactionType = "";
  /// 创建时间
  String createdAt = "";

  UserInteractionModel({
    required this.id,
    required this.userId,
    required this.promptId,
    required this.interactionType,
  });

  UserInteractionModel.fromJson(Map<dynamic, dynamic> json) {
    id = json["id"] ?? "";
    userId = json["user_id"] ?? "";
    promptId = json["prompt_id"] ?? "";
    interactionType = json["interaction_type"] ?? "";
    createdAt = json["created_at"] ?? "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["id"] = id;
    data["user_id"] = userId;
    data["prompt_id"] = promptId;
    data["interaction_type"] = interactionType;
    data["created_at"] = createdAt;
    return data;
  }
}