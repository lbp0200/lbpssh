import '../../core/constants/app_constants.dart';

/// 同步配置
class SyncConfig {
  final String? accessToken;
  final String? gistId; // GitHub Gist ID，首次上传时自动创建
  final String gistFilename; // Gist 中的文件名
  final bool autoSync;
  final int syncIntervalMinutes;

  SyncConfig({
    this.accessToken,
    this.gistId,
    this.gistFilename = AppConstants.defaultGistFilename,
    this.autoSync = false,
    this.syncIntervalMinutes = AppConstants.defaultSyncIntervalMinutes,
  });

  Map<String, dynamic> toJson() => {
    'accessToken': accessToken,
    'gistId': gistId,
    'gistFilename': gistFilename,
    'autoSync': autoSync,
    'syncIntervalMinutes': syncIntervalMinutes,
  };

  /// 向后兼容旧的 repo 格式字段
  factory SyncConfig.fromJson(Map<String, dynamic> json) => SyncConfig(
    accessToken: json['accessToken'] as String?,
    gistId: json['gistId'] as String?,
    gistFilename:
        (json['gistFilename'] as String?) ?? AppConstants.defaultGistFilename,
    autoSync: (json['autoSync'] as bool?) ?? false,
    syncIntervalMinutes:
        (json['syncIntervalMinutes'] as int?) ??
        AppConstants.defaultSyncIntervalMinutes,
  );
}

/// 同步状态
enum SyncStatusEnum { idle, syncing, success, error }

/// 导入导出状态
enum ImportExportStatus { idle, exporting, importing, success, error }
