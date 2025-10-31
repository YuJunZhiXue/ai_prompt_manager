import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:get/get.dart';

/// 偏好设置服务 - Preferences Service
///
/// 🎯 作用:
/// 负责管理应用的键值对（Key-Value）设置存储。
/// 类似于 Web 开发中的 localStorage，用于持久化存储少量简单数据，如用户设置、主题模式等。
/// 底层实现是读写一个 JSON 文件。
class PreferencesService extends GetxService {
  static PreferencesService get to => Get.find();

  // 存储文件的完整路径
  late String _preferencesFilePath;

  // 内存中的偏好设置缓存，避免频繁读写文件，提高性能。
  final Map<String, dynamic> _preferences = {};

  @override
  Future<void> onInit() async {
    super.onInit();
    debugPrint("PreferencesService: 初始化...");
    await _initializePreferences();
  }

  /// 初始化偏好设置
  Future<void> _initializePreferences() async {
    // 💡 try-catch: 涉及文件系统路径获取和文件读取，这些都可能失败。
    try {
      final directory = await getApplicationDocumentsDirectory();
      _preferencesFilePath = path.join(directory.path, 'app_preferences.json');
      debugPrint("PreferencesService: 偏好设置文件路径: $_preferencesFilePath");
      await _loadPreferences();
    } catch (e) {
      debugPrint("PreferencesService: 初始化失败 - 错误: $e");
      // 即使初始化失败，应用也应能继续运行，只是设置无法加载或保存。
    }
  }

  /// 从文件加载偏好设置到内存缓存
  Future<void> _loadPreferences() async {
    try {
      final file = File(_preferencesFilePath);
      if (await file.exists()) {
        final content = await file.readAsString();
        if (content.isNotEmpty) {
          final data = json.decode(content) as Map<String, dynamic>;
          _preferences.clear();
          _preferences.addAll(data);
          debugPrint("PreferencesService: 偏好设置加载成功，共 ${_preferences.length} 项");
        }
      } else {
        debugPrint("PreferencesService: 偏好设置文件不存在，将首次创建");
      }
    } catch (e) {
      debugPrint("PreferencesService: 加载偏好设置失败 - 错误: $e");
      // 如果加载失败，清空缓存，使用默认值。
      _preferences.clear();
    }
  }

  /// 将内存缓存中的偏好设置保存到文件
  Future<void> _savePreferences() async {
    try {
      final file = File(_preferencesFilePath);
      // 使用 `jsonEncode` 将 Map 转换为格式化的 JSON 字符串，方便阅读。
      final jsonString = JsonEncoder.withIndent('  ').convert(_preferences);
      await file.writeAsString(jsonString);
      debugPrint("PreferencesService: 偏好设置保存成功");
    } catch (e) {
      debugPrint("PreferencesService: 保存偏好设置失败 - 错误: $e");
    }
  }

  // --- 公共的 Getter 和 Setter 方法 ---

  /// 获取字符串值
  String? getString(String key) {
    return _preferences[key] as String?;
  }

  /// 设置字符串值
  Future<void> setString(String key, String value) async {
    debugPrint("PreferencesService: 设置值 -> key: $key, value: $value");
    _preferences[key] = value;
    await _savePreferences();
  }

  /// 获取布尔值
  bool getBool(String key, {bool defaultValue = false}) {
    return _preferences[key] as bool? ?? defaultValue;
  }

  /// 设置布尔值
  Future<void> setBool(String key, bool value) async {
    debugPrint("PreferencesService: 设置值 -> key: $key, value: $value");
    _preferences[key] = value;
    await _savePreferences();
  }

  // ... 其他类型（Int, Double, List）的 Getter/Setter 遵循同样的模式 ...

  /// 删除键值对
  Future<void> remove(String key) async {
    debugPrint("PreferencesService: 删除键 -> key: $key");
    _preferences.remove(key);
    await _savePreferences();
  }

  /// 清空所有偏好设置
  Future<void> clear() async {
    debugPrint("PreferencesService: 清空所有偏好设置");
    _preferences.clear();
    await _savePreferences();
  }
}
