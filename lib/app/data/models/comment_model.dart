/// 评论模型 - 纯数据类
/// 对应 Supabase 数据库中的 `comments` 表
class CommentModel {
  /// 评论ID
  String id;

  /// 提示词ID
  String promptId;

  /// 用户ID
  String userId;

  /// 父评论ID（用于回复）
  String parentId;

  /// 评论内容
  String content;

  /// 点赞数
  int likeCount;

  /// 创建时间
  String createdAt;

  /// 更新时间
  String updatedAt;

  CommentModel({
    required this.id,
    required this.promptId,
    required this.userId,
    this.parentId = "",
    required this.content,
    this.likeCount = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  /// 从 JSON (Map) 创建 CommentModel 实例
  factory CommentModel.fromJson(Map<String, dynamic> json) => CommentModel(
        id: json["id"] ?? "",
        promptId: json["prompt_id"] ?? "",
        userId: json["user_id"] ?? "",
        parentId: json["parent_id"] ?? "",
        content: json["content"] ?? "",
        likeCount: json["like_count"] ?? 0,
        createdAt: json["created_at"] ?? "",
        updatedAt: json["updated_at"] ?? "",
      );

  /// 将 CommentModel 实例转换为 JSON (Map)
  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "prompt_id": promptId,
      "user_id": userId,
      "parent_id": parentId,
      "content": content,
      "like_count": likeCount,
      "created_at": createdAt,
      "updated_at": updatedAt,
    };
  }
}
