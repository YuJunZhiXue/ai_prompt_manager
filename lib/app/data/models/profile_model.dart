/// 用户资料模型 - 纯数据类
/// 对应 Supabase 数据库中的 profiles 表
class ProfileModel {
  /// 用户ID
  final String id;

  /// 邮箱
  final String email;

  /// 用户名
  final String username;

  /// 全名
  final String fullName;

  /// 头像URL
  final String avatarUrl;

  /// 个人简介
  final String bio;

  /// 网站URL
  final String websiteUrl;

  /// 位置
  final String location;

  /// 创建时间
  final DateTime createdAt;

  /// 更新时间
  final DateTime updatedAt;

  ProfileModel({
    required this.id,
    required this.email,
    this.username = "",
    this.fullName = "",
    this.avatarUrl = "",
    this.bio = "",
    this.websiteUrl = "",
    this.location = "",
    required this.createdAt,
    required this.updatedAt,
  });

  /// 从 JSON (Map) 创建 ProfileModel 实例
  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json["id"] ?? "",
      email: json["email"] ?? "",
      username: json["username"] ?? "",
      fullName: json["full_name"] ?? "",
      avatarUrl: json["avatar_url"] ?? "",
      bio: json["bio"] ?? "",
      websiteUrl: json["website_url"] ?? "",
      location: json["location"] ?? "",
      createdAt: json["created_at"] ?? "",
      updatedAt: json["updated_at"] ?? "",
    );
  }

  /// 将 ProfileModel 实例转换为 JSON (Map)
  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "email": email,
      "username": username,
      "full_name": fullName,
      "avatar_url": avatarUrl,
      "bio": bio,
      "website_url": websiteUrl,
      "location": location,
      "created_at": createdAt,
      "updated_at": updatedAt,
    };
  }
}
