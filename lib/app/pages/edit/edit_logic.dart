import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'edit_state.dart';
import '../../data/models/prompt_model.dart';
import '../../data/services/storage_service.dart';
import '../../data/services/prompt_service.dart';
import '../../data/services/auth_service.dart';

/// 编辑页面逻辑控制器 - Edit Page Logic Controller
///
/// 处理编辑页面的所有业务逻辑，包括内容编辑、格式化、变量管理等
/// Handles all business logic for edit page including content editing, formatting, variable management
class EditLogic extends GetxController {
  final EditState state = EditState();

  @override
  void onInit() {
    super.onInit();
    _initializeData();
  }

  @override
  void onClose() {
    state.titleController.dispose();
    state.descriptionController.dispose();
    state.contentController.dispose();
    super.onClose();
  }

  /// 初始化数据 - Initialize Data
  void _initializeData() {
    // 获取传递的参数 - Get passed parameters
    final arguments = Get.arguments as Map<String, dynamic>?;

    if (arguments != null) {
      final promptId = arguments['promptId'] as String?;
      if (promptId != null) {
        _loadPrompt(promptId);
      }
    }

    // 监听内容变化 - Listen to content changes
    state.contentController.addListener(_onContentChanged);
    state.titleController.addListener(_onTitleChanged);
    state.descriptionController.addListener(_onDescriptionChanged);
  }

  /// 加载 Prompt 数据 - Load Prompt Data
  Future<void> _loadPrompt(String promptId) async {
    try {
      // 设置加载状态
      state.isLoading.value = true;
      
      // 从存储服务加载 Prompt 数据
      final storageService = Get.find<StorageService>();
      final prompt = await storageService.loadPrompt(promptId);
      
      if (prompt != null) {
        // 填充表单数据
        state.titleController.text = prompt.title;
        state.descriptionController.text = prompt.description;
        state.contentController.text = prompt.content;
        state.selectedCategory.value = prompt.category;
        state.selectedTags.assignAll(prompt.tags);
        state.selectedFormat.value = prompt.fileFormat;
        state.variables.assignAll(prompt.templateVariables);
        state.currentVersion.value = prompt.versionNumber;
        
        // 设置状态
        state.isNewPrompt.value = false;
        state.promptId.value = promptId;
        state.hasUnsavedChanges.value = false;
        
        // 更新统计信息
        _updateWordCount();
        _extractVariables();
      } else {
        // 如果加载失败，显示错误信息
        Get.snackbar(
          '加载失败',
          '无法加载 Prompt 数据，请检查文件是否存在',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red[100],
          colorText: Colors.red[800],
        );
      }
    } catch (e) {
      // 处理加载错误
      Get.snackbar(
        '加载错误',
        '加载 Prompt 数据时发生错误：$e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
      );
    } finally {
      // 清除加载状态
      state.isLoading.value = false;
    }
  }

  /// 内容变化处理 - Handle Content Changes
  void _onContentChanged() {
    state.hasUnsavedChanges.value = true;
    _updateWordCount();
    _extractVariables();
    update(['word_count', 'preview_content', 'variables_list']);
  }

  /// 标题变化处理 - Handle Title Changes
  void _onTitleChanged() {
    state.hasUnsavedChanges.value = true;
  }

  /// 描述变化处理 - Handle Description Changes
  void _onDescriptionChanged() {
    state.hasUnsavedChanges.value = true;
  }

  /// 更新字数统计 - Update Word Count
  void _updateWordCount() {
    final text = state.contentController.text;
    state.wordCount.value = text.length;
  }

  /// 提取模板变量 - Extract Template Variables
  void _extractVariables() {
    final text = state.contentController.text;
    final regex = RegExp(r'\{\{(\w+)\}\}');
    final matches = regex.allMatches(text);

    final extractedVars = <String>{};
    for (final match in matches) {
      final varName = match.group(1);
      if (varName != null) {
        extractedVars.add(varName);
      }
    }

    // 添加新发现的变量 - Add newly discovered variables
    for (final varName in extractedVars) {
      if (!state.variables.any((v) => v.name == varName)) {
        state.variables.add(TemplateVariable(
          name: varName,
          description: '',
          defaultValue: '',
          isRequired: false,
          type: 'text',
        ));
      }
    }

    // 移除不再使用的变量 - Remove unused variables
    state.variables
        .removeWhere((variable) => !extractedVars.contains(variable.name));
  }

  /// 切换预览模式 - Toggle Preview Mode
  void togglePreviewMode() {
    state.isPreviewMode.value = !state.isPreviewMode.value;
    update(['preview_mode']);
  }

  /// 内容变化回调 - Content Change Callback
  void onContentChanged(String value) {
    // 已在 _onContentChanged 中处理
    // Already handled in _onContentChanged
  }

  /// 标题变化回调 - Title Change Callback
  void onTitleChanged(String? value) {
    // 清除错误信息
    if (state.titleError.value.isNotEmpty) {
      state.titleError.value = '';
    }
    // 已在 _onTitleChanged 中处理
    // Already handled in _onTitleChanged
  }

  /// 描述变化回调 - Description Change Callback
  void onDescriptionChanged(String? value) {
    // 清除错误信息
    if (state.descriptionError.value.isNotEmpty) {
      state.descriptionError.value = '';
    }
    // 已在 _onDescriptionChanged 中处理
    // Already handled in _onDescriptionChanged
  }

  /// 分类变化回调 - Category Change Callback
  void onCategoryChanged(String? value) {
    if (value != null) {
      state.selectedCategory.value = value;
      state.hasUnsavedChanges.value = true;
    }
  }

  /// 格式变化回调 - Format Change Callback
  void onFormatChanged(String? value) {
    if (value != null) {
      state.selectedFormat.value = value;
      state.hasUnsavedChanges.value = true;
    }
  }

  /// 插入格式化文本 - Insert Formatted Text
  void insertFormat(String prefix, String suffix) {
    final controller = state.contentController;
    final selection = controller.selection;

    if (selection.isValid) {
      final text = controller.text;
      final selectedText = text.substring(selection.start, selection.end);
      final newText = '$prefix$selectedText$suffix';

      controller.text =
          text.replaceRange(selection.start, selection.end, newText);

      // 设置新的光标位置 - Set new cursor position
      final newCursorPos =
          selection.start + prefix.length + selectedText.length + suffix.length;
      controller.selection = TextSelection.collapsed(offset: newCursorPos);
    }
  }

  /// 插入链接 - Insert Link
  void insertLink() {
    _showInsertDialog(
      title: '插入链接',
      fields: ['链接文本', '链接地址'],
      onConfirm: (values) {
        final linkText = values[0];
        final linkUrl = values[1];
        _insertTextAtCursor('[$linkText]($linkUrl)');
      },
    );
  }

  /// 插入图片 - Insert Image
  void insertImage() {
    _showInsertDialog(
      title: '插入图片',
      fields: ['图片描述', '图片地址'],
      onConfirm: (values) {
        final altText = values[0];
        final imageUrl = values[1];
        _insertTextAtCursor('![$altText]($imageUrl)');
      },
    );
  }

  /// 插入表格 - Insert Table
  void insertTable() {
    const tableTemplate = '''
| 列1 | 列2 | 列3 |
|-----|-----|-----|
| 行1 | 数据 | 数据 |
| 行2 | 数据 | 数据 |
''';
    _insertTextAtCursor(tableTemplate);
  }

  /// 插入变量 - Insert Variable
  void insertVariable() {
    if (state.variables.isEmpty) {
      Get.snackbar('提示', '请先添加模板变量');
      return;
    }

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '选择变量',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            ...state.variables.map((variable) => ListTile(
                  title: Text('{{${variable.name}}}'),
                  subtitle: variable.description.isNotEmpty
                      ? Text(variable.description)
                      : null,
                  onTap: () {
                    _insertTextAtCursor('{{${variable.name}}}');
                    Get.back();
                  },
                )),
          ],
        ),
      ),
    );
  }

  /// 在光标位置插入文本 - Insert Text at Cursor
  void _insertTextAtCursor(String text) {
    final controller = state.contentController;
    final selection = controller.selection;

    if (selection.isValid) {
      final currentText = controller.text;
      final newText =
          currentText.replaceRange(selection.start, selection.end, text);

      controller.text = newText;
      controller.selection = TextSelection.collapsed(
        offset: selection.start + text.length,
      );
    }
  }

  /// 显示插入对话框 - Show Insert Dialog
  void _showInsertDialog({
    required String title,
    required List<String> fields,
    required Function(List<String>) onConfirm,
  }) {
    final controllers = fields.map((field) => TextEditingController()).toList();

    Get.dialog(
      AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: fields.asMap().entries.map((entry) {
            final index = entry.key;
            final field = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: TextField(
                controller: controllers[index],
                decoration: InputDecoration(
                  labelText: field,
                  border: const OutlineInputBorder(),
                ),
              ),
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              final values = controllers.map((c) => c.text).toList();
              onConfirm(values);
              Get.back();
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  /// 处理菜单操作 - Handle Menu Actions
  void handleMenuAction(String action) {
    switch (action) {
      case 'export':
        _exportPrompt();
        break;
      case 'duplicate':
        _duplicatePrompt();
        break;
      case 'delete':
        _deletePrompt();
        break;
    }
  }

  /// 导出 Prompt - Export Prompt
  void _exportPrompt() {
    // TODO: 实现导出功能
    // Implement export functionality
    Get.snackbar('提示', '导出功能开发中...');
  }

  /// 复制 Prompt - Duplicate Prompt
  void _duplicatePrompt() {
    // TODO: 实现复制功能
    // Implement duplicate functionality
    Get.snackbar('提示', '复制功能开发中...');
  }

  /// 删除 Prompt - Delete Prompt
  void _deletePrompt() {
    Get.dialog(
      AlertDialog(
        title: const Text('确认删除'),
        content: const Text('确定要删除这个 Prompt 吗？此操作不可撤销。'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: 实现删除逻辑
              // Implement delete logic
              Get.back();
              Get.back();
              Get.snackbar('成功', 'Prompt 已删除');
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  /// 移除标签 - Remove Tag
  void removeTag(String tag) {
    state.selectedTags.remove(tag);
    state.hasUnsavedChanges.value = true;
  }

  /// 显示添加标签对话框 - Show Add Tag Dialog
  void showAddTagDialog() {
    final controller = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text('添加标签'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: '标签名称',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              final tag = controller.text.trim();
              if (tag.isNotEmpty && !state.selectedTags.contains(tag)) {
                state.selectedTags.add(tag);
                state.hasUnsavedChanges.value = true;
              }
              Get.back();
            },
            child: const Text('添加'),
          ),
        ],
      ),
    );
  }

  /// 添加变量 - Add Variable
  void addVariable() {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    final defaultController = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text('添加模板变量'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: '变量名称',
                hintText: '例如: userName',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: descController,
              decoration: const InputDecoration(
                labelText: '变量描述',
                hintText: '描述这个变量的用途',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: defaultController,
              decoration: const InputDecoration(
                labelText: '默认值（可选）',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = nameController.text.trim();
              if (name.isNotEmpty) {
                state.variables.add(TemplateVariable(
                  name: name,
                  description: descController.text.trim(),
                  defaultValue: defaultController.text.trim(),
                  isRequired: false,
                  type: 'text',
                ));
                state.hasUnsavedChanges.value = true;
              }
              Get.back();
            },
            child: const Text('添加'),
          ),
        ],
      ),
    );
  }

  /// 移除变量 - Remove Variable
  void removeVariable(int index) {
    if (index >= 0 && index < state.variables.length) {
      state.variables.removeAt(index);
      state.hasUnsavedChanges.value = true;
    }
  }

  /// 查看版本历史 - View Version History
  void viewVersionHistory() {
    Get.toNamed('/version', arguments: {'promptId': state.promptId});
  }

  /// 撤销操作 - Undo Operation
  void undo() {
    // TODO: 实现撤销功能
    Get.snackbar('提示', '撤销功能开发中...');
  }

  /// 重做操作 - Redo Operation
  void redo() {
    // TODO: 实现重做功能
    Get.snackbar('提示', '重做功能开发中...');
  }

  /// 对比版本 - Compare Versions
  void compareVersions() {
    // TODO: 实现版本对比功能
    // Implement version comparison functionality
    Get.snackbar('提示', '版本对比功能开发中...');
  }

  /// 显示属性面板 - Show Properties Panel (Mobile)
  void showPropertiesPanel() {
    Get.bottomSheet(
      Container(
        height: Get.height * 0.8,
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  '属性设置',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Divider(),
            // TODO: 添加属性面板内容
            // Add properties panel content
          ],
        ),
      ),
    );
  }

  /// 显示变量面板 - Show Variables Panel (Mobile)
  void showVariablesPanel() {
    Get.bottomSheet(
      Container(
        height: Get.height * 0.8,
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  '模板变量',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Divider(),
            // TODO: 添加变量面板内容
            // Add variables panel content
          ],
        ),
      ),
    );
  }

  /// 保存 Prompt - Save Prompt
  Future<void> savePrompt() async {
    // 清除之前的错误信息
    state.titleError.value = '';
    state.descriptionError.value = '';

    // 验证必填字段
    bool hasError = false;
    List<String> errorMessages = [];

    if (state.titleController.text.trim().isEmpty) {
      state.titleError.value = '标题不能为空';
      errorMessages.add('标题不能为空');
      hasError = true;
    }

    if (state.descriptionController.text.trim().isEmpty) {
      state.descriptionError.value = '描述不能为空';
      errorMessages.add('描述不能为空');
      hasError = true;
    }

    if (state.contentController.text.trim().isEmpty) {
      errorMessages.add('内容不能为空');
      hasError = true;
    }

    // 如果有错误，显示错误对话框
    if (hasError) {
      Get.dialog(
        AlertDialog(
          title: const Text('保存失败'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('请完善以下必填信息：'),
              const SizedBox(height: 8),
              ...errorMessages.map((msg) => Padding(
                padding: const EdgeInsets.only(left: 16, top: 4),
                child: Text('• $msg', style: const TextStyle(color: Colors.red)),
              )),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: const Text('确定'),
            ),
          ],
        ),
      );
      return;
    }

    try {
      // 显示保存中状态
      state.isSaving.value = true;
      
      // 保存到 Supabase 数据库
      final savedPrompt = await _saveToSupabase();
      
      if (savedPrompt != null) {
        state.hasUnsavedChanges.value = false;
        state.promptId.value = savedPrompt.id;
        state.currentVersion.value = savedPrompt.versionNumber;
        
        Get.snackbar('成功', 'Prompt 已保存到云端数据库');
        
        // 保存成功后立即返回主页面并展示刚保存的数据
        Get.back(result: savedPrompt);
      } else {
        Get.snackbar('错误', '保存失败，请重试');
      }
    } catch (e) {
      Get.snackbar('错误', '保存失败: $e');
    } finally {
      state.isSaving.value = false;
    }
  }

  /// 保存到 Supabase 数据库 - Save to Supabase Database
  Future<PromptModel?> _saveToSupabase() async {
    try {
      // 创建 PromptModel 实例
      final prompt = PromptModel(
        id: state.promptId.value.isEmpty ? '' : state.promptId.value, // 新建时为空，让数据库生成ID
        title: state.titleController.text.trim(),
        content: state.contentController.text.trim(),
        description: state.descriptionController.text.trim(),
        category: state.selectedCategory.value,
        tags: state.selectedTags.toList(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        versionNumber: state.currentVersion.value,
        filePath: '',
        fileFormat: state.selectedFormat.value,
        metadata: {
          'isFavorite': false,
          'format': state.selectedFormat.value,
        },
        usageCount: 0,
        templateVariables: state.variables.toList(),
        userId: '', // 将由 PromptService 自动设置当前用户ID
      );

      // 使用 PromptService 保存到 Supabase
      if (state.isNewPrompt.value) {
        // 新建 Prompt
        final savedPrompt = await PromptService.to.createPrompt(prompt);
        return savedPrompt;
      } else {
        // 更新现有 Prompt（创建新版本）
        final success = await PromptService.to.updatePrompt(prompt, createNewVersion: true);
        if (success) {
          // 更新成功后返回更新后的 prompt
          return PromptModel(
            id: prompt.id,
            userId: prompt.userId,
            title: prompt.title,
            content: prompt.content,
            description: prompt.description,
            category: prompt.category,
            tags: prompt.tags,
            status: prompt.status,
            isPublic: prompt.isPublic,
            language: prompt.language,
            versionNumber: state.currentVersion.value + 1,
            likeCount: prompt.likeCount,
            favoriteCount: prompt.favoriteCount,
            viewCount: prompt.viewCount,
            createdAt: prompt.createdAt,
            updatedAt: DateTime.now(),
            filePath: prompt.filePath,
            fileFormat: prompt.fileFormat,
            metadata: prompt.metadata,
            usageCount: prompt.usageCount,
            templateVariables: prompt.templateVariables,
          );
        } else {
          return null;
        }
      }
    } catch (e) {
      print('保存到 Supabase 失败: $e');
      return null;
    }
  }

  /// 使用 StorageService 保存 - Save using StorageService (保留作为备用)
  Future<void> _saveToStorageService() async {
    // 创建 PromptModel 实例
    final prompt = PromptModel(
        id: state.promptId.value.isEmpty ? 'prompt_${DateTime.now().millisecondsSinceEpoch}' : state.promptId.value,
        title: state.titleController.text.trim(),
        content: state.contentController.text.trim(),
        description: state.descriptionController.text.trim(),
        category: state.selectedCategory.value,
        tags: state.selectedTags.toList(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        versionNumber: state.currentVersion.value,
        filePath: '',
        fileFormat: state.selectedFormat.value,
        metadata: {
          'isFavorite': false,
          'format': state.selectedFormat.value,
        },
        usageCount: 0,
        templateVariables: state.variables.toList(),
        userId: '',
      );

    // 使用 StorageService 保存
    final success = await StorageService.to.savePrompt(prompt);
    if (!success) {
      throw Exception('StorageService 保存失败');
    }
  }

  /// 生成文件内容 - Generate File Content
  String _generateFileContent() {
    final format = state.selectedFormat.value;
    final title = state.titleController.text.trim();
    final description = state.descriptionController.text.trim();
    final content = state.contentController.text.trim();
    final category = state.selectedCategory.value;
    final tags = state.selectedTags.join(', ');

    switch (format) {
      case 'md':
        return '''# $title

## 描述
$description

## 分类
$category

## 标签
$tags

## 内容
$content

## 模板变量
${state.variables.map((v) => '- {{${v.name}}}: ${v.description}${v.defaultValue.isNotEmpty ? ' (默认: ${v.defaultValue})' : ''}').join('\n')}
''';

      case 'txt':
        return '''标题: $title
描述: $description
分类: $category
标签: $tags

内容:
$content

模板变量:
${state.variables.map((v) => '{{${v.name}}}: ${v.description}${v.defaultValue.isNotEmpty ? ' (默认: ${v.defaultValue})' : ''}').join('\n')}
''';

      case 'doc':
        // 简化的DOC格式（实际需要使用专门的库）
        return '''$title

描述: $description
分类: $category
标签: $tags

$content

模板变量:
${state.variables.map((v) => '{{${v.name}}}: ${v.description}${v.defaultValue.isNotEmpty ? ' (默认: ${v.defaultValue})' : ''}').join('\n')}
''';

      case 'pdf':
        // PDF格式需要专门的库来生成，这里返回文本内容
        return '''$title

描述: $description
分类: $category  
标签: $tags

$content

模板变量:
${state.variables.map((v) => '{{${v.name}}}: ${v.description}${v.defaultValue.isNotEmpty ? ' (默认: ${v.defaultValue})' : ''}').join('\n')}
''';

      default:
        return content;
    }
  }

  /// 生成文件名 - Generate File Name
  String _generateFileName() {
    final title = state.titleController.text.trim().replaceAll(RegExp(r'[^\w\s-]'), '');
    final format = state.selectedFormat.value;
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    
    return '${title.isEmpty ? 'prompt_$timestamp' : title}.$format';
  }
}
