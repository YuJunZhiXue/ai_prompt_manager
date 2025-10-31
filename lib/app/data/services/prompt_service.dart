import 'package:flutter/material.dart';
import 'package:prompt_manager/app/core/utils/uuid_util.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';
import 'auth_service.dart';
import '../models/prompt_model.dart';
import 'package:get/get.dart';

/// 提示词服务类 - Prompt Service
///
/// 🎯 作用:
/// 核心服务之一，专门负责与 Supabase 后端 `prompts` 表相关的所有数据操作（CRUD）。
/// 这是应用云端数据同步的命脉。
class PromptService extends GetxService {
  static PromptService get to => Get.find();
  static final SupabaseClient _client = SupabaseService.client();

  /// 创建新提示词
  Future<PromptModel> createPrompt(PromptModel prompt) async {
    debugPrint("PromptService: 创建新提示词, title: ${prompt.title}");
    try {
      final userId = AuthService.to.getCurrentUserId();
      if (userId == null) throw Exception('用户未登录');

      final promptData = prompt.toJson();
      promptData['user_id'] = userId;
      promptData['created_at'] = DateTime.now().toIso8601String();
      promptData['updated_at'] = DateTime.now().toIso8601String();
      promptData['id'] = UuidUtil.generate();

      final response =
          await _client.from('prompts').insert(promptData).select().single();
      final createdPrompt = PromptModel.fromJson(response);

      await _createInitialVersion(createdPrompt);
      return createdPrompt;
    } catch (e) {
      debugPrint("PromptService: 创建提示词失败 - 错误: $e");
      rethrow;
    }
  }

  /// 获取用户的所有提示词
  Future<List<PromptModel>> getUserPrompts({String? userId}) async {
    debugPrint("PromptService: 获取用户提示词, userId: $userId");
    try {
      final targetUserId = userId ?? AuthService.to.getCurrentUserId();
      if (targetUserId == null) return [];

      final response = await _client
          .from('prompts')
          .select()
          .eq('user_id', targetUserId)
          .order('updated_at', ascending: false);
      return response.map((json) => PromptModel.fromJson(json)).toList();
    } catch (e) {
      debugPrint("PromptService: 获取用户提示词失败 - 错误: $e");
      return [];
    }
  }

  /// 根据ID获取单个提示词
  Future<PromptModel?> getPromptById(String promptId) async {
    debugPrint("PromptService: 获取提示词详情, id: $promptId");
    try {
      final response = await _client
          .from('prompts')
          .select()
          .eq('id', promptId)
          .maybeSingle();
      if (response == null) return null;
      return PromptModel.fromJson(response);
    } catch (e) {
      debugPrint("PromptService: 获取提示词失败 - 错误: $e");
      return null;
    }
  }

  /// ✨ [补全] 获取公开的提示词
  Future<List<PromptModel>> getPublicPrompts({int limit = 20}) async {
    debugPrint("PromptService: 获取公开提示词, limit: $limit");
    try {
      final response = await _client
          .from('prompts')
          .select()
          .eq('is_public', true)
          .eq('status', 'published')
          .order('updated_at', ascending: false)
          .limit(limit);
      return response.map((json) => PromptModel.fromJson(json)).toList();
    } catch (e) {
      debugPrint("PromptService: 获取公开提示词失败 - 错误: $e");
      return [];
    }
  }

  /// 更新提示词
  Future<void> updatePrompt(PromptModel prompt,
      {bool createNewVersion = false}) async {
    debugPrint("PromptService: 更新提示词, id: ${prompt.id}");
    try {
      final userId = AuthService.to.getCurrentUserId();
      if (userId == null || userId != prompt.userId) throw Exception('无权限更新');

      final updateData = prompt.toJson();
      updateData['updated_at'] = DateTime.now().toIso8601String();

      await _client.from('prompts').update(updateData).eq('id', prompt.id);

      if (createNewVersion) await _createNewVersion(prompt);
    } catch (e) {
      debugPrint("PromptService: 更新提示词失败 - 错误: $e");
      rethrow;
    }
  }

  /// 删除提示词
  Future<void> deletePrompt(String promptId) async {
    debugPrint("PromptService: 开始删除提示词, id: $promptId");
    try {
      final userId = AuthService.to.getCurrentUserId();
      if (userId == null) throw Exception('用户未登录');

      // 检查权限
      final prompt = await getPromptById(promptId);
      if (prompt == null || prompt.userId != userId) {
        throw Exception('无权限删除此提示词');
      }

      // 删除相关版本
      await _client.from('prompt_versions').delete().eq('prompt_id', promptId);
      // 删除提示词
      await _client.from('prompts').delete().eq('id', promptId);
      debugPrint("PromptService: 提示词删除成功");
    } catch (e) {
      debugPrint("PromptService: 删除提示词失败 - 错误: $e");
      rethrow;
    }
  }

  /// ✨ [补全] 获取提示词的版本历史
  Future<List<Map<String, dynamic>>> getPromptVersions(String promptId) async {
    debugPrint("PromptService: 获取版本历史, promptId: $promptId");
    try {
      final response = await _client
          .from('prompt_versions')
          .select()
          .eq('prompt_id', promptId)
          .order('version_number', ascending: false);
      return response.cast<Map<String, dynamic>>();
    } catch (e) {
      debugPrint("PromptService: 获取版本历史失败 - 错误: $e");
      return [];
    }
  }

  /// ✨ [补全] 回滚到指定版本
  Future<bool> rollbackToVersion(String promptId, int versionNumber) async {
    debugPrint(
        "PromptService: 回滚版本, promptId: $promptId, version: $versionNumber");
    try {
      final userId = AuthService.to.getCurrentUserId();
      if (userId == null) throw Exception('用户未登录');

      final versionResponse = await _client
          .from('prompt_versions')
          .select()
          .eq('prompt_id', promptId)
          .eq('version_number', versionNumber)
          .single();

      await _client.from('prompts').update({
        'title': versionResponse['title'],
        'content': versionResponse['content'],
        'description': versionResponse['description'],
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', promptId);

      // ... 可以在此创建一个新的版本记录来标记这次回滚 ...
      return true;
    } catch (e) {
      debugPrint("PromptService: 回滚版本失败 - 错误: $e");
      return false;
    }
  }

  /// 创建初始版本（私有方法）
  Future<void> _createInitialVersion(PromptModel prompt) async {
    // 私有方法被公共方法中的 try-catch 包裹，这里的 catch 可以只打印日志。
    try {
      debugPrint("PromptService: (内部)创建初始版本, promptId: ${prompt.id}");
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
      debugPrint("PromptService: (内部)初始版本创建成功");
    } catch (e) {
      debugPrint("PromptService: (内部)创建初始版本失败 - 错误: $e");
    }
  }

  /// 创建新版本（私有方法）
  Future<void> _createNewVersion(PromptModel prompt) async {
    try {
      debugPrint("PromptService: (内部)创建新版本, promptId: ${prompt.id}");
      // ... 实现逻辑 ...
    } catch (e) {
      debugPrint("PromptService: (内部)创建新版本失败 - 错误: $e");
    }
  }
}
