import 'dart:async';
import 'dart:math' as math;

import 'package:injectable/injectable.dart';
import 'package:sensors_plus/sensors_plus.dart';

enum GameSensorAction { shake, tiltLeft, tiltRight }

abstract class SensorService {
  Stream<GameSensorAction> startListening();
  Future<void> stopListening();
  bool get isSupported;
}

@LazySingleton(as: SensorService)
class AccelerometerSensorService implements SensorService {
  StreamSubscription<AccelerometerEvent>? _subscription;
  StreamController<GameSensorAction>? _controller;
  bool _isSupported = true;
  DateTime _lastShakeAt = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastTiltAt = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  bool get isSupported => _isSupported;

  @override
  Stream<GameSensorAction> startListening() {
    stopListening();
    _controller = StreamController<GameSensorAction>.broadcast();
    _isSupported = true;

    try {
      _subscription =
          accelerometerEventStream(
            samplingPeriod: const Duration(milliseconds: 50),
          ).listen(
            (event) {
              final now = DateTime.now();
              final magnitude = math.sqrt(
                event.x * event.x + event.y * event.y + event.z * event.z,
              );

              // Standard gravity is ~9.81 m/s^2; shake threshold detects clear movement.
              if (magnitude > 18.5 &&
                  now.difference(_lastShakeAt).inMilliseconds > 350) {
                _lastShakeAt = now;
                _controller?.add(GameSensorAction.shake);
              }

              // Tilt detection along X-axis (left > 4.2, right < -4.2)
              if (now.difference(_lastTiltAt).inMilliseconds > 300) {
                if (event.x > 4.2) {
                  _lastTiltAt = now;
                  _controller?.add(GameSensorAction.tiltLeft);
                } else if (event.x < -4.2) {
                  _lastTiltAt = now;
                  _controller?.add(GameSensorAction.tiltRight);
                }
              }
            },
            onError: (Object error, StackTrace stackTrace) {
              _isSupported = false;
              _controller?.addError(error, stackTrace);
            },
            cancelOnError: false,
          );
    } catch (e, st) {
      _isSupported = false;
      _controller?.addError(e, st);
    }

    return _controller!.stream;
  }

  @override
  Future<void> stopListening() async {
    await _subscription?.cancel();
    _subscription = null;
    await _controller?.close();
    _controller = null;
  }
}
