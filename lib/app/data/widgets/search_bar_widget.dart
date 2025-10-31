import 'dart:ui';
import 'package:flutter/material.dart';

/// 搜索栏组件 - Search Bar Widget (玻璃拟态版)
///
/// 🎯 作用:
/// 提供一个带有动画效果和玻璃质感的搜索输入框。
class SearchBarWidget extends StatefulWidget {
  final TextEditingController controller;
  final Function(String) onChanged;
  final Function(String)? onSubmitted;
  final VoidCallback? onClear;
  final String hintText;
  final bool autofocus;

  const SearchBarWidget({
    super.key,
    required this.controller,
    required this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.hintText = '搜索...',
    this.autofocus = false,
  });

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _hasText = widget.controller.text.isNotEmpty;
    // 监听文本变化，实时更新UI
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    // 只有在文本是否为空的状态改变时才调用 setState，避免不必要的重绘
    if ((widget.controller.text.isNotEmpty != _hasText)) {
      setState(() {
        _hasText = widget.controller.text.isNotEmpty;
      });
    }
    // 触发外部的回调函数
    widget.onChanged(widget.controller.text);
  }

  void _clearSearch() {
    widget.controller.clear();
    widget.onClear?.call();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24.0),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(24.0),
            border:
                Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
          ),
          child: TextField(
            controller: widget.controller,
            autofocus: widget.autofocus,
            style: const TextStyle(color: Colors.white, fontSize: 16), // 输入文字颜色
            decoration: InputDecoration(
              hintText: widget.hintText,
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
              prefixIcon:
                  Icon(Icons.search, color: Colors.white.withOpacity(0.8)),
              suffixIcon: _hasText
                  ? IconButton(
                      icon: Icon(Icons.clear,
                          color: Colors.white.withOpacity(0.8)),
                      onPressed: _clearSearch,
                      tooltip: '清除搜索',
                    )
                  : null,
              border: InputBorder.none, // 移除默认边框
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            ),
            onSubmitted: widget.onSubmitted,
          ),
        ),
      ),
    );
  }
}
