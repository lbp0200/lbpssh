import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:lbp_ssh/domain/services/auto_sync_scheduler.dart';
import 'package:lbp_ssh/domain/services/sync_service.dart';
import 'package:lbp_ssh/presentation/providers/service_providers.dart';
import 'package:lbp_ssh/presentation/providers/sync_provider.dart';

class MockSyncService extends Mock implements SyncService {}

/// 记录调用并允许手动触发任务的调度器替身。
class RecordingScheduler extends AutoSyncScheduler {
  RecordingScheduler();

  final List<Duration> startedIntervals = <Duration>[];
  int stopCalls = 0;
  int disposeCalls = 0;
  Future<void> Function()? task;

  @override
  void start(Duration interval, Future<void> Function() task) {
    startedIntervals.add(interval);
    this.task = task;
  }

  @override
  void stop() {
    stopCalls++;
  }

  @override
  void dispose() {
    disposeCalls++;
  }
}

SyncConfig _config({
  bool autoSync = true,
  String? token = 'token',
  int interval = 5,
}) {
  return SyncConfig(
    accessToken: token,
    gistId: 'gist-1',
    autoSync: autoSync,
    syncIntervalMinutes: interval,
  );
}

void main() {
  late MockSyncService mockSyncService;

  setUpAll(() {
    registerFallbackValue(SyncConfig(accessToken: 'test_token'));
  });

  setUp(() {
    mockSyncService = MockSyncService();
    when(() => mockSyncService.status).thenReturn(SyncStatusEnum.idle);
    when(() => mockSyncService.getConfig()).thenReturn(null);
    when(() => mockSyncService.lastSyncTime).thenReturn(null);
  });

  ProviderContainer makeContainer(RecordingScheduler scheduler) {
    final container = ProviderContainer(
      overrides: [
        syncServiceProvider.overrideWithValue(mockSyncService),
        autoSyncSchedulerFactoryProvider.overrideWithValue(() => scheduler),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('SyncNotifier 自动同步调度', () {
    test(
      'Given autoSync enabled in stored config, When provider built, Then scheduler starts with configured interval',
      () {
        when(
          () => mockSyncService.getConfig(),
        ).thenReturn(_config(interval: 15));
        final scheduler = RecordingScheduler();
        final container = makeContainer(scheduler);

        container.read(syncProvider);

        expect(scheduler.startedIntervals, [const Duration(minutes: 15)]);
      },
    );

    test(
      'Given autoSync disabled, When provider built, Then scheduler is stopped and not started',
      () {
        when(
          () => mockSyncService.getConfig(),
        ).thenReturn(_config(autoSync: false));
        final scheduler = RecordingScheduler();
        final container = makeContainer(scheduler);

        container.read(syncProvider);

        expect(scheduler.startedIntervals, isEmpty);
        expect(scheduler.stopCalls, 1);
      },
    );

    test(
      'Given no access token, When provider built, Then scheduler is not started',
      () {
        when(
          () => mockSyncService.getConfig(),
        ).thenReturn(_config(token: null));
        final scheduler = RecordingScheduler();
        final container = makeContainer(scheduler);

        container.read(syncProvider);

        expect(scheduler.startedIntervals, isEmpty);
      },
    );

    test(
      'Given saveConfig enables autoSync, When saveConfig called, Then scheduler starts with new interval',
      () async {
        final scheduler = RecordingScheduler();
        final container = makeContainer(scheduler);
        container.read(syncProvider);

        final config = _config(interval: 30);
        when(() => mockSyncService.saveConfig(config)).thenAnswer((_) async {});
        await container.read(syncProvider.notifier).saveConfig(config);

        expect(scheduler.startedIntervals, [const Duration(minutes: 30)]);
      },
    );

    test(
      'Given autoSync running, When saveConfig disables it, Then scheduler is stopped',
      () async {
        when(() => mockSyncService.getConfig()).thenReturn(_config());
        final scheduler = RecordingScheduler();
        final container = makeContainer(scheduler);
        container.read(syncProvider);
        final stopsBefore = scheduler.stopCalls;

        final config = _config(autoSync: false);
        when(() => mockSyncService.saveConfig(config)).thenAnswer((_) async {});
        await container.read(syncProvider.notifier).saveConfig(config);

        expect(scheduler.stopCalls, stopsBefore + 1);
      },
    );

    test(
      'Given scheduled task runs successfully, When task executes, Then uploadConfig is called and status idle',
      () async {
        when(() => mockSyncService.getConfig()).thenReturn(_config());
        when(() => mockSyncService.uploadConfig()).thenAnswer((_) async {});
        final now = DateTime(2026, 1, 1);
        when(() => mockSyncService.lastSyncTime).thenReturn(now);
        final scheduler = RecordingScheduler();
        final container = makeContainer(scheduler);
        container.read(syncProvider);

        await scheduler.task!();

        verify(() => mockSyncService.uploadConfig()).called(1);
        expect(container.read(syncProvider).status, SyncStatusEnum.idle);
        expect(container.read(syncProvider).lastSyncTime, now);
      },
    );

    test(
      'Given scheduled upload fails, When task executes, Then error status is set without throwing',
      () async {
        when(() => mockSyncService.getConfig()).thenReturn(_config());
        when(
          () => mockSyncService.uploadConfig(),
        ).thenThrow(Exception('network down'));
        final scheduler = RecordingScheduler();
        final container = makeContainer(scheduler);
        container.read(syncProvider);

        await expectLater(scheduler.task!(), completes);
        expect(container.read(syncProvider).status, SyncStatusEnum.error);
      },
    );
  });
}
