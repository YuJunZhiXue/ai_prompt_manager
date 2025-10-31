import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 统一管理应用的颜色、字体、边框等视觉样式。
/// 这样做的好处是，当需要修改应用整体风格时，只需修改这个文件，所有界面都会同步更新。
class AppTheme {
  // 私有构造函数，防止外部实例化
  AppTheme._();

  // --- 核心颜色定义 ---
  // 定义应用的主要颜色，方便在主题中复用。

  /// 主色调: 应用中最常出现的颜色，用于品牌标识，如AppBar、按钮等。
  static const Color primaryColor = Color(0xFF2196F3); // 蓝色
  /// 主色调的变体
  static const Color primaryVariant = Color(0xFF1976D2);

  /// 次要色调: 用于强调或区分UI元素，如浮动按钮、开关等。
  static const Color secondaryColor = Color(0xFF03DAC6); // 青色
  /// 次要色调的变体
  static const Color secondaryVariant = Color(0xFF018786);

  /// 背景色: 应用页面的主要背景颜色。
  static const Color backgroundColor = Color(0xFFF5F5F5); // 浅灰色
  /// 表面色: 卡片、对话框等组件的背景色。
  static const Color surfaceColor = Colors.white;

  /// 卡片颜色
  static const Color cardColor = Colors.white;

  // --- 文字颜色定义 ---

  /// 主要文字颜色: 用于标题和重要文本。
  static const Color textPrimary = Color(0xFF212121); // 深灰色
  /// 次要文字颜色: 用于正文和描述性文本。
  static const Color textSecondary = Color(0xFF757575); // 中灰色
  /// 提示文字颜色: 用于输入框的提示信息。
  static const Color textHint = Color(0xFF9E9E9E); // 浅灰色

  // --- 状态颜色定义 ---

  /// 错误色: 用于表示错误状态，如验证失败、操作失败。
  static const Color errorColor = Color(0xFFB00020);

  /// 警告色: 用于表示需要用户注意的警告信息。
  static const Color warningColor = Color(0xFFFF9800);

  /// 成功色: 用于表示操作成功的状态。
  static const Color successColor = Color(0xFF4CAF50);

  /// 亮色主题
  static ThemeData lightTheme() {
    return ThemeData(
      // 使用 Material 3 设计风格
      useMaterial3: true,
      // 亮度为亮色
      brightness: Brightness.light,

      // 颜色方案
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.light,
        primary: primaryColor,
        secondary: secondaryColor,
        surface: surfaceColor,
        background: backgroundColor,
        error: errorColor,
      ),

      // 应用栏主题
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: textPrimary,
        // 系统状态栏样式
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark, // 状态栏图标为深色
        ),
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),

      // 卡片主题
      cardTheme: CardTheme(
        elevation: 2,
        color: cardColor,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),

      // 输入框主题
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: errorColor),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        hintStyle: const TextStyle(color: textHint),
      ),

      // 按钮主题
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  /// 暗色主题
  static ThemeData darkTheme() {
    // 提示：暗色主题可以根据设计稿进一步详细配置，这里只提供一个基础框架。
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.dark,
        primary: primaryColor,
        secondary: secondaryColor,
        surface: const Color(0xFF121212), // 暗色模式下的表面颜色
        background: const Color(0xFF000000), // 暗色模式下的背景颜色
        error: errorColor,
      ),
      // 你可以在这里为暗色模式配置更详细的 appbarTheme, cardTheme 等
    );
  }
}
