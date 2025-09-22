import 'package:flutter_test/flutter_test.dart';
import 'package:fireflutter/models/sensor_data.dart';
import 'package:fireflutter/models/app_error.dart';

void main() {
  group('SensorData Model Tests', () {
    test('should create SensorData with required timestamp', () {
      final now = DateTime.now();
      final sensorData = SensorData(timestamp: now);

      expect(sensorData.temperature, isNull);
      expect(sensorData.humidity, isNull);
      expect(sensorData.ph, isNull);
      expect(sensorData.co2, isNull);
      expect(sensorData.nh3, isNull);
      expect(sensorData.timestamp, now);
      expect(sensorData.isConnected, true);
    });

    test('should create SensorData from map', () {
      final now = DateTime.now();
      final map = {
        'temperature': 25.5,
        'humidity': 60.0,
        'ph': 7.2,
        'co2': 400.0,
        'nh3': 10.0,
        'timestamp': now.millisecondsSinceEpoch,
        'isConnected': true,
      };

      final sensorData = SensorData.fromMap(map);

      expect(sensorData.temperature, 25.5);
      expect(sensorData.humidity, 60.0);
      expect(sensorData.ph, 7.2);
      expect(sensorData.co2, 400.0);
      expect(sensorData.nh3, 10.0);
      expect(sensorData.isConnected, true);
      expect(sensorData.timestamp.millisecondsSinceEpoch,
          now.millisecondsSinceEpoch);
    });

    test('should convert SensorData to map', () {
      final now = DateTime.now();
      final sensorData = SensorData(
        temperature: 25.5,
        humidity: 60.0,
        ph: 7.2,
        co2: 400.0,
        nh3: 10.0,
        timestamp: now,
        isConnected: true,
      );

      final map = sensorData.toMap();

      expect(map['temperature'], 25.5);
      expect(map['humidity'], 60.0);
      expect(map['ph'], 7.2);
      expect(map['co2'], 400.0);
      expect(map['nh3'], 10.0);
      expect(map['timestamp'], now.millisecondsSinceEpoch);
      expect(map['isConnected'], true);
    });

    test('should return correct display values for temperature', () {
      final now = DateTime.now();

      // Test with valid temperature
      var sensorData = SensorData(temperature: 25.5, timestamp: now);
      expect(sensorData.temperatureDisplay, '25.5');

      // Test with null temperature
      sensorData = SensorData(timestamp: now);
      expect(sensorData.temperatureDisplay, '--');
    });

    test('should return correct display values for humidity', () {
      final now = DateTime.now();

      // Test with valid humidity
      var sensorData = SensorData(humidity: 60.0, timestamp: now);
      expect(sensorData.humidityDisplay, '60.0');

      // Test with null humidity
      sensorData = SensorData(timestamp: now);
      expect(sensorData.humidityDisplay, '--');
    });

    test('should return correct display values for pH level', () {
      final now = DateTime.now();

      // Test with valid pH
      var sensorData = SensorData(ph: 7.2, timestamp: now);
      expect(sensorData.phDisplay, '7.2');

      // Test with null pH
      sensorData = SensorData(timestamp: now);
      expect(sensorData.phDisplay, '--');
    });

    test('should return correct display values for gas levels', () {
      final now = DateTime.now();

      // Test with valid gas levels
      var sensorData = SensorData(co2: 400.0, nh3: 10.0, timestamp: now);
      expect(sensorData.gasLevelDisplay, 'CO₂: 400.0, NH₃: 10.0');

      // Test with null gas levels
      sensorData = SensorData(timestamp: now);
      expect(sensorData.gasLevelDisplay, 'Low');
    });

    test('should create offline sensor data', () {
      final offlineData = SensorData.offline;

      expect(offlineData.temperature, isNull);
      expect(offlineData.humidity, isNull);
      expect(offlineData.ph, isNull);
      expect(offlineData.co2, isNull);
      expect(offlineData.nh3, isNull);
      expect(offlineData.isConnected, false);
      expect(offlineData.timestamp, isNotNull);
    });
  });

  group('AppError Tests', () {
    test('should create network error', () {
      expect(AppError.networkError.type, ErrorType.network);
      expect(AppError.networkError.message, contains('connection'));
    });

    test('should create Firebase error', () {
      expect(AppError.firebaseError.type, ErrorType.firebase);
      expect(AppError.firebaseError.message, contains('Firebase'));
    });

    test('should create custom error', () {
      final customError = AppError.custom('Custom test error');
      expect(customError.type, ErrorType.unknown);
      expect(customError.message, 'Custom test error');
    });

    test('should have correct toString implementation', () {
      final error = AppError.networkError;
      expect(error.toString(), contains('AppError'));
    });
  });
}
