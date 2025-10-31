import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'version_state.dart';
import '../../data/services/prompt_service.dart';
import '../../data/models/prompt_version_model.dart';

/// 版本管理逻辑控制器
class VersionLogic extends GetxController {
  final VersionState state = VersionState();

  @override
  void onInit() {
    super.onInit();
    debugPrint("VersionLogic: 初始化");
    final id = Get.parameters['id'];
    if (id != null) {
      state.promptId.value = id;
      loadVersionHistory();
    } else {
      state.errorMessage.value = "未提供 Prompt ID";
      state.isLoading.value = false;
    }
    // 监听搜索框变化
    state.searchController.addListener(() {
      if (state.searchQuery.value != state.searchController.text) {
        state.searchQuery.value = state.searchController.text;
        _applyFiltersAndSort();
      }
    });
  }

  @override
  void onClose() {
    state.dispose();
    super.onClose();
  }

  /// 加载版本历史
  Future<void> loadVersionHistory() async {
    try {
      state.isLoading.value = true;
      state.errorMessage.value = '';
      debugPrint("VersionLogic: 加载版本历史, id: ${state.promptId.value}");

      // 直接从 PromptService 获取版本数据
      final versionMaps =
          await PromptService.to.getPromptVersions(state.promptId.value);
      final versionModels =
          versionMaps.map((map) => PromptVersionModel.fromJson(map)).toList();

      state.versions.assignAll(versionModels);
      _applyFiltersAndSort(); // 应用初始排序
    } catch (e) {
      debugPrint("VersionLogic: 加载版本历史失败 - 错误: $e");
      state.errorMessage.value = "加载版本历史失败，请重试。";
    } finally {
      state.isLoading.value = false;
    }
  }

  /// 应用筛选和排序
  void _applyFiltersAndSort() {
    var result = List<PromptVersionModel>.from(state.versions);

    // 筛选
    if (state.searchQuery.value.isNotEmpty) {
      final query = state.searchQuery.value.toLowerCase();
      result = result
          .where((v) =>
              v.title.toLowerCase().contains(query) ||
              v.content.toLowerCase().contains(query) ||
              v.changeSummary.toLowerCase().contains(query))
          .toList();
    }

    // 排序
    switch (state.sortOrder.value) {
      case 'time_asc':
        result.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case 'version_desc':
        result.sort((a, b) => b.versionNumber.compareTo(a.versionNumber));
        break;
      case 'version_asc':
        result.sort((a, b) => a.versionNumber.compareTo(b.versionNumber));
        break;
      case 'time_desc':
      default:
        result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
    }
    state.filteredVersions.assignAll(result);
  }

  /// 改变排序方式
  void changeSortOrder(String order) {
    state.sortOrder.value = order;
    _applyFiltersAndSort();
  }

  /// 切换版本选择
  void toggleVersionSelection(String versionId) {
    if (state.selectedVersions.contains(versionId)) {
      state.selectedVersions.remove(versionId);
    } else {
      if (state.selectedVersions.length >= 2) {
        Get.snackbar('提示', '最多只能选择2个版本进行对比');
        return;
      }
      state.selectedVersions.add(versionId);
    }
  }

  /// 回滚到指定版本
  Future<void> rollbackToVersion(int versionNumber) async {
    // ... [回滚逻辑，调用 PromptService] ...
  }
}
