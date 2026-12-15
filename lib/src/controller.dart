import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'config.dart';
import 'engine.dart';
import 'models.dart';

/// Coordinates a [ScannerEngine], scan delivery, and camera lifecycle.
///
/// The controller owns the engine by default. Dispose it once when finished;
/// widgets that receive a controller do not dispose it. Set [ownsEngine] to
/// false when the engine is managed elsewhere.
class FlexibleScannerController with WidgetsBindingObserver {
  FlexibleScannerController({
    this.config = const ScannerConfig(),
    ScannerEngine? engine,
    this.ownsEngine = true,
  }) : engine = engine ?? MobileScannerEngine(config: config) {
    _state = ValueNotifier<ScannerState>(ScannerState.idle);
    _snapshot = ValueNotifier<ScannerSnapshot>(
      this.engine.state.value.toSnapshot(),
    );
    _engineListener = _handleEngineState;
    this.engine.state.addListener(_engineListener);
    _captureSubscription = this.engine.captures.listen(
      (capture) => unawaited(_processCapture(capture)),
      onError: (Object error, StackTrace stackTrace) =>
          _handleEngineError(error),
    );
  }

  final ScannerConfig config;
  final ScannerEngine engine;
  final bool ownsEngine;

  late final ValueNotifier<ScannerState> _state;
  late final ValueNotifier<ScannerSnapshot> _snapshot;
  late final VoidCallback _engineListener;
  late final StreamSubscription<ScannerEngineCapture> _captureSubscription;
  final StreamController<ScannerResult> _results =
      StreamController<ScannerResult>.broadcast();
  final Map<String, DateTime> _recentCodes = <String, DateTime>{};
  final Set<String> _processingCodes = <String>{};
  Future<void> _operations = Future<void>.value();
  bool _initialized = false;
  bool _observingLifecycle = false;
  bool _manualPause = false;
  bool _resumeAfterLifecycle = false;
  bool _singleResultAccepted = false;
  bool _disposing = false;
  bool _disposed = false;
  DateTime? _lastAcceptedCapture;
  Future<void>? _disposeFuture;

  /// Observable high-level state.
  ValueListenable<ScannerState> get state => _state;

  /// Observable permission, camera, torch, zoom, and error state.
  ValueListenable<ScannerSnapshot> get snapshot => _snapshot;

  /// Stream of validated and invalid results. Values are not stored by this
  /// package after emission except temporarily for duplicate suppression.
  Stream<ScannerResult> get results => _results.stream;

  /// Convenience accessors for camera state.
  bool get torchEnabled => _snapshot.value.torchEnabled;
  bool get torchAvailable => _snapshot.value.torchAvailable;
  ScannerPermissionStatus get permission => _snapshot.value.permission;

  /// Initialize the engine. This does not start the camera.
  Future<void> initialize() => _enqueue<void>(() async {
    await _initializeCore();
  });

  /// Start live camera scanning, requesting camera permission as needed.
  Future<void> start() => _enqueue<void>(() async {
    await _initializeCore();
    if (_singleResultAccepted && config.mode == ScannerMode.single) return;
    _manualPause = false;
    _snapshot.value = _snapshot.value.copyWith(clearError: true);
    final permissionHandler = config.permissionHandler;
    if (permissionHandler != null) {
      final status = await permissionHandler.requestCameraPermission();
      if (status != ScannerPermissionStatus.granted) {
        _snapshot.value = _snapshot.value.copyWith(permission: status);
        _state.value = status == ScannerPermissionStatus.denied
            ? ScannerState.permissionDenied
            : ScannerState.idle;
        return;
      }
    }
    _state.value = ScannerState.initializing;
    try {
      await engine.start();
      _syncStateFromEngine();
    } catch (error, stackTrace) {
      _handleEngineError(error);
      Error.throwWithStackTrace(error, stackTrace);
    }
  });

  /// Stop the camera and release the active camera session.
  Future<void> stop() => _enqueue<void>(() async {
    _manualPause = false;
    _resumeAfterLifecycle = false;
    await engine.stop();
    if (!_disposed) _state.value = ScannerState.stopped;
  });

  /// Pause frame delivery while retaining the camera session.
  Future<void> pause() => _enqueue<void>(() async {
    _manualPause = true;
    _resumeAfterLifecycle = false;
    await engine.pause();
    if (!_disposed) _state.value = ScannerState.paused;
  });

  /// Resume after [pause] or an application lifecycle pause.
  Future<void> resume() => _enqueue<void>(() async {
    _manualPause = false;
    _resumeAfterLifecycle = false;
    await _initializeCore();
    await engine.resume();
    _syncStateFromEngine();
  });

  Future<void> toggleTorch() => _enqueue<void>(() => engine.toggleTorch());

  Future<void> switchCamera() => _enqueue<void>(() => engine.switchCamera());

  /// Set normalized zoom in the range 0–1. Engine support varies by platform.
  Future<void> setZoom(double zoom) {
    if (!zoom.isFinite) throw ArgumentError.value(zoom, 'zoom');
    return _enqueue<void>(() => engine.setZoom(zoom.clamp(0, 1).toDouble()));
  }

  Future<void> resetZoom() => _enqueue<void>(() => engine.resetZoom());

  /// Analyze an image at [path]. Gallery file picking is supplied by the app.
  Future<List<ScannerResult>> scanImage(String path) async {
    _ensureUsable();
    try {
      final capture = await engine.scanImage(path);
      if (capture == null) return const <ScannerResult>[];
      return await _processCapture(capture, ignoreCooldown: true);
    } catch (error) {
      _handleEngineError(error);
      rethrow;
    }
  }

  /// Submit a manually entered code through the same validation and result path.
  Future<ScannerResult?> submitCode(String value) async {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    final result = await _processCapture(
      ScannerEngineCapture(<ScannerEngineBarcode>[
        ScannerEngineBarcode(
          value: trimmed,
          format: ScannerBarcodeFormat.unknown,
        ),
      ]),
      ignoreCooldown: true,
    );
    return result.isEmpty ? null : result.first;
  }

  /// Clear duplicate state and allow a new single result to be accepted.
  Future<void> reset() => _enqueue<void>(() async {
    _recentCodes.clear();
    _processingCodes.clear();
    _lastAcceptedCapture = null;
    _singleResultAccepted = false;
    _manualPause = false;
    _snapshot.value = _snapshot.value.copyWith(clearError: true);
    if (_state.value == ScannerState.error ||
        _state.value == ScannerState.permissionDenied ||
        _state.value == ScannerState.stopped) {
      _state.value = ScannerState.idle;
    }
    if (config.autoStart) {
      await _startCore();
    }
  });

  Future<void> _initializeCore() async {
    _ensureUsable();
    if (_initialized) return;
    _state.value = ScannerState.initializing;
    try {
      await engine.initialize();
      _initialized = true;
      if (!_observingLifecycle) {
        WidgetsBinding.instance.addObserver(this);
        _observingLifecycle = true;
      }
      _syncStateFromEngine();
    } catch (error, stackTrace) {
      _handleEngineError(error);
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  Future<void> _startCore() async {
    await _initializeCore();
    if (_singleResultAccepted && config.mode == ScannerMode.single) return;
    final permissionHandler = config.permissionHandler;
    if (permissionHandler != null) {
      final status = await permissionHandler.requestCameraPermission();
      if (status != ScannerPermissionStatus.granted) {
        _snapshot.value = _snapshot.value.copyWith(permission: status);
        _state.value = status == ScannerPermissionStatus.denied
            ? ScannerState.permissionDenied
            : ScannerState.idle;
        return;
      }
    }
    _state.value = ScannerState.initializing;
    await engine.start();
    _syncStateFromEngine();
  }

  Future<List<ScannerResult>> _processCapture(
    ScannerEngineCapture capture, {
    bool ignoreCooldown = false,
  }) async {
    if (_disposed || _disposing || capture.barcodes.isEmpty) {
      return const <ScannerResult>[];
    }
    if (_singleResultAccepted && config.mode == ScannerMode.single) {
      return const <ScannerResult>[];
    }
    final now = DateTime.now();
    final lastCapture = _lastAcceptedCapture;
    if (!ignoreCooldown &&
        lastCapture != null &&
        now.difference(lastCapture) < config.scanCooldown) {
      return const <ScannerResult>[];
    }

    _recentCodes.removeWhere(
      (key, scannedAt) => now.difference(scannedAt) > config.duplicateWindow,
    );
    final accepted = <ScannerResult>[];
    final candidates = config.detectMultipleBarcodes
        ? capture.barcodes
        : capture.barcodes.take(1);
    for (final barcode in candidates) {
      if (_singleResultAccepted && config.mode == ScannerMode.single) break;
      final key = '${barcode.format.name}:${barcode.value}';
      final scannedAt = _recentCodes[key];
      if (config.preventDuplicates &&
          scannedAt != null &&
          now.difference(scannedAt) <= config.duplicateWindow) {
        continue;
      }
      if (config.preventDuplicates && !_processingCodes.add(key)) continue;

      var result = ScannerResult(
        value: barcode.value,
        format: barcode.format,
        rawBytes: barcode.rawBytes,
        corners: List<Offset>.unmodifiable(barcode.corners),
        timestamp: now,
      );
      final validator = config.validator;
      if (validator != null) {
        try {
          result = result.copyWith(isValid: await validator(result));
        } catch (error) {
          result = result.copyWith(isValid: false);
          _handleEngineError(
            ScannerError(
              code: 'validation_error',
              message: 'Result validation failed.',
              cause: error,
            ),
          );
        }
      }

      if (_disposed || _disposing) {
        _processingCodes.remove(key);
        return List<ScannerResult>.unmodifiable(accepted);
      }

      _processingCodes.remove(key);
      _recentCodes[key] = now;
      accepted.add(result);
      _results.add(result);
      if (result.isValid) {
        _lastAcceptedCapture = now;
        _runFeedback(result);
        if (config.mode == ScannerMode.single) {
          _singleResultAccepted = true;
          unawaited(stop().catchError((Object _) {}));
          break;
        }
      }
    }
    return List<ScannerResult>.unmodifiable(accepted);
  }

  void _runFeedback(ScannerResult result) {
    final feedback = config.feedback;
    if (feedback.vibrate)
      unawaited(HapticFeedback.selectionClick().catchError((Object _) {}));
    final sound = feedback.playSound;
    if (sound != null)
      unawaited(Future<void>.sync(sound).catchError((Object _) {}));
    final onScan = feedback.onScan;
    if (onScan != null) {
      unawaited(
        Future<void>.sync(() => onScan(result)).catchError((Object _) {}),
      );
    }
  }

  void _handleEngineState() {
    if (_disposed) return;
    _syncStateFromEngine();
  }

  void _syncStateFromEngine() {
    if (_disposed) return;
    final value = engine.state.value;
    _snapshot.value = value.toSnapshot();
    if (value.error != null) {
      _state.value = value.permission == ScannerPermissionStatus.denied
          ? ScannerState.permissionDenied
          : ScannerState.error;
    } else if (value.isRunning) {
      _state.value = ScannerState.scanning;
    } else if (_manualPause) {
      _state.value = ScannerState.paused;
    } else if (_state.value == ScannerState.initializing &&
        !value.isStarting &&
        !value.isRunning) {
      _state.value = ScannerState.idle;
    }
  }

  void _handleEngineError(Object error) {
    if (_disposed) return;
    final scannerError = error is ScannerError
        ? error
        : ScannerError(
            code: 'engine_error',
            message: 'Scanner engine error.',
            cause: error,
          );
    _snapshot.value = _snapshot.value.copyWith(
      error: scannerError,
      permission: scannerError.code.toLowerCase().contains('permission')
          ? ScannerPermissionStatus.denied
          : _snapshot.value.permission,
    );
    _state.value = _snapshot.value.permission == ScannerPermissionStatus.denied
        ? ScannerState.permissionDenied
        : ScannerState.error;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_disposed || _disposing) return;
    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        if (_state.value == ScannerState.scanning) {
          _resumeAfterLifecycle = true;
          unawaited(
            _enqueue<void>(() async {
              if (_resumeAfterLifecycle) {
                await engine.pause();
                if (!_disposed) _state.value = ScannerState.paused;
              }
            }).catchError((Object _) {}),
          );
        }
        break;
      case AppLifecycleState.resumed:
        if (_resumeAfterLifecycle && !_manualPause) {
          _resumeAfterLifecycle = false;
          unawaited(
            _enqueue<void>(() async {
              if (!_manualPause) {
                await engine.resume();
                _syncStateFromEngine();
              }
            }).catchError((Object _) {}),
          );
        }
        break;
    }
  }

  Future<T> _enqueue<T>(Future<T> Function() operation) {
    final next = _operations.then<T>((_) async {
      _ensureUsable();
      return operation();
    });
    _operations = next.then<void>(
      (_) {},
      onError: (Object _, StackTrace __) {},
    );
    return next;
  }

  void _ensureUsable() {
    if (_disposed || _disposing)
      throw StateError('Scanner controller has been disposed.');
  }

  /// Release subscriptions and the owned engine. Safe to call more than once.
  Future<void> dispose() => _disposeFuture ??= _disposeCore();

  Future<void> _disposeCore() async {
    if (_disposed) return;
    _disposing = true;
    if (_observingLifecycle) {
      WidgetsBinding.instance.removeObserver(this);
      _observingLifecycle = false;
    }
    await _operations;
    await _captureSubscription.cancel();
    engine.state.removeListener(_engineListener);
    unawaited(_results.close());
    if (ownsEngine) await engine.dispose();
    _disposed = true;
    _state.value = ScannerState.disposed;
    _state.dispose();
    _snapshot.dispose();
  }
}

extension on ScannerEngineState {
  ScannerSnapshot toSnapshot() => ScannerSnapshot(
    permission: permission,
    torchAvailable: torchAvailable,
    torchEnabled: torchEnabled,
    cameraFacing: cameraFacing,
    zoom: zoom,
    isInitialized: isInitialized,
    isRunning: isRunning,
    supportsZoom: supportsZoom,
    supportsImageAnalysis: supportsImageAnalysis,
    supportsScanWindow: supportsScanWindow,
    error: error,
  );
}
