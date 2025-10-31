import 'package:flutter/material.dart';
import '../models/prompt_model.dart';

/// 搜索服务 - Search Service
///
/// 🎯 作用:
/// 提供一个纯逻辑的、基于内存的搜索工具集。
/// 它是一个工具类（所有方法都是 `static`），而不是一个需要通过 GetX 管理状态的服务。
///
/// 💡 错误处理:
/// 这个类中的所有方法都处理的是内存中的数据，不涉及网络或文件I/O。
/// 因此，它们是可预测的，**完全不需要使用 `try-catch`**。
class SearchService {
  /// 简单搜索
  /// @param [prompts] 要搜索的 Prompt 列表
  /// @param [keyword] 搜索关键词
  /// @return 返回匹配的 Prompt 列表
  static List<PromptModel> simpleSearch(
    List<PromptModel> prompts,
    String keyword, {
    bool caseSensitive = false,
  }) {
    debugPrint("SearchService: 执行简单搜索, keyword: '$keyword'");
    if (keyword.isEmpty) {
      return prompts; // 如果关键词为空，返回原始列表
    }

    final searchKeyword = caseSensitive ? keyword : keyword.toLowerCase();

    final results = prompts.where((prompt) {
      // 💡 移除模型方法: 直接访问属性进行比较
      final title = caseSensitive ? prompt.title : prompt.title.toLowerCase();
      final description =
          caseSensitive ? prompt.description : prompt.description.toLowerCase();
      final content =
          caseSensitive ? prompt.content : prompt.content.toLowerCase();

      return title.contains(searchKeyword) ||
          description.contains(searchKeyword) ||
          content.contains(searchKeyword) ||
          prompt.tags.any((tag) => (caseSensitive ? tag : tag.toLowerCase())
              .contains(searchKeyword));
    }).toList();

    debugPrint("SearchService: 找到 ${results.length} 个结果");
    return results;
  }

  /// 高级搜索
  /// @param [prompts] 要搜索的 Prompt 列表
  /// @param [criteria] 一个包含多个搜索条件的 Map
  /// @return 返回匹配的 Prompt 列表
  static List<PromptModel> advancedSearch(
    List<PromptModel> prompts,
    Map<String, dynamic> criteria,
  ) {
    debugPrint("SearchService: 执行高级搜索, criteria: $criteria");
    var results = List<PromptModel>.from(prompts);

    // 关键词搜索
    final keyword = criteria['keyword'] as String?;
    if (keyword != null && keyword.isNotEmpty) {
      // ... 可以在这里调用 simpleSearch 或实现更复杂的关键词逻辑 ...
    }

    // 分类筛选
    final category = criteria['category'] as String?;
    if (category != null && category.isNotEmpty) {
      results = results.where((prompt) => prompt.category == category).toList();
    }

    // 格式筛选
    final format = criteria['format'] as String?;
    if (format != null && format.isNotEmpty) {
      // 💡 移除模型方法: `getFormat()` -> `fileFormat`
      results = results.where((prompt) => prompt.fileFormat == format).toList();
    }

    // 标签筛选 (要求 prompt 包含所有指定的标签)
    final tags = criteria['tags'] as List<String>?;
    if (tags != null && tags.isNotEmpty) {
      results = results.where((prompt) {
        return tags.every((tag) => prompt.tags.contains(tag));
      }).toList();
    }

    // 日期范围筛选
    final dateRange = criteria['dateRange'] as DateTimeRange?;
    if (dateRange != null) {
      results = results.where((prompt) {
        return prompt.createdAt.isAfter(dateRange.start) &&
            prompt.createdAt.isBefore(dateRange.end);
      }).toList();
    }

    // 收藏筛选
    final isFavoriteOnly = criteria['isFavoriteOnly'] as bool?;
    if (isFavoriteOnly == true) {
      // 💡 移除模型方法: `getIsFavorite()` -> `(prompt.metadata['isFavorite'] == true)`
      results = results
          .where((prompt) => prompt.metadata['isFavorite'] == true)
          .toList();
    }

    debugPrint("SearchService: 高级搜索找到 ${results.length} 个结果");
    return results;
  }
}
