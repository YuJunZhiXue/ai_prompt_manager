/// Supabase 配置文件
/// 包含 Supabase 项目的连接信息和初始化配置
class SupabaseConfig {
  /// Supabase 项目 URL
  /// 这是你的 Supabase 项目的唯一访问地址。
  static const String supabaseUrl = 'https://fxateoyvtmrhuvjivtnj.supabase.co';

  /// Supabase 匿名公钥 (anon public key)
  /// 这是一个客户端安全密钥，用于访问你的 Supabase API。
  /// "anon" 表示 "anonymous"（匿名），它遵循你在数据库上设置的行级安全（RLS）策略。
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZ4YXRlb3l2dG1yaHV2aml2dG5qIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjExMTQzOTUsImV4cCI6MjA3NjY5MDM5NX0.4f501U44suezEYKgclRCsJe5CcbR2dt6Ek3aTR_-xpk';

  // --- 数据库表名常量 ---
  // 将表名定义为常量，可以避免在代码中因为拼写错误导致的问题，并且方便统一修改。

  /// 'profiles' 表: 存储用户信息
  static const String profilesTable = 'profiles';

  /// 'prompts' 表: 存储核心的 Prompt 数据
  static const String promptsTable = 'prompts';

  /// 'prompt_versions' 表: 存储 Prompt 的历史版本
  static const String promptVersionsTable = 'prompt_versions';

  /// 'user_interactions' 表: 存储用户交互，如点赞、收藏
  static const String userInteractionsTable = 'user_interactions';

  /// 'comments' 表: 存储评论信息
  static const String commentsTable = 'comments';

  // --- 存储桶名称 (Storage Buckets) ---
  // 如果你的应用需要文件上传功能（如用户头像、附件），这里定义存储桶的名称。

  /// 'avatars' 存储桶: 用于存放用户头像文件
  static const String avatarsBucket = 'avatars';

  /// 'attachments' 存储桶: 用于存放附件文件
  static const String attachmentsBucket = 'attachments';
}
