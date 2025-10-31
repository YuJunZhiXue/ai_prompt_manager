import 'dart:io';
import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:get/get.dart';
import '../models/prompt_model.dart';

/// 存储服务 - Storage Service
///
/// 🎯 作用:
/// 另一个本地文件存储服务，与 `file_service` 功能重叠。
/// 它似乎更侧重于将每个 Prompt 保存为单个 JSON 文件，并管理一些全局配置和索引。
///
/// ⚠️ 注意:
/// 在实际项目中，应与 `file_service` 合并为一个统一的本地数据源服务。
class StorageService extends GetxService {
  static StorageService get to => Get.find();

  // late String _appDataPath;
  late String _promptsPath;
  // late String _versionsPath;
  // late String _configPath;
  // late String _indexPath;
  // late String _backupPath;

  @override
  Future<void> onInit() async {
    super.onInit();
    debugPrint("StorageService: 初始化...");
    await _initializeStorage();
  }

  Future<void> _initializeStorage() async {
    try {
      debugPrint("StorageService: 初始化存储路径...");
      final directory = await getApplicationDocumentsDirectory();
      // 定义一个清晰的根目录
      final rootPath = path.join(directory.path, 'PromptManagerStorage');
      _promptsPath = path.join(rootPath, 'prompts');
      // 确保目录存在
      await Directory(_promptsPath).create(recursive: true);
      debugPrint("StorageService: 存储路径初始化完成于: $_promptsPath");
    } catch (e) {
      debugPrint("StorageService: 存储服务初始化失败 - 错误: $e");
      // 这是一个关键服务的初始化，如果失败，应用可能无法正常工作。
      // 在这里可以考虑抛出异常或进行更复杂的错误处理。
      rethrow;
    }
  }

  /// 保存 Prompt
  Future<bool> savePrompt(PromptModel prompt) async {
    debugPrint("StorageService: 保存 Prompt, id: ${prompt.id}");
    if (prompt.title.isEmpty || prompt.content.isEmpty) {
      debugPrint("StorageService: 保存失败，标题或内容为空");
      return false;
    }
    try {
      final fileName = '${prompt.id}.json';
      final filePath = path.join(_promptsPath, fileName);
      final file = File(filePath);
      await file.writeAsString(jsonEncode(prompt.toJson()));
      debugPrint("StorageService: Prompt 保存成功于: $filePath");
      return true;
    } catch (e) {
      debugPrint("StorageService: 保存 Prompt 失败 - 错误: $e");
      // 返回 false，让调用者知道操作失败
      return false;
    }
  }

  /// 加载单个 Prompt
  Future<PromptModel?> loadPrompt(String promptId) async {
    debugPrint("StorageService: 加载 Prompt, id: $promptId");
    try {
      final fileName = '$promptId.json';
      final filePath = path.join(_promptsPath, fileName);
      final file = File(filePath);

      if (!await file.exists()) {
        debugPrint("StorageService: 加载失败，文件不存在: $filePath");
        return null;
      }

      final content = await file.readAsString();
      final data = json.decode(content) as Map<String, dynamic>;
      final prompt = PromptModel.fromJson(data);
      debugPrint("StorageService: 加载 Prompt 成功, title: ${prompt.title}");
      return prompt;
    } catch (e) {
      debugPrint("StorageService: 加载 Prompt 失败 - 错误: $e");
      return null;
    }
  }

  /// 加载所有 Prompts
  Future<List<PromptModel>> loadAllPrompts() async {
    debugPrint("StorageService: 加载所有 Prompts...");
    final prompts = <PromptModel>[];
    try {
      final promptsDir = Directory(_promptsPath);
      if (!await promptsDir.exists()) {
        debugPrint("StorageService: Prompts 目录不存在，返回空列表");
        return [];
      }

      final entities = promptsDir.listSync();
      for (final entity in entities) {
        if (entity is File && entity.path.endsWith('.json')) {
          // 💡 内部循环的 try-catch:
          // 即使某个文件解析失败，也不应该中断整个加载过程。
          try {
            final content = await entity.readAsString();
            final data = json.decode(content) as Map<String, dynamic>;
            prompts.add(PromptModel.fromJson(data));
          } catch (e) {
            debugPrint("StorageService: 加载文件失败: ${entity.path} - 错误: $e");
            // 跳过这个文件，继续加载下一个
            continue;
          }
        }
      }
      debugPrint("StorageService: 加载了 ${prompts.length} 个 Prompts");
      return prompts;
    } catch (e) {
      debugPrint("StorageService: 加载所有 Prompts 失败 - 错误: $e");
      return []; // 发生严重错误时返回空列表
    }
  }

  /// 删除 Prompt
  Future<bool> deletePrompt(String promptId) async {
    debugPrint("StorageService: 删除 Prompt, id: $promptId");
    try {
      final fileName = '$promptId.json';
      final filePath = path.join(_promptsPath, fileName);
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        debugPrint("StorageService: 删除 Prompt 成功");
        return true;
      }
      debugPrint("StorageService: 删除失败，文件不存在");
      return false;
    } catch (e) {
      debugPrint("StorageService: 删除 Prompt 失败 - 错误: $e");
      return false;
    }
  }
}
