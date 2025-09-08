import 'dart:async';
import 'package:flutter/foundation.dart';

/// Performance monitoring utility for tracking app initialization
class PerformanceMonitor {
  static final PerformanceMonitor _instance = PerformanceMonitor._internal();
  factory PerformanceMonitor() => _instance;
  PerformanceMonitor._internal();

  final Map<String, Stopwatch> _timers = {};
  final Map<String, List<PerformanceMetric>> _metrics = {};
  final List<String> _operationOrder = [];

  /// Start timing an operation
  void startTimer(String operationName) {
    if (_timers.containsKey(operationName)) {
      debugPrint("⚠️ Timer already running for: $operationName");
      return;
    }

    _timers[operationName] = Stopwatch()..start();
    _operationOrder.add(operationName);
    debugPrint("⏱️ Started timing: $operationName");
  }

  /// Stop timing an operation and record the metric
  void stopTimer(String operationName) {
    final timer = _timers.remove(operationName);
    if (timer == null) {
      debugPrint("⚠️ No timer found for: $operationName");
      return;
    }

    timer.stop();
    final duration = timer.elapsedMilliseconds;

    final metric = PerformanceMetric(
      operationName: operationName,
      durationMs: duration,
      timestamp: DateTime.now(),
    );

    _metrics.putIfAbsent(operationName, () => []).add(metric);

    debugPrint("⏱️ $operationName completed in ${duration}ms");
  }

  /// Record a custom metric
  void recordMetric(String operationName, int durationMs, {String? details}) {
    final metric = PerformanceMetric(
      operationName: operationName,
      durationMs: durationMs,
      timestamp: DateTime.now(),
      details: details,
    );

    _metrics.putIfAbsent(operationName, () => []).add(metric);
  }

  /// Get performance summary for all operations
  Map<String, dynamic> getPerformanceSummary() {
    final summary = <String, dynamic>{};

    for (final operationName in _metrics.keys) {
      final metrics = _metrics[operationName]!;
      final totalDuration =
          metrics.fold<int>(0, (sum, m) => sum + m.durationMs);
      final avgDuration = totalDuration / metrics.length;
      final minDuration =
          metrics.map((m) => m.durationMs).reduce((a, b) => a < b ? a : b);
      final maxDuration =
          metrics.map((m) => m.durationMs).reduce((a, b) => a > b ? a : b);

      summary[operationName] = {
        'count': metrics.length,
        'totalDuration': totalDuration,
        'averageDuration': avgDuration.round(),
        'minDuration': minDuration,
        'maxDuration': maxDuration,
        'lastExecution': metrics.last.timestamp.toIso8601String(),
      };
    }

    return summary;
  }

  /// Get detailed metrics for a specific operation
  List<PerformanceMetric> getOperationMetrics(String operationName) {
    return _metrics[operationName] ?? [];
  }

  /// Get the order of operations as they were executed
  List<String> getOperationOrder() {
    return List.unmodifiable(_operationOrder);
  }

  /// Clear all metrics
  void clearMetrics() {
    _timers.clear();
    _metrics.clear();
    _operationOrder.clear();
    debugPrint("🧹 Performance metrics cleared");
  }

  /// Print performance summary to console
  void printPerformanceSummary() {
    final summary = getPerformanceSummary();

    debugPrint("📊 PERFORMANCE SUMMARY:");
    debugPrint("=" * 50);

    for (final entry in summary.entries) {
      final data = entry.value as Map<String, dynamic>;
      debugPrint("${entry.key}:");
      debugPrint("  Count: ${data['count']}");
      debugPrint("  Total: ${data['totalDuration']}ms");
      debugPrint("  Average: ${data['averageDuration']}ms");
      debugPrint(
          "  Range: ${data['minDuration']}ms - ${data['maxDuration']}ms");
      debugPrint("  Last: ${data['lastExecution']}");
      debugPrint("");
    }

    debugPrint("Operation Order:");
    for (int i = 0; i < _operationOrder.length; i++) {
      debugPrint("  ${i + 1}. ${_operationOrder[i]}");
    }
  }

  /// Check if any operation is taking too long
  List<String> getSlowOperations({int thresholdMs = 1000}) {
    final slowOperations = <String>[];

    for (final entry in _metrics.entries) {
      final metrics = entry.value;
      final avgDuration =
          metrics.fold<int>(0, (sum, m) => sum + m.durationMs) / metrics.length;

      if (avgDuration > thresholdMs) {
        slowOperations.add('${entry.key} (${avgDuration.round()}ms avg)');
      }
    }

    return slowOperations;
  }
}

/// Individual performance metric
class PerformanceMetric {
  final String operationName;
  final int durationMs;
  final DateTime timestamp;
  final String? details;

  const PerformanceMetric({
    required this.operationName,
    required this.durationMs,
    required this.timestamp,
    this.details,
  });

  @override
  String toString() {
    final detailsStr = details != null ? ' - $details' : '';
    return '$operationName: ${durationMs}ms$detailsStr';
  }
}

/// Extension for easy performance monitoring
extension PerformanceMonitoring on Future {
  /// Monitor the performance of a Future
  Future<T> monitorPerformance<T>(String operationName) async {
    PerformanceMonitor().startTimer(operationName);

    try {
      final result = await this;
      PerformanceMonitor().stopTimer(operationName);
      return result;
    } catch (e) {
      PerformanceMonitor().stopTimer(operationName);
      rethrow;
    }
  }
}

/// Global instance for easy access
final performanceMonitor = PerformanceMonitor();
