import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'detail_state.dart';
import '../../data/models/prompt_model.dart';
import '../../data/services/storage_service.dart';
import '../../data/services/prompt_service.dart';
import '../../core/utils/logger_util.dart';
import '../../core/utils/uuid_util.dart';

/// 详情页面逻辑控制器 - Detail Page Logic Controller
/// 处理详情页面的业务逻辑，包括数据加载、操作处理、状态管理等
class DetailLogic extends GetxController {
  final DetailState state = DetailState();

  @override
  void onInit() {
    super.onInit();
    LoggerUtil.debug('DetailLogic initialized', tag: 'DetailLogic');
    _initializeData();
  }

  @override
  void onClose() {
    LoggerUtil.debug('DetailLogic disposed', tag: 'DetailLogic');
    state.dispose();
    super.onClose();
  }

  /// 初始化数据 - Initialize Data
  void _initializeData() {
    final promptId = Get.parameters['id'];
    LoggerUtil.debug('Initializing data with promptId: $promptId', tag: 'DetailLogic');
    
    if (promptId != null && promptId.isNotEmpty) {
      // 验证和标准化 Prompt ID
      final validatedId = UuidUtil.validatePromptId(promptId);
      if (validatedId != promptId) {
        LoggerUtil.warning('Prompt ID was normalized: $promptId -> $validatedId', tag: 'DetailLogic');
      }
      
      // 默认进入预览模式 - Default to preview mode
      state.isPreviewMode.value = true;
      loadPromptDetail(validatedId);
    } else {
      LoggerUtil.error('Invalid Prompt ID provided', tag: 'DetailLogic');
      _showErrorAndGoBack('无效的 Prompt ID');
    }
  }

  /// 加载 Prompt 详情 - Load Prompt Detail
  Future<void> loadPromptDetail(String promptId) async {
    LoggerUtil.operation('LoadPromptDetail', 'Started', details: 'ID: $promptId');
    
    try {
      state.isLoading.value = true;
      state.error.value = '';

      PromptModel? prompt;

      // 首先尝试从云端加载（支持默认数据）- First try to load from cloud (supports default data)
      try {
        LoggerUtil.debug('Attempting to load from cloud service', tag: 'DetailLogic');
        final promptService = Get.find<PromptService>();
        prompt = await promptService.getPromptById(promptId);
        
        if (prompt != null) {
          LoggerUtil.info('Successfully loaded prompt from cloud', tag: 'DetailLogic', data: {'id': promptId, 'title': prompt.title});
        }
      } catch (e) {
        LoggerUtil.warning('Cloud loading failed, trying local storage', tag: 'DetailLogic', error: e);
      }

      // 如果云端加载失败，尝试从本地存储加载 - If cloud loading fails, try local storage
      if (prompt == null) {
        try {
          LoggerUtil.debug('Attempting to load from local storage', tag: 'DetailLogic');
          final storageService = Get.find<StorageService>();
          prompt = await storageService.loadPrompt(promptId);
          
          if (prompt != null) {
            LoggerUtil.info('Successfully loaded prompt from local storage', tag: 'DetailLogic', data: {'id': promptId, 'title': prompt.title});
          }
        } catch (e) {
          LoggerUtil.error('Local storage loading failed', tag: 'DetailLogic', error: e);
        }
      }

      if (prompt != null) {
        state.prompt.value = prompt;

        // 加载版本历史 - Load Version History
        await _loadVersionHistory(promptId);

        // 只有非默认数据才增加使用次数 - Only increment usage count for non-default data
        if (!_isDefaultData(prompt)) {
          await _incrementUsageCount(prompt);
        } else {
          LoggerUtil.debug('Skipping usage count increment for default data', tag: 'DetailLogic');
        }

        LoggerUtil.operation('LoadPromptDetail', 'Completed', details: 'Successfully loaded: ${prompt.title}');
      } else {
        final errorMsg = '无法加载 Prompt 详情';
        state.error.value = errorMsg;
        LoggerUtil.error('Failed to load prompt detail', tag: 'DetailLogic', error: 'PromptId: $promptId');
        
        _showErrorSnackbar(
          '错误',
          '无法加载 Prompt 详情，请检查网络连接或重试',
        );
      }
    } catch (e, stackTrace) {
      final errorMsg = '加载失败: $e';
      state.error.value = errorMsg;
      LoggerUtil.error('Exception occurred while loading prompt detail', 
                      tag: 'DetailLogic', error: e, stackTrace: stackTrace);
      
      _showErrorSnackbar('错误', '加载失败，请重试');
    } finally {
      state.isLoading.value = false;
      LoggerUtil.debug('Load prompt detail operation completed', tag: 'DetailLogic');
    }
  }



  /// 加载版本历史 - Load Version History
  Future<void> _loadVersionHistory(String promptId) async {
    try {
      LoggerUtil.debug('Loading version history for prompt: $promptId', tag: 'DetailLogic');
      final storageService = Get.find<StorageService>();
      final versionData = await storageService.getVersionHistory(promptId);
      final versions =
          versionData.map((v) => v['version']?.toString() ?? '').toList();
      state.versions.assignAll(versions);
      LoggerUtil.debug('Loaded ${versions.length} versions', tag: 'DetailLogic');
    } catch (e) {
      LoggerUtil.warning('Failed to load version history', tag: 'DetailLogic', error: e);
    }
  }

  /// 增加使用次数 - Increment Usage Count
  Future<void> _incrementUsageCount(PromptModel prompt) async {
    try {
      LoggerUtil.debug('Incrementing usage count for prompt: ${prompt.id}', tag: 'DetailLogic');
      final storageService = Get.find<StorageService>();
      
      // 创建更新后的 Prompt 对象
      final updatedPrompt = prompt.copyWith(
        usageCount: prompt.usageCount + 1,
        updatedAt: DateTime.now(),
      );
      
      // 保存更新后的 Prompt
      await storageService.savePrompt(updatedPrompt);
      
      // 更新状态
      state.prompt.value = updatedPrompt;
      LoggerUtil.info('Usage count incremented', tag: 'DetailLogic', 
                     data: {'promptId': prompt.id, 'newCount': updatedPrompt.usageCount});
    } catch (e) {
      LoggerUtil.warning('Failed to increment usage count', tag: 'DetailLogic', error: e);
    }
  }

  /// 检查是否为默认数据 - Check if is default data
  bool _isDefaultData(PromptModel prompt) {
    // 检查用户ID是否为系统特殊值
    if (UuidUtil.isSystemId(prompt.userId)) {
      return true;
    }
    
    // 检查元数据中的默认标记
    if (prompt.metadata['isDefault'] == true) {
      return true;
    }
    
    return false;
  }

  /// 复制内容到剪贴板 - Copy Content to Clipboard
  Future<void> copyToClipboard() async {
    try {
      final prompt = state.prompt.value;
      if (prompt == null) {
        LoggerUtil.warning('Cannot copy: prompt is null', tag: 'DetailLogic');
        return;
      }

      LoggerUtil.userAction('CopyToClipboard', screen: 'Detail', data: {'promptId': prompt.id});
      
      await Clipboard.setData(ClipboardData(text: prompt.content));
      
      _showSuccessSnackbar('已复制', 'Prompt 内容已复制到剪贴板');
      LoggerUtil.info('Content copied to clipboard', tag: 'DetailLogic');
    } catch (e) {
      LoggerUtil.error('Failed to copy to clipboard', tag: 'DetailLogic', error: e);
      _showErrorSnackbar('错误', '复制失败，请重试');
    }
  }

  /// 分享 Prompt - Share Prompt
  Future<void> sharePrompt() async {
    try {
      final prompt = state.prompt.value;
      if (prompt == null) {
        LoggerUtil.warning('Cannot share: prompt is null', tag: 'DetailLogic');
        return;
      }

      LoggerUtil.userAction('SharePrompt', screen: 'Detail', data: {'promptId': prompt.id});

      // 构建分享内容 - Build Share Content
      final shareContent = '''
${prompt.title}

${prompt.description.isNotEmpty ? '${prompt.description}\n\n' : ''}${prompt.content}

---
分类: ${prompt.category}
标签: ${prompt.tags.join(', ')}
格式: ${prompt.getFormat().toUpperCase()}
版本: ${prompt.versionNumber}
''';

      // 复制到剪贴板 - Copy to Clipboard
      await Clipboard.setData(ClipboardData(text: shareContent));

      _showSuccessSnackbar('已复制', 'Prompt 内容已复制到剪贴板');
      LoggerUtil.info('Prompt shared successfully', tag: 'DetailLogic');
    } catch (e) {
      LoggerUtil.error('Failed to share prompt', tag: 'DetailLogic', error: e);
      _showErrorSnackbar('错误', '分享失败，请重试');
    }
  }

  /// 切换收藏状态 - Toggle Favorite Status
  Future<void> toggleFavorite() async {
    try {
      final prompt = state.prompt.value;
      if (prompt == null) {
        LoggerUtil.warning('Cannot toggle favorite: prompt is null', tag: 'DetailLogic');
        return;
      }

      LoggerUtil.userAction('ToggleFavorite', screen: 'Detail', data: {'promptId': prompt.id});

      final storageService = Get.find<StorageService>();
      final currentFavoriteStatus = prompt.metadata['isFavorite'] == true;
      
      // 创建更新后的 Prompt 对象
      final updatedMetadata = Map<String, dynamic>.from(prompt.metadata);
      updatedMetadata['isFavorite'] = !currentFavoriteStatus;
      
      final updatedPrompt = prompt.copyWith(
        metadata: updatedMetadata,
        updatedAt: DateTime.now(),
      );
      
      // 保存更新后的 Prompt
      await storageService.savePrompt(updatedPrompt);
      
      // 更新状态
      state.prompt.value = updatedPrompt;
      
      final statusText = !currentFavoriteStatus ? '已收藏' : '已取消收藏';
      _showSuccessSnackbar(statusText, 'Prompt "${prompt.title}" $statusText');
      
      LoggerUtil.dataChange('Prompt', 'FavoriteToggled', 
                           id: prompt.id, 
                           oldValue: currentFavoriteStatus, 
                           newValue: !currentFavoriteStatus);
    } catch (e) {
      LoggerUtil.error('Failed to toggle favorite status', tag: 'DetailLogic', error: e);
      _showErrorSnackbar('错误', '操作失败，请重试');
    }
  }

  /// 切换预览模式 - Toggle Preview Mode
  void togglePreviewMode() {
    final oldMode = state.isPreviewMode.value;
    state.isPreviewMode.value = !oldMode;

    LoggerUtil.userAction('TogglePreviewMode', screen: 'Detail', 
                         data: {'newMode': state.isPreviewMode.value ? 'preview' : 'detail'});

    // 显示模式切换提示 - Show mode switch notification
    final modeText = state.isPreviewMode.value ? '预览模式' : '详情模式';
    final descText = state.isPreviewMode.value ? '当前为预览模式，可以查看内容' : '当前为详情模式，可以查看完整信息';
    
    _showInfoSnackbar(modeText, descText);
  }

  /// 使用 Prompt - Use Prompt
  void usePrompt() {
    final prompt = state.prompt.value;
    if (prompt == null) return;

    if (prompt.getHasTemplateVariables()) {
      // 如果有模板变量，显示变量填写对话框 - Show Variable Input Dialog if Has Template Variables
      _showVariableInputDialog(prompt);
    } else {
      // 直接复制内容 - Copy Content Directly
      copyContent();
    }
  }

  /// 显示变量输入对话框 - Show Variable Input Dialog
  void _showVariableInputDialog(PromptModel prompt) {
    final variableControllers = <String, TextEditingController>{};

    // 为每个变量创建控制器 - Create Controller for Each Variable
    for (final variable in prompt.templateVariables) {
      variableControllers[variable.name] = TextEditingController(
        text: variable.defaultValue,
      );
    }

    Get.dialog(
      AlertDialog(
        title: const Text('填写模板变量'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: prompt.templateVariables.map((variable) {
                final controller = variableControllers[variable.name]!;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            variable.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (variable.isRequired) ...[
                            const SizedBox(width: 4),
                            const Text(
                              '*',
                              style: TextStyle(color: Colors.red),
                            ),
                          ],
                        ],
                      ),
                      if (variable.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          variable.description,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      TextField(
                        controller: controller,
                        maxLines: variable.type == 'multiline' ? 3 : 1,
                        decoration: InputDecoration(
                          hintText: variable.defaultValue.isNotEmpty
                              ? variable.defaultValue
                              : '请输入${variable.name}',
                          border: const OutlineInputBorder(),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              // 清理控制器 - Clean Up Controllers
              for (final controller in variableControllers.values) {
                controller.dispose();
              }
              Get.back();
            },
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              _processVariableInput(prompt, variableControllers);
            },
            child: const Text('生成'),
          ),
        ],
      ),
    );
  }

  /// 处理变量输入 - Process Variable Input
  void _processVariableInput(
    PromptModel prompt,
    Map<String, TextEditingController> controllers,
  ) {
    try {
      final values = <String, String>{};

      // 收集变量值 - Collect Variable Values
      for (final entry in controllers.entries) {
        values[entry.key] = entry.value.text.trim();
      }

      // 检查必需变量 - Check Required Variables
      final missingRequired = prompt.getMissingRequiredVariables(values);
      if (missingRequired.isNotEmpty) {
        Get.snackbar(
          '错误',
          '请填写必需变量: ${missingRequired.join(', ')}',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red[100],
          colorText: Colors.red[800],
        );
        return;
      }

      // 替换变量并复制 - Replace Variables and Copy
      final processedContent = prompt.replaceVariables(values);
      Clipboard.setData(ClipboardData(text: processedContent));

      // 清理控制器 - Clean Up Controllers
      for (final controller in controllers.values) {
        controller.dispose();
      }

      Get.back();
      Get.snackbar(
        '已生成',
        '处理后的 Prompt 已复制到剪贴板',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green[100],
        colorText: Colors.green[800],
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      LoggerUtil.error('Failed to process variable input', tag: 'DetailLogic', error: e);
      _showErrorSnackbar('错误', '处理失败，请重试');
    }
  }

  /// 处理菜单操作 - Handle Menu Action
  void handleMenuAction(String action) {
    switch (action) {
      case 'edit':
        editPrompt();
        break;
      case 'duplicate':
        _duplicatePrompt();
        break;
      case 'export':
        _exportPrompt();
        break;
      case 'versions':
        viewVersionHistory();
        break;
      case 'delete':
        deletePrompt();
        break;
    }
  }

  /// 编辑 Prompt - Edit Prompt
  void editPrompt() {
    final prompt = state.prompt.value;
    if (prompt == null) {
      LoggerUtil.warning('Cannot edit: prompt is null', tag: 'DetailLogic');
      return;
    }

    LoggerUtil.userAction('EditPrompt', screen: 'Detail', data: {'promptId': prompt.id});
    
    // 检查是否为默认数据
    if (_isDefaultData(prompt)) {
      _showErrorSnackbar('无法编辑', '默认数据不允许编辑');
      return;
    }

    Get.toNamed('/edit', arguments: {'promptId': prompt.id});
  }

  /// 删除 Prompt - Delete Prompt
  Future<void> deletePrompt() async {
    final prompt = state.prompt.value;
    if (prompt == null) {
      LoggerUtil.warning('Cannot delete: prompt is null', tag: 'DetailLogic');
      return;
    }

    // 检查是否为默认数据
    if (_isDefaultData(prompt)) {
      _showErrorSnackbar('无法删除', '默认数据不允许删除');
      return;
    }

    LoggerUtil.userAction('DeletePrompt', screen: 'Detail', data: {'promptId': prompt.id});

    // 显示确认对话框
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除 "${prompt.title}" 吗？此操作不可撤销。'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final storageService = Get.find<StorageService>();
        await storageService.deletePrompt(prompt.id);
        
        LoggerUtil.dataChange('Prompt', 'Deleted', id: prompt.id);
        _showSuccessSnackbar('已删除', 'Prompt "${prompt.title}" 已删除');
        
        Get.back(); // 返回上一页
      } catch (e) {
        LoggerUtil.error('Failed to delete prompt', tag: 'DetailLogic', error: e);
        _showErrorSnackbar('删除失败', '删除 Prompt 时发生错误，请重试');
      }
    }
  }

  /// 显示错误提示并返回 - Show Error and Go Back
  void _showErrorAndGoBack(String message) {
    _showErrorSnackbar('错误', message);
    Get.back();
  }

  /// 显示成功提示 - Show Success Snackbar
  void _showSuccessSnackbar(String title, String message) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.green[100],
      colorText: Colors.green[800],
      duration: const Duration(seconds: 2),
    );
  }

  /// 显示错误提示 - Show Error Snackbar
  void _showErrorSnackbar(String title, String message) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.red[100],
      colorText: Colors.red[800],
      duration: const Duration(seconds: 3),
    );
  }

  /// 显示信息提示 - Show Info Snackbar
  void _showInfoSnackbar(String title, String message) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.blue[100],
      colorText: Colors.blue[800],
      duration: const Duration(seconds: 2),
    );
  }

  /// 刷新数据 - Refresh Data
  Future<void> refreshData() async {
    final prompt = state.prompt.value;
    if (prompt != null) {
      await loadPromptDetail(prompt.id);
    }
  }

  /// 复制 Prompt - Duplicate Prompt
  void _duplicatePrompt() {
    final prompt = state.prompt.value;
    if (prompt == null) {
      LoggerUtil.warning('Cannot duplicate: prompt is null', tag: 'DetailLogic');
      return;
    }

    LoggerUtil.userAction('DuplicatePrompt', screen: 'Detail', data: {'promptId': prompt.id});
    
    // 跳转到编辑页面，传递复制标识
    Get.toNamed('/edit', arguments: {'promptId': prompt.id, 'isDuplicate': true});
  }

  /// 导出 Prompt - Export Prompt
  void _exportPrompt() {
    final prompt = state.prompt.value;
    if (prompt == null) {
      LoggerUtil.warning('Cannot export: prompt is null', tag: 'DetailLogic');
      return;
    }

    LoggerUtil.userAction('ExportPrompt', screen: 'Detail', data: {'promptId': prompt.id});
    
    // 构建导出内容
    final exportContent = '''
{
  "id": "${prompt.id}",
  "title": "${prompt.title}",
  "description": "${prompt.description}",
  "content": "${prompt.content}",
  "category": "${prompt.category}",
  "tags": ${prompt.tags.map((tag) => '"$tag"').toList()},
  "format": "${prompt.getFormat()}",
  "version": "${prompt.versionNumber}",
  "createdAt": "${prompt.createdAt.toIso8601String()}",
  "updatedAt": "${prompt.updatedAt.toIso8601String()}"
}
''';

    // 复制到剪贴板
    Clipboard.setData(ClipboardData(text: exportContent));
    _showSuccessSnackbar('已导出', 'Prompt 已导出到剪贴板');
  }

  /// 查看版本历史 - View Version History
  void viewVersionHistory() {
    final prompt = state.prompt.value;
    if (prompt == null) {
      LoggerUtil.warning('Cannot view version history: prompt is null', tag: 'DetailLogic');
      return;
    }

    LoggerUtil.userAction('ViewVersionHistory', screen: 'Detail', data: {'promptId': prompt.id});
    
    // 跳转到版本历史页面
    Get.toNamed('/version', parameters: {'id': prompt.id});
  }

  /// 复制内容 - Copy Content
  void copyContent() {
    final prompt = state.prompt.value;
    if (prompt == null) {
      LoggerUtil.warning('Cannot copy content: prompt is null', tag: 'DetailLogic');
      return;
    }

    LoggerUtil.userAction('CopyContent', screen: 'Detail', data: {'promptId': prompt.id});
    
    Clipboard.setData(ClipboardData(text: prompt.content));
    _showSuccessSnackbar('已复制', 'Prompt 内容已复制到剪贴板');
  }

  /// 显示详细统计 - Show Detailed Statistics
  void showDetailedStatistics() {
    final prompt = state.prompt.value;
    if (prompt == null) return;

    final stats = prompt.getStatistics();

    Get.dialog(
      AlertDialog(
        title: const Text('详细统计'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: stats.entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        entry.key,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      Text(
                        entry.value.toString(),
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }

  /// 显示变量详情 - Show Variable Details
  void showVariableDetails() {
    final prompt = state.prompt.value;
    if (prompt == null || !prompt.getHasTemplateVariables()) return;

    Get.dialog(
      AlertDialog(
        title: const Text('模板变量详情'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: prompt.templateVariables.map((variable) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '{{${variable.name}}}',
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (variable.description.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(variable.description),
                        ],
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            Chip(
                              label: Text(variable.type),
                              backgroundColor: Colors.blue[100],
                            ),
                            if (variable.isRequired)
                              Chip(
                                label: const Text('必需'),
                                backgroundColor: Colors.red[100],
                              ),
                            if (variable.defaultValue.isNotEmpty)
                              Chip(
                                label: Text('默认: ${variable.defaultValue}'),
                                backgroundColor: Colors.green[100],
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }
}
