import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'detail_state.dart';
import '../../data/models/prompt_model.dart';
import '../../data/services/prompt_service.dart';

/// 详情页面逻辑控制器
class DetailLogic extends GetxController {
  final DetailState state = DetailState();

  @override
  void onInit() {
    super.onInit();
    debugPrint("DetailLogic: 初始化");
    final promptId = Get.parameters['id'];
    if (promptId != null) {
      loadPromptDetail(promptId);
    } else {
      state.errorMessage.value = "未提供有效的 Prompt ID";
      state.isLoading.value = false;
    }
  }

  /// 加载 Prompt 详细信息
  Future<void> loadPromptDetail(String promptId) async {
    try {
      state.isLoading.value = true;
      state.errorMessage.value = '';
      debugPrint("DetailLogic: 开始加载 Prompt 详情, id: $promptId");

      final promptData = await PromptService.to.getPromptById(promptId);

      if (promptData != null) {
        state.prompt.value = promptData;
        debugPrint("DetailLogic: Prompt 加载成功, title: ${promptData.title}");
        // 异步加载版本历史
        loadVersionHistory(promptId);
      } else {
        state.errorMessage.value = "无法找到该 Prompt。可能已被删除或网络错误。";
        debugPrint("DetailLogic: 未找到 Prompt, id: $promptId");
      }
    } catch (e) {
      debugPrint("DetailLogic: 加载 Prompt 失败 - 错误: $e");
      state.errorMessage.value = "加载失败，请稍后重试。";
    } finally {
      state.isLoading.value = false;
    }
  }

  /// 加载版本历史
  Future<void> loadVersionHistory(String promptId) async {
    try {
      debugPrint("DetailLogic: 加载版本历史...");
      final versionData = await PromptService.to.getPromptVersions(promptId);
      state.versions.assignAll(versionData);
      debugPrint("DetailLogic: 版本历史加载完成, 共 ${versionData.length} 个版本");
    } catch (e) {
      debugPrint("DetailLogic: 加载版本历史失败 - 错误: $e");
      // 这是一个非关键操作，加载失败时只打印日志，不向用户显示错误
    }
  }

  // --- UI 交互方法 ---

  /// 切换预览模式
  void togglePreviewMode() {
    state.isPreviewMode.value = !state.isPreviewMode.value;
  }

  /// 复制内容到剪贴板
  void copyContentToClipboard() {
    final content = state.prompt.value?.content;
    if (content != null && content.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: content));
      Get.snackbar(
        '复制成功',
        'Prompt 内容已复制到剪贴板',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    }
  }

  /// 切换收藏状态
  Future<void> toggleFavorite() async {
    final currentPrompt = state.prompt.value;
    if (currentPrompt == null) return;

    final isCurrentlyFavorite = currentPrompt.metadata['isFavorite'] == true;

    // 立即更新UI，提供即时反馈
    final newMetadata = Map<String, dynamic>.from(currentPrompt.metadata);
    newMetadata['isFavorite'] = !isCurrentlyFavorite;

    // 💡 移除 copyWith
    state.prompt.value = PromptModel(
        id: currentPrompt.id,
        userId: currentPrompt.userId,
        title: currentPrompt.title,
        description: currentPrompt.description,
        content: currentPrompt.content,
        category: currentPrompt.category,
        tags: currentPrompt.tags,
        status: currentPrompt.status,
        isPublic: currentPrompt.isPublic,
        language: currentPrompt.language,
        versionNumber: currentPrompt.versionNumber,
        likeCount: currentPrompt.likeCount,
        favoriteCount: currentPrompt.favoriteCount,
        viewCount: currentPrompt.viewCount,
        usageCount: currentPrompt.usageCount,
        createdAt: currentPrompt.createdAt,
        updatedAt: DateTime.now(), // 更新时间
        filePath: currentPrompt.filePath,
        fileFormat: currentPrompt.fileFormat,
        metadata: newMetadata, // 使用新的 metadata
        templateVariables: currentPrompt.templateVariables);

    try {
      // 在后台同步到服务器
      await PromptService.to.updatePrompt(state.prompt.value!);
      Get.snackbar(
        !isCurrentlyFavorite ? '已收藏' : '已取消收藏',
        '操作成功',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      // 如果失败，回滚UI状态并提示用户
      newMetadata['isFavorite'] = isCurrentlyFavorite; // 恢复
      // ... 再次创建 PromptModel 实例以回滚 ...
      Get.snackbar('操作失败', '请检查网络后重试', snackPosition: SnackPosition.BOTTOM);
    }
  }
}
