import 'package:flutter/material.dart';
import '../models/tag_model.dart';

/// 筛选标签组件 - Filter Chips Widget (样式优化版)
///
/// 🎯 作用:
/// 以水平滚动的列表展示所有可用的筛选标签。
class FilterChips extends StatelessWidget {
  final List<TagModel> allTags;
  final Set<String> selectedTags;
  final Function(String) onTagToggle;

  const FilterChips({
    super.key,
    required this.allTags,
    required this.selectedTags,
    required this.onTagToggle,
  });

  @override
  Widget build(BuildContext context) {
    if (allTags.isEmpty) {
      return const SizedBox.shrink(); // 如果没有标签，不显示任何东西
    }

    return Container(
      height: 40, // 固定高度，避免布局跳动
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: allTags.length,
        itemBuilder: (context, index) {
          final tag = allTags[index];
          final isSelected = selectedTags.contains(tag.name);

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: _buildFilterChip(context, tag, isSelected),
          );
        },
      ),
    );
  }

  /// 构建单个筛选标签 (样式优化)
  Widget _buildFilterChip(BuildContext context, TagModel tag, bool isSelected) {
    final bgColor = isSelected
        ? Colors.white.withOpacity(0.8)
        : Colors.white.withOpacity(0.2);
    final textColor = isSelected ? Colors.black : Colors.white;
    final borderColor = isSelected
        ? Colors.white.withOpacity(0.9)
        : Colors.white.withOpacity(0.4);

    return FilterChip(
      label: Text(
        tag.name,
        style: TextStyle(color: textColor, fontWeight: FontWeight.w500),
      ),
      selected: isSelected,
      onSelected: (_) => onTagToggle(tag.name),
      backgroundColor: bgColor,
      selectedColor: bgColor,
      showCheckmark: false,
      side: BorderSide(color: borderColor, width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 0,
      pressElevation: 0,
    );
  }
}
