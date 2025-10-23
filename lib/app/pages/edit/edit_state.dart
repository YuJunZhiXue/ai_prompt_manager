import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/prompt_model.dart' show TemplateVariable;

/// 编辑页面状态管理 - Edit Page State Management
///
/// 管理编辑页面的所有状态数据，包括表单控制器、响应式变量等
/// Manages all state data for edit page including form controllers, reactive variables
class EditState {
  // 表单控制器 - Form Controllers
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController contentController = TextEditingController();

  // 基本状态 - Basic State (使用响应式变量)
  final RxString promptId = ''.obs;
  final RxBool isNewPrompt = true.obs;
  final RxBool isPreviewMode = false.obs;
  final RxBool hasUnsavedChanges = false.obs;

  // 内容统计 - Content Statistics (使用响应式变量)
  final RxInt wordCount = 0.obs;
  final RxInt characterCount = 0.obs;

  // 属性设置 - Property Settings (使用响应式变量)
  final RxString selectedCategory = ''.obs;
  final RxList<String> selectedTags = <String>[].obs;
  final RxString selectedFormat = 'md'.obs;

  // 分类数据 - Category Data (初始化默认分类)
  final List<String> categories = [
    '写作助手',
    '代码生成',
    '数据分析',
    '创意设计',
    '学习教育',
    '商务办公',
    '生活娱乐',
    '浏览器自动化',  // 添加缺失的分类
    '其他'
  ];

  // 模板变量 - Template Variables (使用响应式变量)
  final RxList<TemplateVariable> variables = <TemplateVariable>[].obs;

  // 版本管理 - Version Management (使用响应式变量)
  final RxInt currentVersion = 1.obs;
  final RxInt totalVersions = 1.obs;

  // 表单验证错误信息 - Form Validation Error Messages
   RxString titleError = ''.obs;
   RxString descriptionError = ''.obs;
   RxString contentError = ''.obs;
   RxString error = ''.obs;
  
  // 加载状态 - Loading State
  final RxBool isLoading = false.obs;
  
  // 保存状态 - Saving State
  final RxBool isSaving = false.obs;
  
  // 工具栏折叠状态 - Toolbar Collapse State
  final RxBool isToolbarCollapsed = false.obs;
  
  /// 是否展开属性面板（移动端） - Is Properties Panel Expanded (Mobile)
  final RxBool isPropertiesPanelExpanded = false.obs;
}
