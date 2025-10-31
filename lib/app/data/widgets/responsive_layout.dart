import 'package:flutter/material.dart';

// 导入我们定义的枚举
import '../../core/enums/app_enums.dart';

/// 响应式布局 Widget - Responsive Layout
///
/// 🎯 作用:
/// 这是一个强大的布局工具，可以根据屏幕的宽度自动选择显示最适合的 Widget。
/// 它是构建能够同时适配手机、平板和桌面的应用的核心。
///
/// 👨‍🏫 导师讲解:
/// 响应式设计的核心思想是“一套代码，多端适配”。我们不为每个平台写一套独立的UI，
/// 而是让UI能够“响应”屏幕尺寸的变化，自动调整布局。
///
/// 这个 Widget 使用了 `LayoutBuilder`，它是 Flutter 中进行响应式布局的关键。
/// `LayoutBuilder` 提供了一个 `constraints` 对象，我们可以从中获取到当前 Widget 可用的最大宽度和高度，
/// 然后根据这些尺寸信息来决定如何布局。
class ResponsiveLayout extends StatelessWidget {
  /// 手机端显示的 Widget
  final Widget mobile;

  /// 平板端显示的 Widget (可选，如果未提供，则在平板上显示 mobile)
  final Widget? tablet;

  /// 桌面端显示的 Widget (可选，如果未提供，则在桌面上显示 tablet 或 mobile)
  final Widget? desktop;

  /// 手机和平板的断点（Breakpoint）
  /// 当屏幕宽度超过这个值时，就认为是平板
  final double mobileBreakpoint;

  /// 平板和桌面的断点
  /// 当屏幕宽度超过这个值时，就认为是桌面
  final double tabletBreakpoint;

  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
    this.mobileBreakpoint = 600,
    this.tabletBreakpoint = 1200,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        debugPrint("当前可用宽度: ${constraints.maxWidth}");
        if (constraints.maxWidth >= tabletBreakpoint) {
          // 宽度 >= 1200, 判定为桌面
          debugPrint("布局选择: 桌面 (Desktop)");
          return desktop ??
              tablet ??
              mobile; // 优先用 desktop, 其次 tablet, 最后 mobile
        } else if (constraints.maxWidth >= mobileBreakpoint) {
          // 宽度 >= 600, 判定为平板
          debugPrint("布局选择: 平板 (Tablet)");
          return tablet ?? mobile; // 优先用 tablet, 其次 mobile
        } else {
          // 宽度 < 600, 判定为手机
          debugPrint("布局选择: 手机 (Mobile)");
          return mobile;
        }
      },
    );
  }

  // --- 静态辅助方法 ---
  // 这些静态方法提供了便捷的方式来获取响应式的值，而无需每次都写 LayoutBuilder。
  // 它们通常在构建具体 Widget 时使用。

  /// 获取当前设备类型
  /// 💡 使用 `MediaQuery.of(context).size.width` 获取的是整个屏幕的宽度。
  static DeviceType getDeviceType(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1200) return DeviceType.desktop;
    if (width >= 600) return DeviceType.tablet;
    return DeviceType.mobile;
  }

  /// 判断是否为移动设备
  static bool isMobile(BuildContext context) =>
      getDeviceType(context) == DeviceType.mobile;

  /// 判断是否为平板设备
  static bool isTablet(BuildContext context) =>
      getDeviceType(context) == DeviceType.tablet;

  /// 判断是否为桌面设备
  static bool isDesktop(BuildContext context) =>
      getDeviceType(context) == DeviceType.desktop;

  /// 根据设备类型返回不同的值 (泛型方法)
  /// 这是一个非常通用的工具，可以用于任何类型的值，如 `double`, `int`, `EdgeInsets` 等。
  /// 示例: `ResponsiveLayout.getValue(context, mobile: 16.0, tablet: 24.0)`
  static T getValue<T>(
    BuildContext context, {
    required T mobile,
    T? tablet,
    T? desktop,
  }) {
    final deviceType = getDeviceType(context);
    switch (deviceType) {
      case DeviceType.desktop:
        return desktop ?? tablet ?? mobile;
      case DeviceType.tablet:
        return tablet ?? mobile;
      case DeviceType.mobile:
        return mobile;
    }
  }

  /// 获取响应式的网格列数
  /// 手机显示2列，平板3列，桌面4列。
  static int getGridColumns(BuildContext context) {
    return getValue(
      context,
      mobile: 2,
      tablet: 3,
      desktop: 4,
    );
  }
}
