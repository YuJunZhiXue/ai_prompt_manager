import 'dart:ui';

import 'package:flutter/material.dart';

class Utils {
  /// 将十六进制颜色字符串（例如 "#RRGGBB"）转换为 Flutter 的 Color 对象。
  static Color colorFromHex(String hexColor) {
    try {
      final hexCode = hexColor.replaceAll('#', '');
      // 如果颜色代码是6位，则在前面补上 'FF' 表示完全不透明
      final fullHexCode = 'FF$hexCode';
      return Color(int.parse(fullHexCode, radix: 16));
    } catch (e) {
      // 如果颜色格式错误，返回一个默认颜色
      debugPrint("颜色代码解析错误: $hexColor, 错误: $e");
      return Colors.grey;
    }
  }

  /// 将后端的原始错误信息转换为用户友好的提示
  static String getErrorMessage(String error) {
    if (error.contains('Invalid login credentials')) return '邮箱或密码错误';
    if (error.contains('User already registered')) return '该邮箱已被注册';
    if (error.contains('Password should be at least 6 characters')) {
      return '密码长度至少6位';
    }
    if (error.contains('Unable to validate email address')) return '无效的邮箱地址格式';
    if (error.contains('Email not confirmed')) return '您的邮箱尚未验证，请检查收件箱';
    return '发生未知错误，请稍后重试';
  }
}
