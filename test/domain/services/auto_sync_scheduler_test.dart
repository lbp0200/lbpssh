import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:lbp_ssh/domain/services/auto_sync_scheduler.dart';

/// 可手动触发的假定时器，用于验证调度逻辑而不依赖真实时间。
class _FakeTimer implements Timer {
  _FakeTimer(this.duration, this.callback);

  final Duration duration;
  final void Function(Timer timer) callback;
  bool cancelled = false;
  int tickCount = 0;

  @override
  void cancel() => cancelled = true;

  @override
  bool get isActive => !cancelled;

  @override
  int get tick => tickCount;

  /// 模拟定时器到期。
  void fire() {
    if (cancelled) return;
    tickCount++;
    callback(this);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('AutoSyncScheduler', () {
    late List<_FakeTimer> timers;
    late List<void Function()> callbacks;

    AutoSyncScheduler makeScheduler({
      void Function(Object, StackTrace)? onError,
    }) {
      timers = <_FakeTimer>[];
      callbacks = <void Function()>[];
      return AutoSyncScheduler(
        timerFactory: (duration, cb) {
          final t = _FakeTimer(duration, (_) => cb());
          timers.add(t);
          callbacks.add(cb);
          return t;
        },
        onError: onError,
      );
    }

    test(
      'Given task passed to start, When timer fires, Then task runs',
      () async {
        final scheduler = makeScheduler();
        var ran = 0;

        scheduler.start(const Duration(minutes: 5), () async {
          ran++;
        });

        expect(scheduler.isRunning, isTrue);
        expect(timers, hasLength(1));
        expect(timers.single.duration, const Duration(minutes: 5));

        timers.single.fire();
        await Future<void>.delayed(Duration.zero);

        expect(ran, 1);
        scheduler.dispose();
      },
    );

    test(
      'Given zero or negative interval, When start called, Then no timer is created',
      () {
        final scheduler = makeScheduler();

        scheduler.start(Duration.zero, () async {});
        scheduler.start(const Duration(minutes: -1), () async {});

        expect(timers, isEmpty);
        expect(scheduler.isRunning, isFalse);
      },
    );

    test(
      'Given already running, When start called again, Then timer is not duplicated',
      () {
        final scheduler = makeScheduler();

        scheduler.start(const Duration(minutes: 1), () async {});
        scheduler.start(const Duration(minutes: 1), () async {});

        expect(timers, hasLength(1));
        scheduler.dispose();
      },
    );

    test(
      'Given scheduler running, When stop called, Then timer is cancelled and isRunning false',
      () {
        final scheduler = makeScheduler();

        scheduler.start(const Duration(minutes: 1), () async {});
        scheduler.stop();

        expect(scheduler.isRunning, isFalse);
        expect(timers.single.cancelled, isTrue);
      },
    );

    test(
      'Given first task still running, When next tick fires, Then task is skipped',
      () async {
        final scheduler = makeScheduler();
        final completers = <Completer<void>>[];

        scheduler.start(const Duration(seconds: 1), () {
          final c = Completer<void>();
          completers.add(c);
          return c.future;
        });

        timers.single.fire();
        timers.single.fire(); // 上一次未完成 → 跳过
        timers.single.fire();

        expect(completers, hasLength(1));

        completers.first.complete();
        await Future<void>.delayed(Duration.zero);
        timers.single.fire();

        expect(completers, hasLength(2));
        completers.last.complete();
        await Future<void>.delayed(Duration.zero);
        scheduler.dispose();
      },
    );

    test(
      'Given task throws, When timer fires, Then error is reported and scheduler stays running',
      () async {
        final errors = <Object>[];
        final scheduler = makeScheduler(onError: (e, _) => errors.add(e));

        scheduler.start(const Duration(seconds: 1), () async {
          throw StateError('boom');
        });

        timers.single.fire();
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);

        expect(errors, hasLength(1));
        expect(scheduler.isRunning, isTrue);
        scheduler.dispose();
      },
    );

    test(
      'Given scheduler disposed, When timer fires, Then task does not run',
      () async {
        final scheduler = makeScheduler();
        var ran = 0;

        scheduler.start(const Duration(seconds: 1), () async {
          ran++;
        });
        scheduler.dispose();
        timers.single.fire();
        await Future<void>.delayed(Duration.zero);

        expect(ran, 0);
      },
    );
  });
}
