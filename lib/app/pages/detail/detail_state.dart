import 'package:get/get.dart';
import '../../data/models/prompt_model.dart';

/// 详情页面状态管理
class DetailState {
  // --- 核心数据 ---
  /// 当前展示的 Prompt 对象
  final Rx<PromptModel?> prompt = Rx<PromptModel?>(null);

  // --- UI 状态 ---
  /// 页面是否正在加载数据
  final isLoading = true.obs;

  /// 是否处于预览模式 (Markdown 渲染 vs 纯文本)
  final isPreviewMode = true.obs;

  /// 页面加载或操作的错误信息
  final errorMessage = ''.obs;

  // --- 版本信息 ---
  /// Prompt 的版本历史列表
  final versions = <Map<String, dynamic>>[].obs;

  /// 释放资源
  void dispose() {
    // 如果有 Controller 在这里，需要 dispose
  }
}
