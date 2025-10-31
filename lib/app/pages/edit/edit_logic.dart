import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'edit_state.dart';
import '../../data/models/prompt_model.dart';
import '../../data/services/prompt_service.dart';
import '../../data/services/auth_service.dart';
import '../../core/utils/uuid_util.dart';

/// 编辑页面逻辑控制器
class EditLogic extends GetxController {
  final EditState state = EditState();

  @override
  void onInit() {
    super.onInit();
    debugPrint("EditLogic: 初始化");
    _initializeData();
    // 添加监听器以检测变化
    state.titleController
        .addListener(() => state.hasUnsavedChanges.value = true);
    state.descriptionController
        .addListener(() => state.hasUnsavedChanges.value = true);
    state.contentController
        .addListener(() => state.hasUnsavedChanges.value = true);
  }

  @override
  void onClose() {
    debugPrint("EditLogic: 销毁");
    state.dispose();
    super.onClose();
  }

  /// 初始化数据（加载现有 Prompt 或准备新建）
  Future<void> _initializeData() async {
    try {
      state.isLoading.value = true;
      final promptId = Get.parameters['id'];

      if (promptId != null) {
        state.isNewPrompt.value = false;
        state.promptId.value = promptId;
        debugPrint("EditLogic: 编辑模式,加载 Prompt, id: $promptId");
        final prompt = await PromptService.to.getPromptById(promptId);
        if (prompt != null) {
          _fillFormWithData(prompt);
          state.hasUnsavedChanges.value = false; // 加载后重置未保存状态
        } else {
          throw Exception("未找到要编辑的 Prompt");
        }
      } else {
        state.isNewPrompt.value = true;
        debugPrint("EditLogic: 新建模式");
        state.hasUnsavedChanges.value = false;
      }
    } catch (e) {
      state.errorMessage.value = "加载数据失败: $e";
    } finally {
      state.isLoading.value = false;
    }
  }

  /// 使用 Prompt 数据填充表单
  void _fillFormWithData(PromptModel prompt) {
    state.titleController.text = prompt.title;
    state.descriptionController.text = prompt.description;
    state.contentController.text = prompt.content;
    state.selectedCategory.value = prompt.category;
    state.selectedTags.assignAll(prompt.tags);
    state.selectedFormat.value = prompt.fileFormat;
    state.variables.assignAll(prompt.templateVariables);
  }

  /// 保存 Prompt (核心逻辑)
  Future<void> savePrompt() async {
    if (state.titleController.text.trim().isEmpty) {
      state.titleError.value = '标题不能为空';
      return;
    }
    state.titleError.value = '';

    try {
      state.isSaving.value = true;
      state.errorMessage.value = '';
      debugPrint("EditLogic: 开始保存 Prompt...");

      final userId = AuthService.to.getCurrentUserId();
      if (userId == null) throw Exception("用户未登录");

      // 💡 移除 copyWith
      final promptToSave = PromptModel(
        id: state.isNewPrompt.value
            ? UuidUtil.generate()
            : state.promptId.value,
        userId: userId,
        title: state.titleController.text.trim(),
        description: state.descriptionController.text.trim(),
        content: state.contentController.text.trim(),
        category: state.selectedCategory.value,
        tags: state.selectedTags.toList(),
        fileFormat: state.selectedFormat.value,
        templateVariables: state.variables.toList(),
        // 以下字段在新建时使用默认值，在更新时由服务器处理
        createdAt: state.isNewPrompt.value
            ? DateTime.now()
            : (await PromptService.to.getPromptById(state.promptId.value))!
                .createdAt,
        updatedAt: DateTime.now(),
        status: 'draft',
        isPublic: false,
        language: 'zh',
        versionNumber: 1,
        likeCount: 0,
        favoriteCount: 0,
        viewCount: 0,
        usageCount: 0,
        metadata: {},
      );

      if (state.isNewPrompt.value) {
        await PromptService.to.createPrompt(promptToSave);
        debugPrint("EditLogic: 新 Prompt 创建成功");
      } else {
        await PromptService.to.updatePrompt(promptToSave);
        debugPrint("EditLogic: Prompt 更新成功");
      }

      state.hasUnsavedChanges.value = false;
      Get.back(result: true); // 返回 true 表示保存成功
      Get.snackbar('成功', 'Prompt 已保存',
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      debugPrint("EditLogic: 保存失败 - 错误: $e");
      state.errorMessage.value = "保存失败: $e";
      Get.snackbar('失败', '保存失败，请稍后重试',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      state.isSaving.value = false;
    }
  }

  // --- UI 交互方法 ---
  void onCategoryChanged(String? value) {
    if (value != null) {
      state.selectedCategory.value = value;
      state.hasUnsavedChanges.value = true;
    }
  }

  void addTag(String tag) {
    if (tag.isNotEmpty) {
      state.selectedTags.add(tag);
      state.hasUnsavedChanges.value = true;
    }
  }

  void removeTag(String tag) {
    state.selectedTags.remove(tag);
    state.hasUnsavedChanges.value = true;
  }
}
