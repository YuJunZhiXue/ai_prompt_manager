/// 评论模型
/// 对应 Supabase 数据库中的 comments 表
class CommentModel {
  /// 评论ID
  String id = "";
  /// 提示词ID
  String promptId = "";
  /// 用户ID
  String userId = "";
  /// 父评论ID（用于回复功能）
  String parentId = "";
  /// 评论内容
  String content = "";
  /// 点赞数
  int likeCount = 0;
  /// 创建时间
  String createdAt = "";
  /// 更新时间
  String updatedAt = "";

  CommentModel({
    required this.id,
    required this.promptId,
    required this.userId,
    required this.content,
  });

  CommentModel.fromJson(Map<dynamic, dynamic> json) {
    id = json["id"] ?? "";
    promptId = json["prompt_id"] ?? "";
    userId = json["user_id"] ?? "";
    parentId = json["parent_id"] ?? "";
    content = json["content"] ?? "";
    likeCount = json["like_count"] ?? 0;
    createdAt = json["created_at"] ?? "";
    updatedAt = json["updated_at"] ?? "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["id"] = id;
    data["prompt_id"] = promptId;
    data["user_id"] = userId;
    data["parent_id"] = parentId;
    data["content"] = content;
    data["like_count"] = likeCount;
    data["created_at"] = createdAt;
    data["updated_at"] = updatedAt;
    return data;
  }
}