/// 用户资料模型
/// 对应 Supabase 数据库中的 profiles 表
class ProfileModel {
  /// 用户ID
  String id = "";
  /// 邮箱
  String email = "";
  /// 用户名
  String username = "";
  /// 全名
  String fullName = "";
  /// 头像URL
  String avatarUrl = "";
  /// 个人简介
  String bio = "";
  /// 网站URL
  String websiteUrl = "";
  /// 位置
  String location = "";
  /// 创建时间
  String createdAt = "";
  /// 更新时间
  String updatedAt = "";

  ProfileModel({
    required this.id,
    required this.email,
    this.username = "",
    this.fullName = "",
    this.avatarUrl = "",
    this.bio = "",
    this.websiteUrl = "",
    this.location = "",
    this.createdAt = "",
    this.updatedAt = "",
  });

  ProfileModel.fromJson(Map<dynamic, dynamic> json) {
    id = json["id"] ?? "";
    email = json["email"] ?? "";
    username = json["username"] ?? "";
    fullName = json["full_name"] ?? "";
    avatarUrl = json["avatar_url"] ?? "";
    bio = json["bio"] ?? "";
    websiteUrl = json["website_url"] ?? "";
    location = json["location"] ?? "";
    createdAt = json["created_at"] ?? "";
    updatedAt = json["updated_at"] ?? "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["id"] = id;
    data["email"] = email;
    data["username"] = username;
    data["full_name"] = fullName;
    data["avatar_url"] = avatarUrl;
    data["bio"] = bio;
    data["website_url"] = websiteUrl;
    data["location"] = location;
    data["created_at"] = createdAt;
    data["updated_at"] = updatedAt;
    return data;
  }
}