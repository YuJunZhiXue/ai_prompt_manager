import 'package:prompt_manager/app/core/utils/uuid_util.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';
import 'auth_service.dart';
import '../models/prompt_model.dart';
import '../../core/utils/logger_util.dart';

import 'package:get/get.dart';

/// 提示词服务类 - Prompt Service Class
/// 负责提示词的CRUD操作和版本管理
/// Responsible for CRUD operations and version management of prompts
///
/// 这个服务类是应用的核心业务逻辑层，提供：
/// This service class is the core business logic layer of the application, providing:
/// - Prompt的增删改查操作 - CRUD operations for prompts
/// - 版本控制和历史管理 - Version control and history management
/// - 用户权限验证 - User permission validation
/// - 数据同步和缓存 - Data synchronization and caching
class PromptService extends GetxService {
  static PromptService? _instance;
  static final SupabaseClient _client = SupabaseService.client();

  /// 获取单例实例 - Get singleton instance
  /// 使用单例模式确保全局只有一个PromptService实例
  /// Uses singleton pattern to ensure only one PromptService instance globally
  static PromptService get to {
    _instance ??= PromptService._internal();
    return _instance!;
  }

  /// 私有构造函数 - Private constructor
  /// 防止外部直接实例化，确保单例模式
  /// Prevents external direct instantiation to ensure singleton pattern
  PromptService._internal();

  /// 工厂构造函数 - Factory constructor
  /// 提供便捷的实例化方式
  /// Provides convenient instantiation method
  factory PromptService() => to;

  /// 创建新提示词 - Create New Prompt
  /// Creates a new prompt in the database with proper user validation
  /// 在数据库中创建新的提示词，包含适当的用户验证
  ///
  /// [prompt] 提示词模型 - The prompt model to create
  /// Returns: 创建成功的提示词模型，失败返回null - Created prompt model on success, null on failure
  Future<PromptModel?> createPrompt(PromptModel prompt) async {
    try {
      // 验证用户登录状态 - Validate user login status
      final userId = AuthService.to.getCurrentUserId();
      if (userId == null) {
        throw Exception('用户未登录 - User not logged in');
      }

      // 准备数据插入 - Prepare data for insertion
      final now = DateTime.now().toIso8601String();
      final promptData = prompt.toJson();

      // 确保ID格式正确 - Ensure ID format is correct
      String finalId = prompt.id;
      if (finalId.startsWith('prompt_')) {
        // 如果是prompt_前缀的ID，生成标准UUID
        finalId = UuidUtil.generate();
        LoggerUtil.debug('Generated standard UUID for prompt_: $finalId',
            tag: 'PromptService');
      }

      promptData['id'] = finalId;
      promptData['user_id'] = userId;
      promptData['created_at'] = now;
      promptData['updated_at'] = now;

      // 插入数据库并获取结果 - Insert into database and get result
      final response =
          await _client.from('prompts').insert(promptData).select().single();

      final createdPrompt = PromptModel.fromJson(response);

      // 创建初始版本记录 - Create initial version record
      await _createInitialVersion(createdPrompt);

      return createdPrompt;
    } catch (e) {
      LoggerUtil.error('Failed to create prompt',
          tag: 'PromptService', error: e);
      return null;
    }
  }

  /// 获取用户的所有提示词 - Get All User Prompts
  /// Retrieves all prompts belonging to a specific user with optional filtering
  /// 获取特定用户的所有提示词，支持可选的筛选条件
  ///
  /// [userId] 用户ID，如果为空则获取当前用户的提示词 - User ID, gets current user's prompts if null
  /// [status] 状态筛选（可选）- Status filter (optional)
  /// [isPublic] 是否公开筛选（可选）- Public visibility filter (optional)
  /// Returns: 提示词列表 - List of prompts
  Future<List<PromptModel>> getUserPrompts({
    String? userId,
    String? status,
    bool? isPublic,
  }) async {
    try {
      // 确定目标用户ID - Determine target user ID
      final targetUserId = userId ?? AuthService.to.getCurrentUserId();
      if (targetUserId == null) return [];

      // 构建查询 - Build query
      var query = _client.from('prompts').select().eq('user_id', targetUserId);

      // 应用状态筛选 - Apply status filter
      if (status != null) {
        query = query.eq('status', status);
      }

      // 应用可见性筛选 - Apply visibility filter
      if (isPublic != null) {
        query = query.eq('is_public', isPublic);
      }

      // 执行查询并按更新时间排序 - Execute query and sort by update time
      final response = await query.order('updated_at', ascending: false);

      return response
          .map<PromptModel>((json) => PromptModel.fromJson(json))
          .toList();
    } catch (e) {
      LoggerUtil.error('Failed to get user prompts',
          tag: 'PromptService', error: e);
      return [];
    }
  }

  /// 根据ID获取提示词 - Get Prompt by ID
  /// Retrieves a specific prompt by its unique identifier
  /// 通过唯一标识符获取特定的提示词
  ///
  /// [promptId] 提示词ID - Prompt ID
  /// Returns: 提示词模型，未找到返回null - Prompt model on success, null if not found
  Future<PromptModel?> getPromptById(String promptId) async {
    try {
      // 检查是否为特殊ID（system、default等）或特殊格式的UUID
      if (promptId == 'system' ||
          promptId == 'default' ||
          promptId.startsWith('prompt_') ||
          promptId.startsWith('00000000-0000-0000-0000-')) {
        // 对于特殊ID，使用字符串匹配而不是UUID匹配
        final response = await _client
            .from('prompts')
            .select()
            .eq('id', promptId)
            .maybeSingle();

        if (response != null) {
          return PromptModel.fromJson(response);
        }

        // 如果没有找到，尝试在默认数据中查找
        final defaultResponse = await _client
            .from('prompts')
            .select()
            .eq('user_id', 'system')
            .eq('title', promptId) // 可能是通过标题查找
            .maybeSingle();

        if (defaultResponse != null) {
          return PromptModel.fromJson(defaultResponse);
        }

        return null;
      }

      // 对于标准UUID格式的ID
      final currentUserId = AuthService.to.getCurrentUserId();

      // 构建查询 - 支持获取用户自己的Prompt和公开的Prompt
      var query = _client.from('prompts').select().eq('id', promptId);

      // 如果用户已登录，优先获取用户的Prompt
      if (currentUserId != null) {
        // 获取用户的Prompt或公开的Prompt
        query = query.or('user_id.eq.$currentUserId,is_public.eq.true');
      } else {
        // 未登录用户只能获取公开的Prompt
        query = query.eq('is_public', true);
      }

      final response = await query.maybeSingle();

      if (response != null) {
        return PromptModel.fromJson(response);
      }

      // 如果上面的查询没有结果，尝试直接查询（可能是公开的Prompt）
      final fallbackResponse = await _client
          .from('prompts')
          .select()
          .eq('id', promptId)
          .maybeSingle();

      if (fallbackResponse != null) {
        return PromptModel.fromJson(fallbackResponse);
      }

      return null;
    } catch (e) {
      LoggerUtil.error('Failed to get prompt', tag: 'PromptService', error: e);
      return null;
    }
  }

  /// 获取公开提示词
  /// [limit] 返回数量限制
  Future<List<PromptModel>> getPublicPrompts({int limit = 20}) async {
    try {
      final response = await _client
          .from('prompts')
          .select()
          .eq('is_public', true)
          .eq('status', 'published')
          .order('updated_at', ascending: false)
          .limit(limit);

      return response
          .map<PromptModel>((json) => PromptModel.fromJson(json))
          .toList();
    } catch (e) {
      LoggerUtil.error('Failed to get public prompts',
          tag: 'PromptService', error: e);
      return [];
    }
  }

  /// 搜索公开提示词
  /// [keyword] 搜索关键词
  /// [category] 分类筛选（可选）
  /// [tags] 标签筛选（可选）
  /// [limit] 返回数量限制
  Future<List<PromptModel>> searchPublicPrompts({
    String? keyword,
    String? category,
    List<String>? tags,
    int limit = 20,
  }) async {
    try {
      var query = _client
          .from('prompts')
          .select()
          .eq('is_public', true)
          .eq('status', 'published');

      if (keyword != null && keyword.isNotEmpty) {
        query = query.or(
            'title.ilike.%$keyword%,description.ilike.%$keyword%,content.ilike.%$keyword%');
      }

      if (category != null && category.isNotEmpty) {
        query = query.eq('category', category);
      }

      if (tags != null && tags.isNotEmpty) {
        query = query.contains('tags', tags);
      }

      final response =
          await query.order('updated_at', ascending: false).limit(limit);

      return response
          .map<PromptModel>((json) => PromptModel.fromJson(json))
          .toList();
    } catch (e) {
      LoggerUtil.error('Failed to search prompts',
          tag: 'PromptService', error: e);
      return [];
    }
  }

  /// 获取热门提示词
  /// [limit] 返回数量限制
  Future<List<PromptModel>> getPopularPrompts({int limit = 10}) async {
    try {
      final response = await _client
          .from('prompts')
          .select()
          .eq('is_public', true)
          .eq('status', 'published')
          .order('like_count', ascending: false)
          .limit(limit);

      return response
          .map<PromptModel>((json) => PromptModel.fromJson(json))
          .toList();
    } catch (e) {
      LoggerUtil.error('Failed to get popular prompts',
          tag: 'PromptService', error: e);
      return [];
    }
  }

  /// 更新提示词
  /// [prompt] 提示词模型
  /// [createNewVersion] 是否创建新版本
  Future<bool> updatePrompt(PromptModel prompt,
      {bool createNewVersion = false}) async {
    try {
      final userId = AuthService.to.getCurrentUserId();
      if (userId == null || userId != prompt.userId) {
        throw Exception('无权限更新此提示词');
      }

      final now = DateTime.now().toIso8601String();
      final updateData = prompt.toJson();
      updateData['updated_at'] = now;

      await _client.from('prompts').update(updateData).eq('id', prompt.id);

      // 如果需要创建新版本
      if (createNewVersion) {
        await _createNewVersion(prompt);
      }

      return true;
    } catch (e) {
      LoggerUtil.error('Failed to update prompt',
          tag: 'PromptService', error: e);
      return false;
    }
  }

  /// 删除提示词
  /// [promptId] 提示词ID
  Future<bool> deletePrompt(String promptId) async {
    try {
      final userId = AuthService.to.getCurrentUserId();
      if (userId == null) {
        throw Exception('用户未登录');
      }

      // 检查权限
      final prompt = await getPromptById(promptId);
      if (prompt == null || prompt.userId != userId) {
        throw Exception('无权限删除此提示词');
      }

      // 删除相关版本
      await _client.from('prompt_versions').delete().eq('prompt_id', promptId);

      // 删除提示词
      await _client.from('prompts').delete().eq('id', promptId);

      return true;
    } catch (e) {
      LoggerUtil.error('Failed to delete prompt',
          tag: 'PromptService', error: e);
      return false;
    }
  }

  /// 增加浏览次数
  /// [promptId] 提示词ID
  Future<void> incrementViewCount(String promptId) async {
    try {
      await _client
          .rpc('increment_view_count', params: {'prompt_id': promptId});
    } catch (e) {
      LoggerUtil.error('Failed to increment view count',
          tag: 'PromptService', error: e);
    }
  }

  /// 增加使用次数
  /// [promptId] 提示词ID
  Future<void> incrementUsageCount(String promptId) async {
    try {
      await _client
          .rpc('increment_usage_count', params: {'prompt_id': promptId});
    } catch (e) {
      LoggerUtil.error('Failed to increment usage count',
          tag: 'PromptService', error: e);
    }
  }

  /// 点赞/取消点赞提示词
  /// [promptId] 提示词ID
  /// [isLike] 是否点赞
  Future<bool> toggleLike(String promptId, bool isLike) async {
    try {
      final userId = AuthService.to.getCurrentUserId();
      if (userId == null) {
        throw Exception('用户未登录');
      }

      if (isLike) {
        // 添加点赞记录
        await _client.from('user_interactions').upsert({
          'user_id': userId,
          'prompt_id': promptId,
          'interaction_type': 'like',
          'created_at': DateTime.now().toIso8601String(),
        });

        // 增加点赞数
        await _client
            .rpc('increment_like_count', params: {'prompt_id': promptId});
      } else {
        // 删除点赞记录
        await _client
            .from('user_interactions')
            .delete()
            .eq('user_id', userId)
            .eq('prompt_id', promptId)
            .eq('interaction_type', 'like');

        // 减少点赞数
        await _client
            .rpc('decrement_like_count', params: {'prompt_id': promptId});
      }

      return true;
    } catch (e) {
      LoggerUtil.error('Failed to toggle like', tag: 'PromptService', error: e);
      return false;
    }
  }

  /// 收藏/取消收藏提示词
  /// [promptId] 提示词ID
  /// [isFavorite] 是否收藏
  Future<bool> toggleFavorite(String promptId, bool isFavorite) async {
    try {
      final userId = AuthService.to.getCurrentUserId();
      if (userId == null) {
        throw Exception('用户未登录');
      }

      if (isFavorite) {
        // 添加收藏记录
        await _client.from('user_interactions').upsert({
          'user_id': userId,
          'prompt_id': promptId,
          'interaction_type': 'favorite',
          'created_at': DateTime.now().toIso8601String(),
        });

        // 增加收藏数
        await _client
            .rpc('increment_favorite_count', params: {'prompt_id': promptId});
      } else {
        // 删除收藏记录
        await _client
            .from('user_interactions')
            .delete()
            .eq('user_id', userId)
            .eq('prompt_id', promptId)
            .eq('interaction_type', 'favorite');

        // 减少收藏数
        await _client
            .rpc('decrement_favorite_count', params: {'prompt_id': promptId});
      }

      return true;
    } catch (e) {
      LoggerUtil.error('Failed to toggle favorite',
          tag: 'PromptService', error: e);
      return false;
    }
  }

  /// 获取用户收藏的提示词
  /// [userId] 用户ID，如果为空则获取当前用户的收藏
  Future<List<PromptModel>> getFavoritePrompts([String? userId]) async {
    try {
      final targetUserId = userId ?? AuthService.to.getCurrentUserId();
      if (targetUserId == null) return [];

      final response = await _client
          .from('user_interactions')
          .select('prompts(*)')
          .eq('user_id', targetUserId)
          .eq('interaction_type', 'favorite');

      return response
          .map<PromptModel>((item) => PromptModel.fromJson(item['prompts']))
          .toList();
    } catch (e) {
      LoggerUtil.error('Failed to get favorite prompts',
          tag: 'PromptService', error: e);
      return [];
    }
  }

  /// 检查用户是否已点赞提示词
  /// [promptId] 提示词ID
  /// [userId] 用户ID，如果为空则检查当前用户
  Future<bool> hasUserLiked(String promptId, [String? userId]) async {
    try {
      final targetUserId = userId ?? AuthService.to.getCurrentUserId();
      if (targetUserId == null) return false;

      final response = await _client
          .from('user_interactions')
          .select()
          .eq('user_id', targetUserId)
          .eq('prompt_id', promptId)
          .eq('interaction_type', 'like')
          .maybeSingle();

      return response != null;
    } catch (e) {
      LoggerUtil.error('Failed to check like status',
          tag: 'PromptService', error: e);
      return false;
    }
  }

  /// 检查用户是否已收藏提示词
  /// [promptId] 提示词ID
  /// [userId] 用户ID，如果为空则检查当前用户
  Future<bool> hasUserFavorited(String promptId, [String? userId]) async {
    try {
      final targetUserId = userId ?? AuthService.to.getCurrentUserId();
      if (targetUserId == null) return false;

      final response = await _client
          .from('user_interactions')
          .select()
          .eq('user_id', targetUserId)
          .eq('prompt_id', promptId)
          .eq('interaction_type', 'favorite')
          .maybeSingle();

      return response != null;
    } catch (e) {
      LoggerUtil.error('Failed to check favorite status',
          tag: 'PromptService', error: e);
      return false;
    }
  }

  /// 创建初始版本（私有方法）
  Future<void> _createInitialVersion(PromptModel prompt) async {
    try {
      await _client.from('prompt_versions').insert({
        'prompt_id': prompt.id,
        'user_id': prompt.userId,
        'version_number': 1,
        'title': prompt.title,
        'content': prompt.content,
        'description': prompt.description,
        'change_summary': '初始版本',
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      LoggerUtil.error('Failed to create initial version',
          tag: 'PromptService', error: e);
    }
  }

  /// 创建新版本（私有方法）
  Future<void> _createNewVersion(PromptModel prompt) async {
    try {
      // 获取当前最大版本号
      final response = await _client
          .from('prompt_versions')
          .select('version_number')
          .eq('prompt_id', prompt.id)
          .order('version_number', ascending: false)
          .limit(1)
          .maybeSingle();

      final currentMaxVersion = response?['version_number'] ?? 0;
      final newVersionNumber = currentMaxVersion + 1;

      await _client.from('prompt_versions').insert({
        'prompt_id': prompt.id,
        'user_id': prompt.userId,
        'version_number': newVersionNumber,
        'title': prompt.title,
        'content': prompt.content,
        'description': prompt.description,
        'change_summary': '版本更新',
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      LoggerUtil.error('Failed to create new version',
          tag: 'PromptService', error: e);
    }
  }

  /// 获取提示词的版本历史
  /// [promptId] 提示词ID
  Future<List<Map<String, dynamic>>> getPromptVersions(String promptId) async {
    try {
      final response = await _client
          .from('prompt_versions')
          .select()
          .eq('prompt_id', promptId)
          .order('version_number', ascending: false);

      return response.cast<Map<String, dynamic>>();
    } catch (e) {
      LoggerUtil.error('Failed to get version history',
          tag: 'PromptService', error: e);
      return [];
    }
  }

  /// 回滚到指定版本
  /// [promptId] 提示词ID
  /// [versionNumber] 目标版本号
  Future<bool> rollbackToVersion(String promptId, int versionNumber) async {
    try {
      final userId = AuthService.to.getCurrentUserId();
      if (userId == null) {
        throw Exception('用户未登录');
      }

      // 获取目标版本数据
      final versionResponse = await _client
          .from('prompt_versions')
          .select()
          .eq('prompt_id', promptId)
          .eq('version_number', versionNumber)
          .single();

      // 更新主表数据
      final now = DateTime.now().toIso8601String();
      await _client
          .from('prompts')
          .update({
            'title': versionResponse['title'],
            'content': versionResponse['content'],
            'description': versionResponse['description'],
            'updated_at': now,
          })
          .eq('id', promptId)
          .eq('user_id', userId);

      // 创建新版本记录（标记为回滚）
      await _createNewVersionWithSummary(
          promptId,
          userId,
          versionResponse['title'],
          versionResponse['content'],
          versionResponse['description'],
          '回滚到版本 $versionNumber');

      return true;
    } catch (e) {
      LoggerUtil.error('Failed to rollback version',
          tag: 'PromptService', error: e);
      return false;
    }
  }

  /// 创建带自定义摘要的新版本（私有方法）
  Future<void> _createNewVersionWithSummary(
    String promptId,
    String userId,
    String title,
    String content,
    String description,
    String changeSummary,
  ) async {
    try {
      // 获取当前最大版本号
      final response = await _client
          .from('prompt_versions')
          .select('version_number')
          .eq('prompt_id', promptId)
          .order('version_number', ascending: false)
          .limit(1)
          .maybeSingle();

      final currentMaxVersion = response?['version_number'] ?? 0;
      final newVersionNumber = currentMaxVersion + 1;

      await _client.from('prompt_versions').insert({
        'prompt_id': promptId,
        'user_id': userId,
        'version_number': newVersionNumber,
        'title': title,
        'content': content,
        'description': description,
        'change_summary': changeSummary,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      LoggerUtil.error('Failed to create version',
          tag: 'PromptService', error: e);
    }
  }
}