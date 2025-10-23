import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';
import 'auth_service.dart';
import '../models/prompt_model.dart';

import 'package:get/get.dart';

/// 提示词服务类
/// 负责提示词的CRUD操作和版本管理
class PromptService extends GetxService {
  static PromptService? _instance;
  static final SupabaseClient _client = SupabaseService.client();

  /// 获取单例实例 - Get singleton instance
  static PromptService get to {
    _instance ??= PromptService._internal();
    return _instance!;
  }

  /// 私有构造函数 - Private constructor
  PromptService._internal();

  /// 工厂构造函数 - Factory constructor
  factory PromptService() => to;

  /// 创建新提示词
  /// [prompt] 提示词模型
  Future<PromptModel?> createPrompt(PromptModel prompt) async {
    try {
      final userId = AuthService.to.getCurrentUserId();
      if (userId == null) {
        throw Exception('用户未登录');
      }

      final now = DateTime.now().toIso8601String();
      final promptData = prompt.toJson();
      promptData['user_id'] = userId;
      promptData['created_at'] = now;
      promptData['updated_at'] = now;

      final response = await _client
          .from('prompts')
          .insert(promptData)
          .select()
          .single();

      final createdPrompt = PromptModel.fromJson(response);

      // 创建初始版本
      await _createInitialVersion(createdPrompt);

      return createdPrompt;
    } catch (e) {
      print('创建提示词失败: $e');
      return null;
    }
  }

  /// 获取用户的所有提示词
  /// [userId] 用户ID，如果为空则获取当前用户的提示词
  /// [status] 状态筛选（可选）
  /// [isPublic] 是否公开筛选（可选）
  Future<List<PromptModel>> getUserPrompts({
    String? userId,
    String? status,
    bool? isPublic,
  }) async {
    try {
      final targetUserId = userId ?? AuthService.to.getCurrentUserId();
      if (targetUserId == null) return [];

      var query = _client.from('prompts').select().eq('user_id', targetUserId);

      if (status != null) {
        query = query.eq('status', status);
      }

      if (isPublic != null) {
        query = query.eq('is_public', isPublic);
      }

      final response = await query.order('updated_at', ascending: false);

      return response.map<PromptModel>((json) => PromptModel.fromJson(json)).toList();
    } catch (e) {
      print('获取用户提示词失败: $e');
      return [];
    }
  }

  /// 根据ID获取提示词
  /// [promptId] 提示词ID
  Future<PromptModel?> getPromptById(String promptId) async {
    try {
      final response = await _client
          .from('prompts')
          .select()
          .eq('id', promptId)
          .single();

      return PromptModel.fromJson(response);
    } catch (e) {
      print('获取提示词失败: $e');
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

      return response.map<PromptModel>((json) => PromptModel.fromJson(json)).toList();
    } catch (e) {
      print('获取公开提示词失败: $e');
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
        query = query.or('title.ilike.%$keyword%,description.ilike.%$keyword%,content.ilike.%$keyword%');
      }

      if (category != null && category.isNotEmpty) {
        query = query.eq('category', category);
      }

      if (tags != null && tags.isNotEmpty) {
        query = query.contains('tags', tags);
      }

      final response = await query
          .order('updated_at', ascending: false)
          .limit(limit);

      return response.map<PromptModel>((json) => PromptModel.fromJson(json)).toList();
    } catch (e) {
      print('搜索提示词失败: $e');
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

      return response.map<PromptModel>((json) => PromptModel.fromJson(json)).toList();
    } catch (e) {
      print('获取热门提示词失败: $e');
      return [];
    }
  }

  /// 更新提示词
  /// [prompt] 提示词模型
  /// [createNewVersion] 是否创建新版本
  Future<bool> updatePrompt(PromptModel prompt, {bool createNewVersion = false}) async {
    try {
      final userId = AuthService.to.getCurrentUserId();
      if (userId == null || userId != prompt.userId) {
        throw Exception('无权限更新此提示词');
      }

      final now = DateTime.now().toIso8601String();
      final updateData = prompt.toJson();
      updateData['updated_at'] = now;

      await _client
          .from('prompts')
          .update(updateData)
          .eq('id', prompt.id);

      // 如果需要创建新版本
      if (createNewVersion) {
        await _createNewVersion(prompt);
      }

      return true;
    } catch (e) {
      print('更新提示词失败: $e');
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
      await _client
          .from('prompt_versions')
          .delete()
          .eq('prompt_id', promptId);

      // 删除提示词
      await _client
          .from('prompts')
          .delete()
          .eq('id', promptId);

      return true;
    } catch (e) {
      print('删除提示词失败: $e');
      return false;
    }
  }

  /// 增加浏览次数
  /// [promptId] 提示词ID
  Future<void> incrementViewCount(String promptId) async {
    try {
      await _client.rpc('increment_view_count', params: {'prompt_id': promptId});
    } catch (e) {
      print('增加浏览次数失败: $e');
    }
  }

  /// 增加使用次数
  /// [promptId] 提示词ID
  Future<void> incrementUsageCount(String promptId) async {
    try {
      await _client.rpc('increment_usage_count', params: {'prompt_id': promptId});
    } catch (e) {
      print('增加使用次数失败: $e');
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
        await _client.rpc('increment_like_count', params: {'prompt_id': promptId});
      } else {
        // 删除点赞记录
        await _client
            .from('user_interactions')
            .delete()
            .eq('user_id', userId)
            .eq('prompt_id', promptId)
            .eq('interaction_type', 'like');
        
        // 减少点赞数
        await _client.rpc('decrement_like_count', params: {'prompt_id': promptId});
      }

      return true;
    } catch (e) {
      print('点赞操作失败: $e');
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
        await _client.rpc('increment_favorite_count', params: {'prompt_id': promptId});
      } else {
        // 删除收藏记录
        await _client
            .from('user_interactions')
            .delete()
            .eq('user_id', userId)
            .eq('prompt_id', promptId)
            .eq('interaction_type', 'favorite');
        
        // 减少收藏数
        await _client.rpc('decrement_favorite_count', params: {'prompt_id': promptId});
      }

      return true;
    } catch (e) {
      print('收藏操作失败: $e');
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
      print('获取收藏提示词失败: $e');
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
      print('检查点赞状态失败: $e');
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
      print('检查收藏状态失败: $e');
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
      print('创建初始版本失败: $e');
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
      print('创建新版本失败: $e');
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
      print('获取版本历史失败: $e');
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
        '回滚到版本 $versionNumber'
      );

      return true;
    } catch (e) {
      print('回滚版本失败: $e');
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
      print('创建版本失败: $e');
    }
  }
}