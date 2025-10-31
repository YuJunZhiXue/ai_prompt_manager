import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'edit_logic.dart';
import 'edit_state.dart';

/// 编辑页面视图
class EditView extends StatelessWidget {
  const EditView({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Get.put(EditLogic());
    final state = logic.state;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(logic, state),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF434343), Color(0xFF000000)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          SafeArea(
            child: Obx(() {
              if (state.isLoading.value) {
                return const Center(
                    child: CircularProgressIndicator(color: Colors.white));
              }
              // 响应式布局
              return LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 800) {
                    // 移动端布局
                    return _buildMobileLayout(logic, state);
                  } else {
                    // 桌面端布局
                    return _buildDesktopLayout(logic, state);
                  }
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(EditLogic logic, EditState state) {
    return AppBar(
      backgroundColor: Colors.white.withOpacity(0.1),
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.white),
      title: Obx(() => Text(
            state.isNewPrompt.value ? '新建 Prompt' : '编辑 Prompt',
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold),
          )),
      actions: [
        Obx(() => TextButton(
              onPressed: state.isSaving.value ? null : logic.savePrompt,
              child: state.isSaving.value
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Text('保存',
                      style: TextStyle(color: Colors.white, fontSize: 16)),
            )),
      ],
    );
  }

  Widget _buildMobileLayout(EditLogic logic, EditState state) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            tabs: [Tab(text: '编辑器'), Tab(text: '属性')],
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildEditorPanel(logic, state),
                _buildPropertiesPanel(logic, state),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(EditLogic logic, EditState state) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: _buildEditorPanel(logic, state),
        ),
        Container(
          width: 350,
          color: Colors.black.withOpacity(0.2),
          child: _buildPropertiesPanel(logic, state),
        ),
      ],
    );
  }

  Widget _buildEditorPanel(EditLogic logic, EditState state) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Obx(() => TextField(
                controller: state.titleController,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  hintText: '输入标题',
                  hintStyle: TextStyle(
                      color: Colors.white.withOpacity(0.5), fontSize: 24),
                  border: InputBorder.none,
                  errorText: state.titleError.value.isEmpty
                      ? null
                      : state.titleError.value,
                ),
              )),
          const Divider(color: Colors.white30),
          Expanded(
            child: TextField(
              controller: state.contentController,
              maxLines: null,
              expands: true,
              style: const TextStyle(
                  color: Colors.white, fontSize: 16, height: 1.5),
              decoration: InputDecoration(
                hintText: '在此输入 Prompt 内容...',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertiesPanel(EditLogic logic, EditState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle("描述"),
          TextField(
            controller: state.descriptionController,
            maxLines: 3,
            style: const TextStyle(color: Colors.white),
            decoration: _glassInputDecoration('为你的 Prompt 添加一些描述...'),
          ),
          const SizedBox(height: 24),

          _buildSectionTitle("分类"),
          DropdownButtonFormField<String>(
            value: state.selectedCategory.value,
            items: state.availableCategories
                .map((cat) => DropdownMenuItem(
                      value: cat,
                      child: Text(cat),
                    ))
                .toList(),
            onChanged: logic.onCategoryChanged,
            decoration: _glassInputDecoration(''),
            dropdownColor: Colors.black.withOpacity(0.8),
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 24),

          _buildSectionTitle("标签"),
          // ... [标签输入和显示的逻辑] ...
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
          color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
    );
  }

  InputDecoration _glassInputDecoration(String hintText) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
      filled: true,
      fillColor: Colors.white.withOpacity(0.1),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.5)),
      ),
    );
  }
}
