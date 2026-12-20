import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/ssh_connection.dart';
import '../../data/repositories/connection_repository.dart';
import '../../domain/services/app_config_service.dart';
import '../../domain/services/auto_sync_scheduler.dart';
import '../../domain/services/import_export_service.dart';
import '../../domain/services/local_terminal_service.dart';
import '../../domain/services/ssh_config_service.dart';
import '../../domain/services/ssh_service.dart';
import '../../domain/services/sync_service.dart';
import '../../domain/services/terminal_service.dart';

/// ConnectionRepository 单例
final connectionRepositoryProvider = Provider<ConnectionRepository>((ref) {
  final repo = ConnectionRepository();
  // 返回时不再自动 init——由调用方负责 await init()
  return repo;
});

/// TerminalService 单例
final terminalServiceProvider = Provider<TerminalService>((ref) {
  return TerminalService();
});

/// AppConfigService 单例
final appConfigServiceProvider = Provider<AppConfigService>((ref) {
  return AppConfigService.getInstance();
});

/// LocalTerminalService 工厂（测试时可 override 注入替身）
final localTerminalServiceFactoryProvider =
    Provider<LocalTerminalService Function()>((ref) {
      return LocalTerminalService.new;
    });

/// SshService 工厂（测试时可 override 注入替身）
final sshServiceFactoryProvider = Provider<SshService Function()>((ref) {
  return SshService.new;
});

/// SyncService 单例
final syncServiceProvider = Provider<SyncService>((ref) {
  final repo = ref.watch(connectionRepositoryProvider);
  return SyncService(repo);
});

/// AutoSyncScheduler 工厂（测试时可 override 注入假定时器）
final autoSyncSchedulerFactoryProvider = Provider<AutoSyncScheduler Function()>(
  (ref) => AutoSyncScheduler.new,
);

/// ImportExportService 单例
final importExportServiceProvider = Provider<ImportExportService>((ref) {
  final repo = ref.watch(connectionRepositoryProvider);
  return ImportExportService(repo);
});

/// SSH Config 文件条目（从 ~/.ssh/config 解析）
final sshConfigEntriesProvider = Provider<List<SshConfigEntry>>((ref) {
  return SshConfigService.readConfigFile();
});
