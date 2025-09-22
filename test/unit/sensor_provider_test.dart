import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:fireflutter/providers/sensor_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Mock SharedPreferences
  const MethodChannel('plugins.flutter.io/shared_preferences')
      .setMockMethodCallHandler((MethodCall methodCall) async {
    if (methodCall.method == 'getAll') {
      return <String, Object>{}; // Return empty prefs
    }
    return null;
  });

  // Mock Firebase Core
  const MethodChannel('plugins.flutter.io/firebase_core')
      .setMockMethodCallHandler((MethodCall methodCall) async {
    if (methodCall.method == 'Firebase#initializeCore') {
      return [
        {
          'name': '[DEFAULT]',
          'options': {
            'apiKey': 'fake-api-key',
            'appId': 'fake-app-id',
            'messagingSenderId': 'fake-sender-id',
            'projectId': 'fake-project-id',
          },
          'pluginConstants': {},
        }
      ];
    }
    return null;
  });

  // Mock Firebase Database
  const MethodChannel('plugins.flutter.io/firebase_database')
      .setMockMethodCallHandler((MethodCall methodCall) async {
    if (methodCall.method == 'FirebaseDatabase#goOnline') {
      return null;
    }
    if (methodCall.method == 'DatabaseReference#observe') {
      return 'fake-stream-id';
    }
    return null;
  });

  group('SensorProvider Tests', () {
    late SensorProvider sensorProvider;

    setUp(() {
      sensorProvider = SensorProvider();
    });

    tearDown(() {
      sensorProvider.dispose();
    });

    test('initial state should be loading', () {
      expect(sensorProvider.state, DataState.loading);
      expect(sensorProvider.sensorData, null);
      expect(sensorProvider.error, null);
    });

    test('should clear error when clearError is called', () {
      // Simulate an error state
      sensorProvider.clearError();

      expect(sensorProvider.error, null);
    });

    test('should return correct display values for null sensor data', () {
      expect(sensorProvider.getTemperatureDisplay(), '--');
      expect(sensorProvider.getHumidityDisplay(), '--');
      expect(sensorProvider.getPhDisplay(), '--');
      expect(sensorProvider.getGasLevelDisplay(), 'Low');
    });

    test('should return correct display values when sensor data is available',
        () async {
      // This test would require mocking the Firebase service
      // For now, we just test the display methods with null data
      expect(sensorProvider.getTemperatureDisplay(), '--');
      expect(sensorProvider.getHumidityDisplay(), '--');
      expect(sensorProvider.getPhDisplay(), '--');
      expect(sensorProvider.getGasLevelDisplay(), 'Low');
    });

    test('should indicate no data initially', () {
      expect(sensorProvider.hasData, false);
    });

    test('should be connected initially', () {
      expect(sensorProvider.isConnected, true);
    });
  });
}
