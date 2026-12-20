import 'dart:async';

import '../../utils/app_log.dart';

/// 定时器创建函数（测试时可注入以使用 fake_async 或手动触发）。
typedef TimerFactory =
    Timer Function(Duration duration, void Function() callback);

/// 自动同步调度器：按固定间隔周期性执行同步任务。
///
/// 负责三件事：
/// 1. [start] / [stop] 幂等，重复调用不会叠加多个定时器
/// 2. 上一次任务仍在执行时跳过本次触发，避免并发上传互相覆盖
/// 3. 任务内部异常只记录日志，不向外抛出（后台任务不应导致未捕获异常）
class AutoSyncScheduler {
  AutoSyncScheduler({TimerFactory? timerFactory, this.onError})
    : _timerFactory = timerFactory ?? _defaultTimerFactory;

  static Timer _defaultTimerFactory(
    Duration duration,
    void Function() callback,
  ) => Timer.periodic(duration, (_) => callback());

  final TimerFactory _timerFactory;

  /// 任务执行失败时的回调（默认只记录日志）。
  final void Function(Object error, StackTrace stackTrace)? onError;

  Timer? _timer;
  bool _running = false;
  bool _disposed = false;

  /// 是否正在运行定时器。
  bool get isRunning => _timer != null;

  /// 启动周期任务；[interval] 必须大于 0，否则会被安全忽略。
  void start(Duration interval, Future<void> Function() task) {
    if (interval <= Duration.zero) {
      stop();
      return;
    }
    if (isRunning) return;
    _timer = _timerFactory(interval, () {
      if (_disposed || _running) return;
      _running = true;
      unawaited(
        Future<void>.sync(task)
            .catchError((Object e, StackTrace st) {
              onError?.call(e, st);
              debugPrint('[AutoSync] scheduled task failed: $e');
            })
            .whenComplete(() => _running = false),
      );
    });
  }

  /// 停止定时器（幂等）。
  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// 释放调度器：停止定时器并拒绝后续触发。
  void dispose() {
    _disposed = true;
    stop();
  }
}
