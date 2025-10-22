part of 'app_pages.dart';

/// 路由名称定义 - Route Names Definition
abstract class Routes {
  Routes._();
  
  static const permission = _Paths.permission;
  static const splash = _Paths.splash;
  static const auth = _Paths.auth;
  static const home = _Paths.home;
  static const edit = _Paths.edit;
  static const detail = _Paths.detail;
  static const profile = _Paths.profile;
  static const version = _Paths.version;
}

/// 路径定义 - Paths Definition
abstract class _Paths {
  _Paths._();
  
  static const permission = '/permission';
  static const splash = '/splash';
  static const auth = '/auth';
  static const home = '/home';
  static const edit = '/edit';
  static const detail = '/detail';
  static const profile = '/profile';
  static const version = '/version';
}