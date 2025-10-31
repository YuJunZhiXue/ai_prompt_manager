import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/prompt_model.dart' show TemplateVariable;

/// 编辑页面状态管理
class EditState {
  // --- 表单控制器 ---
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController contentController = TextEditingController();

  // --- 核心状态 ---
  final isNewPrompt = true.obs;
  final promptId = ''.obs;
  final hasUnsavedChanges = false.obs;

  // --- UI 状态 ---
  final isLoading = true.obs; // 初始为 true，等待数据加载
  final isSaving = false.obs;
  final isPreviewMode = false.obs;
  final errorMessage = ''.obs;
  final titleError = ''.obs; // 标题字段的特定错误信息

  // --- 内容属性 ---
  final selectedCategory = '其他'.obs;
  final selectedTags = <String>{}.obs;
  final selectedFormat = 'md'.obs;
  final variables = <TemplateVariable>[].obs;

  // --- 数据列表 ---
  final List<String> availableCategories = [
    '写作助手',
    '代码生成',
    '数据分析',
    '创意设计',
    '学习教育',
    '商务办公',
    '生活娱乐',
    '其他'
  ];

  /// 释放资源
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    contentController.dispose();
  }
}
