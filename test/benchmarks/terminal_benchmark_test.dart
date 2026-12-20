@Tags(['benchmark'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lbp_ssh/utils/color_utils.dart';

void main() {
  group('Terminal Performance Benchmarks', () {
    // Generous bounds: these only catch pathological regressions (e.g. an O(n²)
    // cache). Tight wall-clock assertions are unreliable on shared CI runners,
    // where a single GC pause can add tens of milliseconds.
    const uncachedBudgetMs = 2000;
    const cachedBudgetMs = 500;
    const widgetBudgetMs = 2000;

    test('color parsing benchmark - uncached', () {
      final colors = [
        '#FF5733',
        '#00FF00',
        '#0000FF',
        '#FFFF00',
        '#FF00FF',
        '#00FFFF',
        '#FFFFFF',
        '#000000',
      ];

      // Warm-up pass to trigger JIT compilation before measurement.
      // This avoids flaky GC pauses during the timed section
      // when running alongside 1300+ other tests in the same process.
      for (final color in colors) {
        ColorUtils.parseColor(color);
      }

      final stopwatch = Stopwatch()..start();

      // Simulate 1000 frame renders, each parsing 8 colors
      for (int frame = 0; frame < 1000; frame++) {
        for (final color in colors) {
          ColorUtils.parseColor(color);
        }
      }

      stopwatch.stop();

      // Should complete in reasonable time
      print(
        'Uncached: ${stopwatch.elapsedMilliseconds}ms for 8000 color parses',
      );
      expect(stopwatch.elapsedMilliseconds, lessThan(uncachedBudgetMs));
    });

    test('color parsing benchmark - cached', () {
      // Isolate from other test files: the static _colorCache may have been
      // populated by any test that calls parseColorCached earlier in the run.
      ColorUtils.clearCache();

      final colors = [
        '#FF5733',
        '#00FF00',
        '#0000FF',
        '#FFFF00',
        '#FF00FF',
        '#00FFFF',
        '#FFFFFF',
        '#000000',
      ];
      for (final color in colors) {
        ColorUtils.parseColorCached(color);
      }

      final stopwatch = Stopwatch()..start();

      // Simulate 1000 frame renders, each using 8 cached colors
      for (int frame = 0; frame < 1000; frame++) {
        for (final color in colors) {
          ColorUtils.parseColorCached(color);
        }
      }

      stopwatch.stop();

      // Cached should be much faster
      print(
        'Cached: ${stopwatch.elapsedMilliseconds}ms for 8000 color lookups',
      );
      expect(stopwatch.elapsedMilliseconds, lessThan(cachedBudgetMs));
    });

    test('widget build benchmark', () {
      final stopwatch = Stopwatch()..start();

      // Simulate building terminal widgets
      for (int i = 0; i < 100; i++) {
        // Simulate widget construction overhead
        final container = SizedBox(
          width: 800,
          height: 600,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(color: Colors.black),
              ),
            ],
          ),
        );
        // Force compilation
        expect(container, isNotNull);
      }

      stopwatch.stop();

      print(
        'Widget build: ${stopwatch.elapsedMilliseconds}ms for 100 iterations',
      );
      expect(stopwatch.elapsedMilliseconds, lessThan(widgetBudgetMs));
    });
  });
}
