import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/services/auto_sync_scheduler.dart';
import '../../domain/services/sync_service.dart';
import 'service_providers.dart';

/// 同步状态类
class SyncStatus {
  final SyncConfig? config;
  final SyncStatusEnum status;
  final DateTime? lastSyncTime;

  const SyncStatus({
    this.config,
    this.status = SyncStatusEnum.idle,
    this.lastSyncTime,
  });

  SyncStatus copyWith({
    SyncConfig? config,
    SyncStatusEnum? status,
    DateTime? lastSyncTime,
  }) {
    return SyncStatus(
      config: config ?? this.config,
      status: status ?? this.status,
      lastSyncTime: lastSyncTime ?? this.lastSyncTime,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SyncStatus &&
          config == other.config &&
          status == other.status &&
          lastSyncTime == other.lastSyncTime;

  @override
  int get hashCode => Object.hash(config, status, lastSyncTime);
}

/// 同步通知器
class SyncNotifier extends Notifier<SyncStatus> {
  AutoSyncScheduler? _autoSyncScheduler;

  @override
  SyncStatus build() {
    final syncService = ref.watch(syncServiceProvider);
    // 后台定时同步调度器：配置启用 autoSync 时按间隔执行上传
    _autoSyncScheduler = ref.watch(autoSyncSchedulerFactoryProvider)();
    ref.onDispose(() => _autoSyncScheduler?.dispose());
    final config = syncService.getConfig();
    _configureAutoSync(config);
    return SyncStatus(
      config: config,
      status: syncService.status,
      lastSyncTime: syncService.lastSyncTime,
    );
  }

  SyncService get _service => ref.read(syncServiceProvider);

  /// 根据配置启动或停止自动同步定时器
  void _configureAutoSync(SyncConfig? config) {
    final scheduler = _autoSyncScheduler;
    if (scheduler == null) return;
    if (config == null ||
        !config.autoSync ||
        config.accessToken == null ||
        config.accessToken!.isEmpty) {
      scheduler.stop();
      return;
    }
    scheduler.start(
      Duration(minutes: config.syncIntervalMinutes),
      _runScheduledUpload,
    );
  }

  /// 后台定时任务：上传当前配置；失败时更新状态但不向外抛异常
  Future<void> _runScheduledUpload() async {
    try {
      await _service.uploadConfig();
      state = state.copyWith(
        status: SyncStatusEnum.idle,
        lastSyncTime: _service.lastSyncTime,
      );
    } catch (_) {
      state = state.copyWith(status: SyncStatusEnum.error);
    }
  }

  Future<void> saveConfig(SyncConfig config) async {
    await _service.saveConfig(config);
    state = state.copyWith(config: config);
    _configureAutoSync(config);
  }

  Future<void> uploadConfig() async {
    state = state.copyWith(status: SyncStatusEnum.syncing);
    try {
      await _service.uploadConfig();
      state = state.copyWith(
        status: SyncStatusEnum.idle,
        lastSyncTime: _service.lastSyncTime,
      );
    } catch (e) {
      state = state.copyWith(status: SyncStatusEnum.error);
      rethrow;
    }
  }

  Future<void> downloadConfig() async {
    state = state.copyWith(status: SyncStatusEnum.syncing);
    try {
      await _service.downloadConfig();
      state = state.copyWith(
        status: SyncStatusEnum.idle,
        lastSyncTime: _service.lastSyncTime,
        config: _service.getConfig(),
      );
    } catch (e) {
      state = state.copyWith(status: SyncStatusEnum.error);
      rethrow;
    }
  }

  Future<void> testConnection() async {
    state = state.copyWith(status: SyncStatusEnum.syncing);
    try {
      await _service.downloadConfig(skipConflictCheck: true);
      state = state.copyWith(status: SyncStatusEnum.idle);
    } catch (e) {
      state = state.copyWith(status: SyncStatusEnum.error);
      rethrow;
    }
  }
}

final syncProvider = NotifierProvider<SyncNotifier, SyncStatus>(
  SyncNotifier.new,
);
