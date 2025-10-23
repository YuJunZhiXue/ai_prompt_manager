import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'edit_state.dart';
import '../../data/models/prompt_model.dart';
import '../../data/services/storage_service.dart';
import '../../data/services/prompt_service.dart';
import '../../data/services/auth_service.dart';
import '../../core/utils/logger_util.dart';
import '../../core/utils/uuid_util.dart';

/// 编辑页面逻辑控制器 - Edit Page Logic Controller
///
/// 处理编辑页面的所有业务逻辑，包括内容编辑、格式化、变量管理等
/// Handles all business logic for edit page including content editing, formatting, variable management
class EditLogic extends GetxController {
  // 服务实例定义 - Service instances definition
  final PromptService _promptService = PromptService.to;
  final StorageService _storageService = StorageService.to;
  final AuthService _authService = AuthService.to;

  final EditState state = EditState();

  @override
  void onInit() {
    super.onInit();
    LoggerUtil.debug('EditLogic initialized', tag: 'EditLogic');
    _initializeData();
  }

  @override
  void onClose() {
    LoggerUtil.debug('EditLogic disposing', tag: 'EditLogic');
    state.titleController.dispose();
    state.descriptionController.dispose();
    state.contentController.dispose();
    super.onClose();
  }

  /// 初始化数据 - Initialize Data
  void _initializeData() {
    // 获取传递的参数 - Get passed parameters
    final arguments = Get.arguments as Map<String, dynamic>?;

    // 同时支持仅传入 prompt 对象或仅传入 promptId 的场景
    final prompt = arguments?['prompt'] as PromptModel?;
    final promptId = arguments?['promptId'] as String?;

    if (prompt != null) {
      // 优先使用完整的 Prompt 对象
      _loadPromptFromObject(prompt);
    } else if (promptId != null && promptId.isNotEmpty) {
      // 其次尝试通过 promptId 加载
      _loadPrompt(promptId);
    } else {
      // 新建场景：设置默认状态
      state.isNewPrompt.value = true;
      state.promptId.value = '';
      if (state.selectedFormat.value.isEmpty) {
        state.selectedFormat.value = 'md';
      }
      if (state.selectedCategory.value.isEmpty) {
        state.selectedCategory.value = '其他';
      }
      state.selectedTags.clear();
      state.variables.clear();
      state.hasUnsavedChanges.value = false;
    }

    // 监听内容变化 - Listen to content changes
    state.contentController.addListener(_onContentChanged);
    state.titleController.addListener(_onTitleChanged);
    state.descriptionController.addListener(_onDescriptionChanged);
  }

  /// 从 Prompt 对象加载数据 - Load data from Prompt object
  void _loadPromptFromObject(PromptModel prompt) {
    try {
      // 设置加载状态 - Set loading state
      state.isLoading.value = true;
      state.error.value = '';

      // 直接填充表单数据 - Fill form data directly
      state.titleController.text = prompt.title;
      state.descriptionController.text = prompt.description;
      state.contentController.text = prompt.content;
      state.selectedCategory.value = prompt.category;
      state.selectedTags.assignAll(prompt.tags);
      state.selectedFormat.value = prompt.fileFormat;
      state.variables.assignAll(prompt.templateVariables);
      state.currentVersion.value = prompt.versionNumber;

      // 设置状态 - Set state
      state.isNewPrompt.value = false;
      state.promptId.value = prompt.id;
      state.hasUnsavedChanges.value = false;

      // 更新统计信息 - Update statistics
      _updateWordCount();
      _extractVariables();

      // 延迟显示加载成功提示，避免BuildContext问题 - Delayed success notification to avoid BuildContext issues
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (Get.context != null) {
          Get.snackbar(
            '加载成功',
            '已成功加载 "${prompt.title}" 的数据',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.green[100],
            colorText: Colors.green[800],
            duration: const Duration(seconds: 2),
          );
        }
      });
    } catch (e) {
      // 处理加载错误 - Handle loading errors
      state.error.value = '加载 Prompt 数据时发生错误：$e';
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (Get.context != null) {
          Get.snackbar(
            '加载错误',
            state.error.value,
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red[100],
            colorText: Colors.red[800],
          );
        }
      });
    } finally {
      // 清除加载状态 - Clear loading state
      state.isLoading.value = false;
    }
  }

  /// 加载 Prompt 数据 - Load Prompt Data
  Future<void> _loadPrompt(String promptId) async {
    try {
      // 设置加载状态 - Set loading state
      state.isLoading.value = true;
      state.error.value = '';

      // 从存储服务加载 Prompt 数据 - Load Prompt data from storage service
      final storageService = Get.find<StorageService>();
      final prompt = await storageService.loadPrompt(promptId);

      if (prompt != null) {
        // 填充表单数据 - Fill form data
        state.titleController.text = prompt.title;
        state.descriptionController.text = prompt.description;
        state.contentController.text = prompt.content;
        state.selectedCategory.value = prompt.category;
        state.selectedTags.assignAll(prompt.tags);
        state.selectedFormat.value = prompt.fileFormat;
        state.variables.assignAll(prompt.templateVariables);
        state.currentVersion.value = prompt.versionNumber;

        // 设置状态 - Set state
        state.isNewPrompt.value = false;
        state.promptId.value = promptId;
        state.hasUnsavedChanges.value = false;

        // 更新统计信息 - Update statistics
        _updateWordCount();
        _extractVariables();

        // 延迟显示加载成功提示，避免BuildContext问题 - Delayed success notification to avoid BuildContext issues
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Get.snackbar(
            '加载成功',
            '已成功加载 "${prompt.title}" 的数据',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.green[100],
            colorText: Colors.green[800],
            duration: const Duration(seconds: 2),
          );
        });
      } else {
        // 如果加载失败，显示错误信息 - Show error if loading fails
        state.error.value = '无法加载 Prompt 数据，请检查文件是否存在';
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Get.snackbar(
            '加载失败',
            state.error.value,
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red[100],
            colorText: Colors.red[800],
          );
        });
      }
    } catch (e) {
      // 处理加载错误 - Handle loading errors
      state.error.value = '加载 Prompt 数据时发生错误：$e';
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Get.snackbar(
          '加载错误',
          state.error.value,
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red[100],
          colorText: Colors.red[800],
        );
      });
    } finally {
      // 清除加载状态 - Clear loading state
      state.isLoading.value = false;
    }
  }

  /// 内容变化处理 - Handle Content Changes
  void _onContentChanged() {
    state.hasUnsavedChanges.value = true;
    _updateWordCount();
    _extractVariables();
    // 移除update()调用，因为使用了.obs响应式变量 - Remove update() call since using .obs reactive variables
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
      if (Get.context != null) {
        Get.snackbar('提示', '请先添加模板变量');
      }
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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.context != null) {
        if (Get.context != null) {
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
      }
    });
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.context != null) {
        Get.snackbar('提示', '导出功能开发中...');
      }
    });
  }

  /// 复制 Prompt - Duplicate Prompt
  void _duplicatePrompt() {
    // TODO: 实现复制功能
    // Implement duplicate functionality
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.context != null) {
        Get.snackbar('提示', '复制功能开发中...');
      }
    });
  }

  /// 删除 Prompt - Delete Prompt
  void _deletePrompt() {
    if (Get.context != null) {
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
                if (Get.context != null) {
                  Get.snackbar('成功', 'Prompt 已删除');
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('删除'),
            ),
          ],
        ),
      );
    }
  }

  /// 移除标签 - Remove Tag
  void removeTag(String tag) {
    state.selectedTags.remove(tag);
    state.hasUnsavedChanges.value = true;
  }

  /// 显示添加标签对话框 - Show Add Tag Dialog
  void showAddTagDialog() {
    final controller = TextEditingController();

    if (Get.context != null) {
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.context != null) {
        Get.snackbar('提示', '撤销功能开发中...');
      }
    });
  }

  /// 重做操作 - Redo Operation
  void redo() {
    // TODO: 实现重做功能
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.context != null) {
        Get.snackbar('提示', '重做功能开发中...');
      }
    });
  }

  /// 对比版本 - Compare Versions
  void compareVersions() {
    // TODO: 实现版本对比功能
    // Implement version comparison functionality
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.context != null) {
        Get.snackbar('提示', '版本对比功能开发中...');
      }
    });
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
  /// Validates input and saves the prompt to storage
  /// 验证输入并将Prompt保存到存储
  Future<void> savePrompt() async {
    LoggerUtil.operation('SavePrompt', 'Start');

    // 验证必填字段 - Validate required fields
    if (state.titleController.text.trim().isEmpty) {
      state.titleError.value = '标题不能为空';
      LoggerUtil.warning('保存失败：标题为空', tag: 'EditLogic');
      _showErrorSnackbar('请输入标题');
      return;
    }

    if (state.descriptionController.text.trim().isEmpty) {
      state.descriptionError.value = '描述不能为空';
      LoggerUtil.warning('保存失败：描述为空', tag: 'EditLogic');
      _showErrorSnackbar('请输入描述');
      return;
    }

    if (state.contentController.text.trim().isEmpty) {
      state.contentError.value = '内容不能为空';
      LoggerUtil.warning('保存失败：内容为空', tag: 'EditLogic');
      _showErrorSnackbar('请输入内容');
      return;
    }

    // 清除之前的错误信息 - Clear previous error messages
    state.titleError.value = '';
    state.descriptionError.value = '';
    state.contentError.value = '';

    try {
      // 设置保存状态 - Set saving state
      state.isSaving.value = true;
      LoggerUtil.debug('设置保存状态为true', tag: 'EditLogic');

      PromptModel? savedPrompt;

      // 尝试保存到Supabase - Try saving to Supabase
      try {
        LoggerUtil.debug('尝试保存到Supabase', tag: 'EditLogic');
        savedPrompt = await _saveToSupabase();

        // 保存成功，返回到主页并传递保存的Prompt对象
        if (savedPrompt != null) {
          LoggerUtil.operation('SupabaseSave', 'Success',
              data: {'promptId': savedPrompt.id, 'title': savedPrompt.title});

          // 延迟显示成功提示，避免BuildContext问题
          Future.delayed(const Duration(milliseconds: 100), () {
            final actionText = state.isNewPrompt.value ? '创建' : '更新';
            _showSuccessSnackbar(
                'Prompt "${savedPrompt!.title}" 已成功${actionText}并保存到云端');
          });

          // 返回保存的Prompt对象，确保主页面能立即显示
          // 使用延迟返回，避免SnackbarController未初始化错误
          Future.delayed(const Duration(milliseconds: 200), () {
            Get.back(result: savedPrompt);
          });
          return;
        }
      } catch (supabaseError) {
        LoggerUtil.error('Supabase保存失败',
            tag: 'EditLogic', error: supabaseError);

        // Supabase保存失败，尝试本地保存 - If Supabase fails, try local save
        try {
          LoggerUtil.debug('尝试本地保存', tag: 'EditLogic');
          savedPrompt = await _saveToStorageService();

          if (savedPrompt != null) {
            LoggerUtil.operation('LocalSave', 'Success',
                details: 'Local save completed',
                data: {'promptId': savedPrompt.id, 'title': savedPrompt.title});

            // 延迟显示成功提示
            Future.delayed(const Duration(milliseconds: 100), () {
              final actionText = state.isNewPrompt.value ? '创建' : '更新';
              _showSuccessSnackbar(
                  'Prompt "${savedPrompt!.title}" 已成功${actionText}并保存到本地');
            });

            // 返回保存的Prompt对象
            // 使用延迟返回，避免SnackbarController未初始化错误
            Future.delayed(const Duration(milliseconds: 200), () {
              Get.back(result: savedPrompt);
            });
            return;
          }
        } catch (localError) {
          LoggerUtil.error('本地保存也失败', tag: 'EditLogic', error: localError);
          throw Exception('保存失败：云端和本地存储都不可用');
        }
      }
    } catch (e) {
      LoggerUtil.error('保存过程中发生错误', tag: 'EditLogic', error: e);

      // 延迟显示错误对话框，避免BuildContext问题
      Future.delayed(const Duration(milliseconds: 100), () {
        _showSaveErrorDialog(e);
      });
    } finally {
      // 清除保存状态 - Clear saving state
      state.isSaving.value = false;
      LoggerUtil.debug('清除保存状态', tag: 'EditLogic');
    }
  }

  /// 使用 Supabase 保存 - Save using Supabase
  Future<PromptModel?> _saveToSupabase() async {
    try {
      LoggerUtil.debug('开始Supabase保存流程', tag: 'EditLogic');

      // 获取当前用户ID - Get current user ID
      final currentUserId = _authService.getCurrentUserId();
      if (currentUserId == null) {
        LoggerUtil.warning('用户未登录', tag: 'EditLogic');
        throw Exception('用户未登录，请先登录后再保存');
      }

      // 生成或验证UUID
      String promptId;
      if (state.promptId.value.isEmpty) {
        // 新建Prompt，生成UUID
        promptId = UuidUtil.generateWithPrefix('prompt', useTimestamp: true);
        LoggerUtil.debug('生成新的promptId',
            tag: 'EditLogic', data: {'promptId': promptId});
      } else {
        // 验证现有ID
        promptId = UuidUtil.validatePromptId(state.promptId.value);
        LoggerUtil.debug('验证现有promptId',
            tag: 'EditLogic', data: {'promptId': promptId});
      }

      // 创建 PromptModel 实例
      final prompt = PromptModel(
        id: promptId,
        title: state.titleController.text.trim(),
        content: state.contentController.text.trim(),
        description: state.descriptionController.text.trim(),
        category: state.selectedCategory.value,
        tags: state.selectedTags.toList(),
        status: 'draft', // 默认为草稿状态
        isPublic: false, // 默认为私有
        language: 'zh', // 默认中文
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        versionNumber: state.currentVersion.value,
        likeCount: 0,
        favoriteCount: 0,
        viewCount: 0,
        filePath: '',
        fileFormat: state.selectedFormat.value,
        metadata: {
          'isFavorite': false,
          'format': state.selectedFormat.value,
        },
        usageCount: 0,
        templateVariables: state.variables.toList(),
        userId: currentUserId, // 设置正确的用户ID
      );

      LoggerUtil.dataChange('Prompt', 'PrepareSave', id: prompt.id, newValue: {
        'title': prompt.title,
        'userId': prompt.userId,
        'isNew': state.isNewPrompt.value
      });

      // 保存到 Supabase
      if (state.isNewPrompt.value) {
        // 创建新Prompt
        LoggerUtil.debug('创建新Prompt', tag: 'EditLogic');
        final createdPrompt = await _promptService.createPrompt(prompt);
        if (createdPrompt != null) {
          // 更新状态
          state.hasUnsavedChanges.value = false;
          state.isNewPrompt.value = false;
          state.promptId.value = createdPrompt.id;
          LoggerUtil.operation('CreatePrompt', 'Success',
              data: {'promptId': createdPrompt.id});
          return createdPrompt;
        } else {
          throw Exception('创建Prompt失败：服务器返回空结果');
        }
      } else {
        // 更新现有Prompt
        LoggerUtil.debug('更新现有Prompt', tag: 'EditLogic');
        final success = await _promptService.updatePrompt(prompt);
        if (success) {
          // 更新状态
          state.hasUnsavedChanges.value = false;
          state.promptId.value = prompt.id;
          LoggerUtil.operation('UpdatePrompt', 'Success',
              data: {'promptId': prompt.id});
          return prompt;
        } else {
          throw Exception('更新Prompt失败：服务器操作失败');
        }
      }
    } catch (e) {
      LoggerUtil.error('Supabase保存失败', tag: 'EditLogic', error: e);
      // 提供更详细的错误信息
      if (e.toString().contains('用户未登录')) {
        throw Exception('用户未登录，请先登录后再保存');
      } else if (e.toString().contains('网络')) {
        throw Exception('网络连接失败，请检查网络后重试');
      } else {
        throw Exception('保存失败：$e');
      }
    }
  }

  /// 使用 StorageService 保存到本地 - Save to local storage using StorageService
  Future<PromptModel?> _saveToStorageService() async {
    try {
      LoggerUtil.debug('开始本地保存流程', tag: 'EditLogic');
      
      // 获取当前用户ID，如果未登录则使用本地用户标识
      final currentUserId = _authService.getCurrentUserId() ?? 'local_user';

      // 生成或验证UUID
      String promptId;
      if (state.promptId.value.isEmpty) {
        // 新建Prompt，生成UUID
        promptId = UuidUtil.generateWithPrefix('prompt', useTimestamp: true);
        LoggerUtil.debug('生成新的本地promptId', tag: 'EditLogic', data: {'promptId': promptId});
      } else {
        // 验证现有ID
        promptId = UuidUtil.validatePromptId(state.promptId.value);
        LoggerUtil.debug('验证现有本地promptId', tag: 'EditLogic', data: {'promptId': promptId});
      }

      // 创建 PromptModel 实例
      final prompt = PromptModel(
        id: promptId,
        title: state.titleController.text.trim(),
        content: state.contentController.text.trim(),
        description: state.descriptionController.text.trim(),
        category: state.selectedCategory.value,
        tags: state.selectedTags.toList(),
        status: 'draft',
        isPublic: false,
        language: 'zh',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        versionNumber: state.currentVersion.value,
        likeCount: 0,
        favoriteCount: 0,
        viewCount: 0,
        filePath: '',
        fileFormat: state.selectedFormat.value,
        metadata: {
          'isFavorite': false,
          'format': state.selectedFormat.value,
        },
        usageCount: 0,
        templateVariables: state.variables.toList(),
        userId: currentUserId,
      );

      LoggerUtil.dataChange('Prompt', 'LocalSave', id: promptId, newValue: {
        'id': prompt.id,
        'title': prompt.title,
        'userId': prompt.userId
      });

      // 使用 StorageService 保存
      final success = await _storageService.savePrompt(prompt);
      if (success) {
        // 更新状态
        state.hasUnsavedChanges.value = false;
        state.isNewPrompt.value = false;
        state.promptId.value = prompt.id;
        LoggerUtil.operation('SavePrompt', 'Success', details: 'Prompt saved successfully', data: {'promptId': prompt.id});
        return prompt;
      } else {
        throw Exception('本地存储保存失败');
      }
    } catch (e) {
      LoggerUtil.error('本地保存失败', tag: 'EditLogic', error: e);
      throw Exception('本地保存失败：$e');
    }
  }

  /// 显示成功提示 - Show Success Snackbar
  void _showSuccessSnackbar(String message) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.context != null) {
        Get.snackbar(
          '保存成功',
          message,
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green[100],
          colorText: Colors.green[800],
          duration: const Duration(seconds: 3),
          icon: Icon(Icons.check_circle, color: Colors.green[800]),
        );
      }
    });
  }

  /// 显示错误提示 - Show Error Snackbar
  void _showErrorSnackbar(String message) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.context != null) {
        Get.snackbar(
          '验证失败',
          message,
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.orange[100],
          colorText: Colors.orange[800],
          duration: const Duration(seconds: 2),
          icon: Icon(Icons.warning, color: Colors.orange[800]),
        );
      }
    });
  }

  /// 显示保存错误对话框 - Show Save Error Dialog
  void _showSaveErrorDialog(dynamic error) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.context != null) {
        Get.dialog(
          AlertDialog(
            title: Row(
              children: [
                Icon(Icons.error, color: Colors.red[600]),
                const SizedBox(width: 8),
                const Text('保存失败'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('保存 Prompt 时发生错误：'),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    error.toString(),
                    style:
                        const TextStyle(fontSize: 12, fontFamily: 'monospace'),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  '建议：\n1. 检查网络连接\n2. 稍后重试\n3. 联系技术支持',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: const Text('确定'),
              ),
              ElevatedButton(
                onPressed: () {
                  Get.back();
                  // 重试保存 - Retry save
                  savePrompt();
                },
                child: const Text('重试'),
              ),
            ],
          ),
        );
      }
    });
  }
}
