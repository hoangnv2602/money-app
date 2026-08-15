import 'dart:math';
import 'package:logger/logger.dart';

/// Configuration for retry behavior
class RetryConfig {
  final int maxRetries;
  final int baseDelayMs;
  final double backoffMultiplier;
  final int maxDelayMs;

  const RetryConfig({
    this.maxRetries = 5,
    this.baseDelayMs = 1000,
    this.backoffMultiplier = 2.0,
    this.maxDelayMs = 60000,
  });

  /// Default retry config for sync operations
  static const sync = RetryConfig(
    maxRetries: 5,
    baseDelayMs: 1000,
    backoffMultiplier: 2.0,
    maxDelayMs: 60000,
  );

  /// Retry config for critical operations (fewer retries, faster)
  static const critical = RetryConfig(
    maxRetries: 3,
    baseDelayMs: 500,
    backoffMultiplier: 2.0,
    maxDelayMs: 10000,
  );

  /// Retry config for non-critical operations (more retries, slower)
  static const nonCritical = RetryConfig(
    maxRetries: 8,
    baseDelayMs: 2000,
    backoffMultiplier: 2.5,
    maxDelayMs: 120000,
  );
}

/// Handles retry logic with exponential backoff
class RetryHandler {
  final Logger _logger;
  final RetryConfig _config;

  RetryHandler({
    Logger? logger,
    RetryConfig config = RetryConfig.sync,
  })  : _logger = logger ?? Logger(),
        _config = config;

  /// Calculate delay for a given attempt number using exponential backoff
  /// Formula: min(baseDelay * (multiplier ^ attempt), maxDelay) + random jitter
  Duration calculateDelay(int attemptNumber) {
    if (attemptNumber <= 0) return Duration.zero;

    final baseDelay = _config.baseDelayMs * pow(_config.backoffMultiplier, attemptNumber - 1);
    final cappedDelay = min(baseDelay.toDouble(), _config.maxDelayMs.toDouble());

    // Add random jitter (0-10% of delay) to prevent thundering herd
    final jitter = Random().nextDouble() * (cappedDelay * 0.1);
    final totalDelay = cappedDelay + jitter;

    return Duration(milliseconds: totalDelay.round());
  }

  /// Check if should retry based on attempt number
  bool shouldRetry(int currentAttempt) {
    final should = currentAttempt < _config.maxRetries;
    _logger.d('RetryHandler: Attempt $currentAttempt, max ${_config.maxRetries}, should retry: $should');
    return should;
  }

  /// Check if should retry with custom max
  bool shouldRetryWithMax(int currentAttempt, int maxRetries) {
    return currentAttempt < maxRetries;
  }

  /// Execute a function with retry logic
  Future<T> executeWithRetry<T>(
    Future<T> Function() operation, {
    required String operationName,
    int? maxRetries,
    Duration? fixedDelay,
  }) async {
    final maxAttempts = maxRetries ?? _config.maxRetries;

    for (int attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        _logger.d('RetryHandler: Attempt $attempt/$maxAttempts for $operationName');
        return await operation();
      } catch (e, stack) {
        final isLastAttempt = attempt >= maxAttempts;
        final shouldRetryAttempt = attempt < maxAttempts;

        _logger.w('RetryHandler: Attempt $attempt/$maxAttempts failed for $operationName: $e');

        if (shouldRetryAttempt) {
          final delay = fixedDelay ?? calculateDelay(attempt);
          _logger.d('RetryHandler: Waiting $delay before retry');
          await Future.delayed(delay);
        } else {
          _logger.e('RetryHandler: All retry attempts exhausted for $operationName',
              error: e, stackTrace: stack);
          rethrow;
        }
      }
    }

    throw Exception('RetryHandler: Should never reach here');
  }

  /// Execute with retry until success or max attempts
  Future<T?> executeWithRetryOrNull<T>(
    Future<T> Function() operation, {
    required String operationName,
    int? maxRetries,
  }) async {
    try {
      return await executeWithRetry(
        operation,
        operationName: operationName,
        maxRetries: maxRetries,
      );
    } catch (e) {
      _logger.e('RetryHandler: Operation $operationName failed after all retries');
      return null;
    }
  }

  /// Create a delayed future
  Future<void> delay(Duration duration) async {
    await Future.delayed(duration);
  }

  /// Get the configured max retries
  int get maxRetries => _config.maxRetries;
}

/// Represents a retryable error with metadata
class RetryableError implements Exception {
  final String message;
  final Object? originalError;
  final int attemptNumber;
  final bool isNetworkError;
  final bool isServerError;
  final bool isTimeoutError;
  final DateTime occurredAt;

  RetryableError({
    required this.message,
    this.originalError,
    this.attemptNumber = 0,
    this.isNetworkError = false,
    this.isServerError = false,
    this.isTimeoutError = false,
    DateTime? occurredAt,
  }) : occurredAt = occurredAt ?? DateTime.now();

  bool get isRetryable => isNetworkError || isServerError || isTimeoutError;
  bool get isNonRetryable => !isRetryable;

  String get errorType {
    if (isNetworkError) return 'NETWORK';
    if (isServerError) return 'SERVER';
    if (isTimeoutError) return 'TIMEOUT';
    return 'UNKNOWN';
  }

  @override
  String toString() => 'RetryableError[$errorType](attempt=$attemptNumber): $message';
}