/// 用户交互模型 - 纯数据类
/// 对应 Supabase 数据库中的 user_interactions 表
class UserInteractionModel {
  final String id;
  final String userId;
  final String promptId;
  final String interactionType;
  final String createdAt;

  UserInteractionModel({
    required this.id,
    required this.userId,
    required this.promptId,
    required this.interactionType,
    required this.createdAt,
  });

  /// 从 JSON (Map) 创建 UserInteractionModel 实例
  factory UserInteractionModel.fromJson(Map<String, dynamic> json) {
    return UserInteractionModel(
      id: json["id"] ?? "",
      userId: json["user_id"] ?? "",
      promptId: json["prompt_id"] ?? "",
      interactionType: json["interaction_type"] ?? "",
      createdAt: json["created_at"] ?? "",
    );
  }

  /// 将 UserInteractionModel 实例转换为 JSON (Map)
  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "user_id": userId,
      "prompt_id": promptId,
      "interaction_type": interactionType,
      "created_at": createdAt,
    };
  }
}
