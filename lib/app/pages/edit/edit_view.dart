import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'edit_logic.dart';
import 'edit_state.dart';

/// 编辑页面视图 - Edit Page View
///
/// 提供富文本编辑器、属性面板、模板变量管理等功能
/// Provides rich text editor, property panel, template variable management
class EditPage extends StatelessWidget {
  const EditPage({super.key});

  @override
  Widget build(BuildContext context) {
    // GetBuilder作为最外层包裹Widget - GetBuilder as the outermost wrapper widget
    // 每个View中只能有一个GetBuilder - Only one GetBuilder per View
    return GetBuilder<EditLogic>(
      init: EditLogic(),
      builder: (logic) => Scaffold(
        appBar: _buildAppBar(logic, logic.state),
        body: _buildBody(logic, logic.state),
        bottomNavigationBar: _buildBottomBar(logic, logic.state),
      ),
    );
  }

  /// 构建应用栏 - Build App Bar
  PreferredSizeWidget _buildAppBar(EditLogic logic, EditState state) {
    return AppBar(
      title: Obx(() => Text(
            state.isNewPrompt.value ? '新建 Prompt' : '编辑 Prompt',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          )),
      actions: [
        // 预览模式切换 - Preview Mode Toggle
        IconButton(
          icon: Icon(
            state.isPreviewMode.value ? Icons.edit : Icons.preview,
            color: state.isPreviewMode.value ? Colors.blue : null,
          ),
          onPressed: logic.togglePreviewMode,
          tooltip: state.isPreviewMode.value ? '编辑模式' : '预览模式',
        ),

        // 保存按钮 - Save Button
        Obx(() => IconButton(
              icon: state.isSaving.value
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      Icons.save,
                      color: state.hasUnsavedChanges.value ? Colors.red : null,
                    ),
              onPressed: state.isSaving.value ? null : logic.savePrompt,
              tooltip: state.isSaving.value ? '保存中...' : '保存',
            )),

        // 更多选项 - More Options
        PopupMenuButton<String>(
          onSelected: logic.handleMenuAction,
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'export',
              child: ListTile(
                leading: Icon(Icons.file_download),
                title: Text('导出'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'duplicate',
              child: ListTile(
                leading: Icon(Icons.copy),
                title: Text('复制'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: ListTile(
                leading: Icon(Icons.delete, color: Colors.red),
                title: Text('删除', style: TextStyle(color: Colors.red)),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// 构建主体内容 - Build Body Content
  Widget _buildBody(EditLogic logic, EditState state) {
    return Obx(() {
      // 显示加载状态 - Show loading state
      if (state.isLoading.value) {
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('正在加载数据...'),
            ],
          ),
        );
      }

      // 显示错误状态 - Show error state
      if (state.error.value.isNotEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
              const SizedBox(height: 16),
              Text(
                '加载失败',
                style: TextStyle(fontSize: 18, color: Colors.red[700]),
              ),
              const SizedBox(height: 8),
              Text(
                state.error.value,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Get.back(),
                child: const Text('返回'),
              ),
            ],
          ),
        );
      }

      return LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = constraints.maxWidth;
          final isMobile = screenWidth < 600;
          final showRightPanel = screenWidth > 800;

          if (isMobile) {
            // 移动端布局：使用 Stack 和滑动面板
            return Stack(
              children: [
                // 主编辑区域
                _buildMainEditArea(logic, state),

                // 滑动属性面板 - 优化移动端响应性
                Obx(() => AnimatedPositioned(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      bottom: state.isPropertiesPanelExpanded.value ? 0 : -MediaQuery.of(context).size.height * 0.6,
                      left: 0,
                      right: 0,
                      height: MediaQuery.of(context).size.height * 0.6,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(16)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, -2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // 拖拽手柄 - 优化触摸区域
                            GestureDetector(
                              onTap: () => state.isPropertiesPanelExpanded.value = false,
                              child: Container(
                                height: 48,
                                width: double.infinity,
                                child: Row(
                                  children: [
                                    const SizedBox(width: 16),
                                    Container(
                                      width: 40,
                                      height: 4,
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade300,
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                    const Spacer(),
                                    const Text(
                                      '属性设置',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const Spacer(),
                                    IconButton(
                                      icon: const Icon(Icons.close),
                                      onPressed: () => state
                                          .isPropertiesPanelExpanded
                                          .value = false,
                                      iconSize: 24,
                                      padding: const EdgeInsets.all(12),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            // 属性面板内容 - 添加安全区域和滚动
                            Expanded(
                              child: SafeArea(
                                top: false,
                                child: SingleChildScrollView(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  child: _buildPropertiesPanel(logic, state),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )),
              ],
            );
          }

          // 桌面端布局：传统左右分栏
          return Row(
            children: [
              // 主编辑区域 - Main Edit Area
              Expanded(
                flex: showRightPanel ? 3 : 1,
                child: _buildMainEditArea(logic, state),
              ),

              // 右侧面板 - Right Panel
              if (showRightPanel)
                Container(
                  width: (320.0).clamp(200.0, screenWidth * 0.3),
                  decoration: BoxDecoration(
                    border:
                        Border(left: BorderSide(color: Colors.grey.shade300)),
                  ),
                  child: _buildRightPanel(logic, state),
                ),
            ],
          );
        },
      );
    });
  }

  /// 构建主编辑区域 - Build Main Edit Area
  Widget _buildMainEditArea(EditLogic logic, EditState state) {
    return Obx(() => state.isPreviewMode.value
        ? _buildPreviewArea(logic, state)
        : _buildEditorArea(logic, state));
  }

  /// 构建编辑器区域 - Build Editor Area
  Widget _buildEditorArea(EditLogic logic, EditState state) {
    return Column(
      children: [
        // 工具栏 - Toolbar
        _buildToolbar(logic, state),

        // 编辑器 - Editor
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: state.contentController,
              maxLines: null,
              expands: true,
              decoration: const InputDecoration(
                hintText:
                    '在这里输入您的 Prompt 内容...\n\n支持 Markdown 语法和模板变量 {{variable}}',
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              style: const TextStyle(
                fontSize: 16,
                height: 1.6,
                fontFamily: 'Consolas',
              ),
              onChanged: logic.onContentChanged,
            ),
          ),
        ),
      ],
    );
  }

  /// 构建预览区域 - Build Preview Area
  Widget _buildPreviewArea(EditLogic logic, EditState state) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Text(
          state.contentController.text.isEmpty
              ? '预览内容将在这里显示...'
              : state.contentController.text,
          style: const TextStyle(fontSize: 16, height: 1.6),
        ),
      ),
    );
  }

  /// 构建工具栏 - Build Toolbar
  Widget _buildToolbar(EditLogic logic, EditState state) {
    return Obx(() {
      final isCollapsed = state.isToolbarCollapsed.value;

      return AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: isCollapsed ? 48 : 96,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            final isMobile = screenWidth < 600;

            if (isCollapsed) {
              // 折叠状态：只显示展开按钮和字数统计
              return Row(
                children: [
                  _buildTouchOptimizedButton(
                    icon: const Icon(Icons.expand_more),
                    onPressed: () {
                      _hapticFeedback();
                      state.isToolbarCollapsed.value = false;
                    },
                    tooltip: '展开工具栏',
                    isMobile: isMobile,
                  ),
                  // 移动端属性面板按钮
                  if (isMobile)
                    _buildTouchOptimizedButton(
                      icon: const Icon(Icons.settings),
                      onPressed: () {
                        _hapticFeedback();
                        state.isPropertiesPanelExpanded.value = true;
                      },
                      tooltip: '属性设置',
                      isMobile: isMobile,
                    ),
                  const Spacer(),
                  // 字数统计 - Word Count
                  Obx(() => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${state.wordCount.value} 字',
                          style: const TextStyle(fontSize: 12),
                        ),
                      )),
                ],
              );
            }

            // 展开状态：显示完整工具栏
            return Column(
              children: [
                // 第一行：折叠按钮和主要工具
                SizedBox(
                  height: 48,
                  child: Row(
                    children: [
                      _buildTouchOptimizedButton(
                        icon: const Icon(Icons.expand_less),
                        onPressed: () {
                          _hapticFeedback();
                          state.isToolbarCollapsed.value = true;
                        },
                        tooltip: '折叠工具栏',
                        isMobile: isMobile,
                      ),
                      // 移动端属性面板按钮
                      if (isMobile)
                        _buildTouchOptimizedButton(
                          icon: const Icon(Icons.settings),
                          onPressed: () {
                            _hapticFeedback();
                            state.isPropertiesPanelExpanded.value = true;
                          },
                          tooltip: '属性设置',
                          isMobile: isMobile,
                        ),
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: IntrinsicWidth(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // 格式化按钮 - Format Buttons
                                IconButton(
                                  icon: const Icon(Icons.format_bold),
                                  onPressed: () =>
                                      logic.insertFormat('**', '**'),
                                  tooltip: '粗体',
                                ),
                                IconButton(
                                  icon: const Icon(Icons.format_italic),
                                  onPressed: () => logic.insertFormat('*', '*'),
                                  tooltip: '斜体',
                                ),
                                IconButton(
                                  icon: const Icon(Icons.code),
                                  onPressed: () => logic.insertFormat('`', '`'),
                                  tooltip: '代码',
                                ),
                                const VerticalDivider(),

                                // 插入按钮 - Insert Buttons
                                IconButton(
                                  icon: const Icon(Icons.link),
                                  onPressed: logic.insertLink,
                                  tooltip: '插入链接',
                                ),
                                IconButton(
                                  icon: const Icon(Icons.image),
                                  onPressed: logic.insertImage,
                                  tooltip: '插入图片',
                                ),
                                IconButton(
                                  icon: const Icon(Icons.table_chart),
                                  onPressed: logic.insertTable,
                                  tooltip: '插入表格',
                                ),
                                const VerticalDivider(),

                                // 模板变量 - Template Variables
                                IconButton(
                                  icon: const Icon(Icons.add_box),
                                  onPressed: logic.insertVariable,
                                  tooltip: '插入变量',
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // 字数统计 - Word Count
                      Obx(() => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${state.wordCount.value} 字',
                              style: const TextStyle(fontSize: 12),
                            ),
                          )),
                    ],
                  ),
                ),

                // 第二行：移动端额外工具（可选）- 优化滚动和触摸
                if (isMobile)
                  SizedBox(
                    height: 48,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        children: [
                          const SizedBox(width: 40), // 对齐折叠按钮
                          _buildMobileToolButton(
                            icon: Icons.undo,
                            label: '撤销',
                            onPressed: logic.undo,
                          ),
                          const SizedBox(width: 8),
                          _buildMobileToolButton(
                            icon: Icons.redo,
                            label: '重做',
                            onPressed: logic.redo,
                          ),
                          const SizedBox(width: 8),
                          _buildMobileToolButton(
                            icon: Icons.format_list_bulleted,
                            label: '列表',
                            onPressed: () => logic.insertFormat('- ', ''),
                          ),
                          const SizedBox(width: 8),
                          _buildMobileToolButton(
                            icon: Icons.format_quote,
                            label: '引用',
                            onPressed: () => logic.insertFormat('> ', ''),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      );
    });
  }

  /// 构建右侧面板 - Build Right Panel
  Widget _buildRightPanel(EditLogic logic, EditState state) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          // 标签栏 - Tab Bar
          const TabBar(
            tabs: [
              Tab(text: '属性'),
              Tab(text: '变量'),
              Tab(text: '版本'),
            ],
          ),

          // 标签内容 - Tab Content
          Expanded(
            child: TabBarView(
              children: [
                _buildPropertiesPanel(logic, state),
                _buildVariablesPanel(logic, state),
                _buildVersionsPanel(logic, state),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 构建属性面板 - Build Properties Panel
  Widget _buildPropertiesPanel(EditLogic logic, EditState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题 - Title
          Obx(() => TextField(
                controller: state.titleController,
                decoration: InputDecoration(
                  labelText: '标题 *',
                  hintText: '输入 Prompt 标题',
                  border: const OutlineInputBorder(),
                  errorText: state.titleError.value.isEmpty
                      ? null
                      : state.titleError.value,
                  errorBorder: state.titleError.value.isEmpty
                      ? null
                      : const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red),
                        ),
                ),
                onChanged: logic.onTitleChanged,
              )),

          const SizedBox(height: 16),

          // 描述 - Description
          Obx(() => TextField(
                controller: state.descriptionController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: '描述 *',
                  hintText: '输入 Prompt 描述',
                  border: const OutlineInputBorder(),
                  errorText: state.descriptionError.value.isEmpty
                      ? null
                      : state.descriptionError.value,
                  errorBorder: state.descriptionError.value.isEmpty
                      ? null
                      : const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red),
                        ),
                ),
                onChanged: logic.onDescriptionChanged,
              )),

          const SizedBox(height: 16),

          // 分类 - Category
          Obx(() => DropdownButtonFormField<String>(
                value: state.selectedCategory.value.isEmpty || 
                       !state.categories.contains(state.selectedCategory.value)
                    ? null
                    : state.selectedCategory.value,
                decoration: const InputDecoration(
                  labelText: '分类',
                  border: OutlineInputBorder(),
                ),
                hint: const Text('请选择分类'),
                items: state.categories
                    .map((category) => DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        ))
                    .toList(),
                onChanged: logic.onCategoryChanged,
              )),

          const SizedBox(height: 16),

          // 标签 - Tags
          const Text('标签',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Obx(() => Container(
                constraints: const BoxConstraints(maxHeight: 200),
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ...state.selectedTags.map((tag) => Chip(
                            label: Text(
                              tag,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onDeleted: () => logic.removeTag(tag),
                            deleteIcon: const Icon(Icons.close, size: 18),
                          )),
                      ActionChip(
                        label: const Text('+ 添加标签'),
                        onPressed: logic.showAddTagDialog,
                      ),
                    ],
                  ),
                ),
              )),

          const SizedBox(height: 16),

          // 文件格式 - File Format
          const Text('文件格式',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Obx(() => Column(
                children: ['md', 'txt', 'doc', 'pdf']
                    .map((format) => RadioListTile<String>(
                          title: Text(format.toUpperCase()),
                          value: format,
                          groupValue: state.selectedFormat.value,
                          onChanged: logic.onFormatChanged,
                          contentPadding: EdgeInsets.zero,
                        ))
                    .toList(),
              )),
        ],
      ),
    );
  }

  /// 构建变量面板 - Build Variables Panel
  Widget _buildVariablesPanel(EditLogic logic, EditState state) {
    return Column(
      children: [
        // 添加变量按钮 - Add Variable Button
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: logic.addVariable,
              icon: const Icon(Icons.add),
              label: const Text('添加变量'),
            ),
          ),
        ),

        // 变量列表 - Variables List
        Expanded(
          child: Obx(() => ListView.builder(
                itemCount: state.variables.length,
                itemBuilder: (context, index) {
                  final variable = state.variables[index];
                  return Card(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '{{${variable.name}}}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontFamily: 'Consolas',
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, size: 20),
                                onPressed: () => logic.removeVariable(index),
                              ),
                            ],
                          ),
                          if (variable.description.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              variable.description,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                            ),
                          ],
                          if (variable.defaultValue.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              '默认值: ${variable.defaultValue}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              )),
        ),
      ],
    );
  }

  /// 构建版本面板 - Build Versions Panel
  Widget _buildVersionsPanel(EditLogic logic, EditState state) {
    return Column(
      children: [
        // 版本信息 - Version Info
        Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('当前版本: ',
                      style: TextStyle(fontWeight: FontWeight.w500)),
                  Obx(() => Text('v${state.currentVersion.value}')),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text('总版本数: ',
                      style: TextStyle(fontWeight: FontWeight.w500)),
                  Obx(() => Text('${state.totalVersions.value}')),
                ],
              ),
            ],
          ),
        ),

        const Divider(),

        // 版本操作按钮 - Version Action Buttons
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: logic.viewVersionHistory,
                  icon: const Icon(Icons.history),
                  label: const Text('版本历史'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: logic.compareVersions,
                  icon: const Icon(Icons.compare_arrows),
                  label: const Text('版本对比'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 构建底部栏 - Build Bottom Bar
  Widget? _buildBottomBar(EditLogic logic, EditState state) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;

        // 移动端显示底部工具栏 - Show bottom toolbar on mobile
        if (screenWidth <= 800) {
          return BottomAppBar(
            height: 56, // 固定高度避免溢出
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: IntrinsicHeight(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.settings),
                          onPressed: logic.showPropertiesPanel,
                          tooltip: '属性',
                        ),
                        IconButton(
                          icon: const Icon(Icons.code),
                          onPressed: logic.showVariablesPanel,
                          tooltip: '变量',
                        ),
                        IconButton(
                          icon: const Icon(Icons.history),
                          onPressed: logic.viewVersionHistory,
                          tooltip: '版本',
                        ),
                        const SizedBox(width: 8),
                        Obx(() => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${state.wordCount.value} 字',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            )),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  /// 构建触摸优化按钮 - Build Touch Optimized Button
  Widget _buildTouchOptimizedButton({
    required Widget icon,
    required VoidCallback onPressed,
    required String tooltip,
    required bool isMobile,
  }) {
    return SizedBox(
      width: isMobile ? 48 : null,
      height: isMobile ? 48 : null,
      child: IconButton(
        icon: icon,
        onPressed: onPressed,
        tooltip: tooltip,
        iconSize: isMobile ? 24 : 20,
        padding: EdgeInsets.all(isMobile ? 12 : 8),
        constraints: BoxConstraints(
          minWidth: isMobile ? 48 : 40,
          minHeight: isMobile ? 48 : 40,
        ),
      ),
    );
  }

  /// 构建移动端工具按钮 - Build Mobile Tool Button
  Widget _buildMobileToolButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: InkWell(
        onTap: () {
          _hapticFeedback();
          onPressed();
        },
        borderRadius: BorderRadius.circular(18),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: Colors.grey.shade700),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 触觉反馈 - Haptic Feedback
  void _hapticFeedback() {
    // 在移动端提供触觉反馈
    try {
      HapticFeedback.lightImpact();
    } catch (e) {
      // 忽略错误，某些平台可能不支持
    }
  }
}
