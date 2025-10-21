# Prompt Manager

一个基于 Flutter 的提示词管理应用程序。

## 项目概述

Prompt Manager 是一个用于管理和组织 AI 提示词的桌面和移动应用程序，支持版本控制、标签分类、搜索等功能。

## 技术栈

- **框架**: Flutter 3.19+
- **语言**: Dart
- **状态管理**: GetX
- **本地存储**: SQLite (sqflite)
- **UI组件**: Material Design 3
- **架构模式**: MVC + Service Layer

## 编码规范

### 核心原则

1. **禁止使用 Getters**: 项目中不使用 `get` 关键字定义的 getter 方法，所有属性访问都通过普通方法实现
2. **方法命名**: 使用 `getXxx()` 格式的方法名替代 getter
3. **一致性**: 所有数据访问都使用方法调用形式，确保代码风格统一

### 示例

```dart
// ❌ 错误 - 不使用 getter
class Example {
  String get name => _name;
}

// ✅ 正确 - 使用方法
class Example {
  String getName() => _name;
}
```

### 文件结构

```
lib/
├── app/
│   ├── data/
│   │   ├── models/          # 数据模型
│   │   └── services/        # 服务层
│   ├── modules/
│   │   └── [feature]/       # 功能模块
│   │       ├── controllers/ # 控制器
│   │       ├── views/       # 视图
│   │       └── bindings/    # 依赖绑定
│   └── routes/              # 路由配置
├── core/
│   ├── utils/               # 工具类
│   └── constants/           # 常量定义
└── main.dart                # 应用入口
```

## 开发指南

### 环境要求

- Flutter SDK 3.19+
- Dart SDK 3.3+
- Android Studio / VS Code
- Windows 10+ (开发环境)

### 安装依赖

```bash
flutter pub get
```

### 运行项目

```bash
# Windows 桌面版
flutter run -d windows

# Android 模拟器
flutter run -d android
```

### 构建项目

```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release
```

## 功能特性

- ✅ 提示词创建和编辑
- ✅ 版本控制和历史记录
- ✅ 标签分类和管理
- ✅ 全文搜索功能
- ✅ 导入导出功能
- ✅ 响应式设计
- ✅ 深色模式支持

## 贡献指南

1. 遵循项目编码规范
2. 确保代码通过 `flutter analyze` 检查
3. 添加必要的注释和文档
4. 提交前运行测试

## 许可证

MIT License
