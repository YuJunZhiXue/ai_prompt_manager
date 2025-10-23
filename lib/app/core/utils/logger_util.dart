import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';

/// 日志级别枚举
enum LogLevel {
  debug,
  info,
  warning,
  error,
  critical,
}

/// 统一的日志打印工具类 - Unified Logging Utility
/// 提供统一的日志管理，支持不同级别的日志输出和格式化
class LoggerUtil {
  static const String _tag = 'PromptManager';

  /// 当前日志级别，只有大于等于此级别的日志才会输出
  static LogLevel _currentLevel = kDebugMode ? LogLevel.debug : LogLevel.info;

  /// 设置日志级别
  static void setLogLevel(LogLevel level) {
    _currentLevel = level;
  }

  /// 调试日志 - Debug Log
  /// 用于开发调试，记录详细的执行流程
  static void debug(String message, {String? tag, Object? data}) {
    if (_shouldLog(LogLevel.debug)) {
      _log(LogLevel.debug, message, tag: tag, data: data);
    }
  }

  /// 信息日志 - Info Log
  /// 记录重要的业务操作和状态变更
  static void info(String message, {String? tag, Object? data}) {
    if (_shouldLog(LogLevel.info)) {
      _log(LogLevel.info, message, tag: tag, data: data);
    }
  }

  /// 警告日志 - Warning Log
  /// 记录可能的问题和异常情况
  static void warning(String message, {String? tag, Object? data, Object? error}) {
    if (_shouldLog(LogLevel.warning)) {
      _log(LogLevel.warning, message, tag: tag, data: data);
    }
  }

  /// 错误日志 - Error Log
  /// 记录错误信息和异常堆栈
  static void error(String message,
      {String? tag, Object? error, StackTrace? stackTrace}) {
    if (_shouldLog(LogLevel.error)) {
      _log(LogLevel.error, message,
          tag: tag, data: error, stackTrace: stackTrace);
    }
  }

  /// 严重错误日志 - Critical Error Log
  /// 记录严重的系统错误
  static void critical(String message,
      {String? tag, Object? error, StackTrace? stackTrace}) {
    if (_shouldLog(LogLevel.critical)) {
      _log(LogLevel.critical, message,
          tag: tag, data: error, stackTrace: stackTrace);
    }
  }

  /// 业务操作日志 - Business Operation Log
  /// 记录关键业务操作的开始、进行中、完成状态
  static void operation(String operation, String status,
      {String? details, Object? data}) {
    info('[$operation] $status${details != null ? ' - $details' : ''}',
        tag: 'Operation', data: data);
  }

  /// 数据变更日志 - Data Change Log
  /// 记录重要数据的变更情况
  static void dataChange(String entity, String action,
      {String? id, Object? oldValue, Object? newValue}) {
    final message = '[$entity] $action${id != null ? ' (ID: $id)' : ''}';
    final data = {
      if (oldValue != null) 'oldValue': oldValue,
      if (newValue != null) 'newValue': newValue,
    };
    info(message, tag: 'DataChange', data: data.isNotEmpty ? data : null);
  }

  /// API调用日志 - API Call Log
  /// 记录API调用的详细信息
  static void apiCall(String method, String endpoint,
      {int? statusCode,
      Object? requestData,
      Object? responseData,
      Object? error}) {
    final message =
        '[$method] $endpoint${statusCode != null ? ' ($statusCode)' : ''}';
    final data = {
      if (requestData != null) 'request': requestData,
      if (responseData != null) 'response': responseData,
      if (error != null) 'error': error,
    };

    if (error != null) {
      LoggerUtil.error(message, tag: 'API', error: error);
    } else {
      info(message, tag: 'API', data: data.isNotEmpty ? data : null);
    }
  }

  /// 用户交互日志 - User Interaction Log
  /// 记录用户的重要操作
  static void userAction(String action, {String? screen, Object? data}) {
    info('User: $action${screen != null ? ' on $screen' : ''}',
        tag: 'UserAction', data: data);
  }

  /// 性能监控日志 - Performance Monitoring Log
  /// 记录性能相关信息
  static void performance(String operation, Duration duration, {Object? data}) {
    info('Performance: $operation took ${duration.inMilliseconds}ms',
        tag: 'Performance', data: data);
  }

  /// 检查是否应该输出日志
  static bool _shouldLog(LogLevel level) {
    return level.index >= _currentLevel.index;
  }

  /// 内部日志输出方法
  static void _log(LogLevel level, String message,
      {String? tag, Object? data, StackTrace? stackTrace}) {
    final timestamp = DateTime.now().toIso8601String();
    final logTag = tag ?? _tag;
    final levelStr = level.name.toUpperCase().padRight(8);

    // 构建日志消息
    final logMessage = '[$timestamp] [$levelStr] [$logTag] $message';

    // 在调试模式下使用 developer.log，生产模式下使用 print
    if (kDebugMode) {
      developer.log(
        message,
        time: DateTime.now(),
        level: _getLevelValue(level),
        name: logTag,
        error: data is Exception ? data : null,
        stackTrace: stackTrace,
      );
    } else {
      print(logMessage);
    }

    // 如果有附加数据，也输出
    if (data != null) {
      final dataStr = data.toString();
      if (kDebugMode) {
        developer.log('Data: $dataStr', name: logTag);
      } else {
        print('[$timestamp] [$levelStr] [$logTag] Data: $dataStr');
      }
    }

    // 如果有堆栈跟踪，输出堆栈信息
    if (stackTrace != null) {
      if (kDebugMode) {
        developer.log('StackTrace:', name: logTag, stackTrace: stackTrace);
      } else {
        print('[$timestamp] [$levelStr] [$logTag] StackTrace:\n$stackTrace');
      }
    }
  }

  /// 获取日志级别对应的数值
  static int _getLevelValue(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return 500;
      case LogLevel.info:
        return 800;
      case LogLevel.warning:
        return 900;
      case LogLevel.error:
        return 1000;
      case LogLevel.critical:
        return 1200;
    }
  }
}

/// 日志工具类的扩展方法
extension LoggerExtension on Object {
  /// 为任何对象添加日志方法
  void logDebug(String message, {String? tag}) {
    LoggerUtil.debug(message, tag: tag ?? runtimeType.toString());
  }

  void logInfo(String message, {String? tag}) {
    LoggerUtil.info(message, tag: tag ?? runtimeType.toString());
  }

  void logWarning(String message, {String? tag}) {
    LoggerUtil.warning(message, tag: tag ?? runtimeType.toString());
  }

  void logError(String message,
      {Object? error, StackTrace? stackTrace, String? tag}) {
    LoggerUtil.error(message,
        tag: tag ?? runtimeType.toString(),
        error: error,
        stackTrace: stackTrace);
  }
}
