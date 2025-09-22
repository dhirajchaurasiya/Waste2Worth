import 'dart:async';
import 'package:flutter/material.dart';
import '../models/sensor_data.dart';
import '../models/app_error.dart';
import '../services/firebase_service.dart';
import '../services/local_storage_service.dart';

enum DataState {
  loading,
  loaded,
  error,
  offline,
}

class SensorProvider extends ChangeNotifier {
  SensorData? _sensorData;
  AppError? _error;
  DataState _state = DataState.loading;
  StreamSubscription<SensorData>? _subscription;
  bool _isConnected = true;

  // Getters
  SensorData? get sensorData => _sensorData;
  AppError? get error => _error;
  DataState get state => _state;
  bool get isConnected => _isConnected;
  bool get hasData => _sensorData != null;

  SensorProvider() {
    _initializeProvider();
  }

  Future<void> _initializeProvider() async {
    await LocalStorageService.init();
    await _loadCachedData();
    _subscribeToSensorData();
  }

  Future<void> _loadCachedData() async {
    try {
      final cachedData = LocalStorageService.getLastSensorData();
      if (cachedData != null) {
        _sensorData = cachedData;
        _state = DataState.loaded;
        _isConnected = cachedData.isConnected;
        notifyListeners();
      }
    } catch (e) {
      print('Error loading cached data: $e');
    }
  }

  void _subscribeToSensorData() {
    _subscription?.cancel();
    _subscription = FirebaseService.getSensorDataStream().listen(
      (sensorData) {
        _sensorData = sensorData;
        _isConnected = sensorData.isConnected;
        _state = _isConnected ? DataState.loaded : DataState.offline;
        _error = null;
        notifyListeners();
      },
      onError: (error) {
        _handleError(error);
      },
    );
  }

  void _handleError(dynamic error) {
    print('Sensor provider error: $error');

    // Try to use cached data
    final cachedData = LocalStorageService.getLastSensorData();
    if (cachedData != null) {
      _sensorData = cachedData.copyWith(isConnected: false);
      _state = DataState.offline;
      _error = AppError.sensorError;
    } else {
      _sensorData = SensorData.offline;
      _state = DataState.error;
      _error = AppError.sensorError;
    }

    _isConnected = false;
    notifyListeners();
  }

  Future<void> refreshData() async {
    try {
      _state = DataState.loading;
      _error = null;
      notifyListeners();

      // Check connectivity
      final isConnected = await FirebaseService.checkConnectivity();
      if (!isConnected) {
        _handleError(AppError.networkError);
        return;
      }

      // Resubscribe to get fresh data
      _subscribeToSensorData();
    } catch (e) {
      _handleError(e);
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  String getTemperatureDisplay() {
    return _sensorData?.temperatureDisplay ?? '--';
  }

  String getHumidityDisplay() {
    return _sensorData?.humidityDisplay ?? '--';
  }

  String getPhDisplay() {
    return _sensorData?.phDisplay ?? '--';
  }

  String getGasLevelDisplay() {
    return _sensorData?.gasLevelDisplay ?? 'Low';
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
