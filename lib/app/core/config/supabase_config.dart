/// Supabase 配置文件
/// 包含 Supabase 项目的连接信息和初始化配置
class SupabaseConfig {
  /// Supabase 项目 URL
  static const String supabaseUrl = 'https://fxateoyvtmrhuvjivtnj.supabase.co';
  
  /// Supabase 匿名公钥 (anon public key)
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZ4YXRlb3l2dG1yaHV2aml2dG5qIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjExMTQzOTUsImV4cCI6MjA3NjY5MDM5NX0.4f501U44suezEYKgclRCsJe5CcbR2dt6Ek3aTR_-xpk';
  
  /// 数据库表名常量
  static const String profilesTable = 'profiles';
  static const String promptsTable = 'prompts';
  static const String promptVersionsTable = 'prompt_versions';
  static const String userInteractionsTable = 'user_interactions';
  static const String commentsTable = 'comments';
  
  /// 存储桶名称（如果需要文件上传功能）
  static const String avatarsBucket = 'avatars';
  static const String attachmentsBucket = 'attachments';
}