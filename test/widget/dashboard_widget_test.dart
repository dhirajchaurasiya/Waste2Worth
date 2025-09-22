import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:provider/provider.dart';
import 'package:fireflutter/providers/sensor_provider.dart';
import 'package:fireflutter/providers/userprovider.dart';
import 'package:fireflutter/screens/enhanced_dashboard.dart';
import 'package:fireflutter/models/sensor_data.dart';
import 'package:fireflutter/models/app_error.dart';

// Generate mocks
@GenerateMocks([SensorProvider, Userprovider])
import 'dashboard_widget_test.mocks.dart';

void main() {
  late MockSensorProvider mockSensorProvider;
  late MockUserprovider mockUserProvider;

  setUp(() {
    mockSensorProvider = MockSensorProvider();
    mockUserProvider = MockUserprovider();
  });

  Widget createTestWidget() {
    return MaterialApp(
      home: MultiProvider(
        providers: [
          ChangeNotifierProvider<Userprovider>.value(value: mockUserProvider),
          ChangeNotifierProvider<SensorProvider>.value(
              value: mockSensorProvider),
        ],
        child: DashboardScreen(),
      ),
    );
  }

  group('Dashboard Widget Tests', () {
    testWidgets('should show loading state when sensor data is loading',
        (WidgetTester tester) async {
      // Arrange
      when(mockUserProvider.userName).thenReturn('John Doe');
      when(mockUserProvider.state).thenReturn(UserState.loaded);
      when(mockUserProvider.isConnected).thenReturn(true);
      when(mockSensorProvider.state).thenReturn(DataState.loading);
      when(mockSensorProvider.isConnected).thenReturn(true);

      // Act
      await tester.pumpWidget(createTestWidget());

      // Assert
      expect(find.text('Welcome John Doe!'), findsOneWidget);
      expect(find.text('Loading sensor data...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('should show error state when sensor data fails to load',
        (WidgetTester tester) async {
      // Arrange
      when(mockUserProvider.userName).thenReturn('John Doe');
      when(mockUserProvider.state).thenReturn(UserState.loaded);
      when(mockUserProvider.isConnected).thenReturn(true);
      when(mockSensorProvider.state).thenReturn(DataState.error);
      when(mockSensorProvider.error).thenReturn(AppError.sensorError);
      when(mockSensorProvider.isConnected).thenReturn(false);

      // Act
      await tester.pumpWidget(createTestWidget());

      // Assert
      expect(find.text('Welcome John Doe!'), findsOneWidget);
      expect(find.text('Sensor Offline'), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);
    });

    testWidgets('should show sensor data when loaded successfully',
        (WidgetTester tester) async {
      // Arrange
      final mockSensorData = SensorData(
        temperature: 25.5,
        humidity: 60.0,
        ph: 7.2,
        co2: 400.0,
        nh3: 50.0,
        timestamp: DateTime.now(),
        isConnected: true,
      );

      when(mockUserProvider.userName).thenReturn('John Doe');
      when(mockUserProvider.state).thenReturn(UserState.loaded);
      when(mockUserProvider.isConnected).thenReturn(true);
      when(mockSensorProvider.state).thenReturn(DataState.loaded);
      when(mockSensorProvider.sensorData).thenReturn(mockSensorData);
      when(mockSensorProvider.isConnected).thenReturn(true);
      when(mockSensorProvider.getTemperatureDisplay()).thenReturn('25.5');
      when(mockSensorProvider.getHumidityDisplay()).thenReturn('60.0');
      when(mockSensorProvider.getPhDisplay()).thenReturn('7.2');
      when(mockSensorProvider.getGasLevelDisplay())
          .thenReturn('CO₂: 400.0, NH₃: 50.0');

      // Act
      await tester.pumpWidget(createTestWidget());

      // Assert
      expect(find.text('Welcome John Doe!'), findsOneWidget);
      expect(find.text('Current Compost Status'), findsOneWidget);
      expect(find.text('Temperature'), findsOneWidget);
      expect(find.text('Humidity'), findsOneWidget);
      expect(find.text('pH Level'), findsOneWidget);
      expect(find.text('Gas Levels'), findsOneWidget);
    });

    testWidgets('should show offline indicator when sensor is offline',
        (WidgetTester tester) async {
      // Arrange
      when(mockUserProvider.userName).thenReturn('John Doe');
      when(mockUserProvider.state).thenReturn(UserState.loaded);
      when(mockUserProvider.isConnected).thenReturn(true);
      when(mockSensorProvider.state).thenReturn(DataState.offline);
      when(mockSensorProvider.isConnected).thenReturn(false);
      when(mockSensorProvider.getTemperatureDisplay()).thenReturn('--');
      when(mockSensorProvider.getHumidityDisplay()).thenReturn('--');
      when(mockSensorProvider.getPhDisplay()).thenReturn('--');
      when(mockSensorProvider.getGasLevelDisplay()).thenReturn('Low');

      // Act
      await tester.pumpWidget(createTestWidget());

      // Assert
      expect(find.text('Sensor offline - showing last known data'),
          findsOneWidget);
      expect(find.byIcon(Icons.offline_bolt), findsWidgets);
    });

    testWidgets(
        'should show user offline indicator when user is in offline mode',
        (WidgetTester tester) async {
      // Arrange
      when(mockUserProvider.userName).thenReturn('John Doe');
      when(mockUserProvider.state).thenReturn(UserState.loaded);
      when(mockUserProvider.isConnected).thenReturn(false);
      when(mockSensorProvider.state).thenReturn(DataState.loaded);
      when(mockSensorProvider.isConnected).thenReturn(true);
      when(mockSensorProvider.getTemperatureDisplay()).thenReturn('25.5');
      when(mockSensorProvider.getHumidityDisplay()).thenReturn('60.0');
      when(mockSensorProvider.getPhDisplay()).thenReturn('7.2');
      when(mockSensorProvider.getGasLevelDisplay()).thenReturn('Low');

      // Act
      await tester.pumpWidget(createTestWidget());

      // Assert
      expect(find.text('Welcome John Doe!'), findsOneWidget);
      expect(find.text('(Offline mode)'), findsOneWidget);
    });

    testWidgets('should show composting tips section',
        (WidgetTester tester) async {
      // Arrange
      when(mockUserProvider.userName).thenReturn('John Doe');
      when(mockUserProvider.state).thenReturn(UserState.loaded);
      when(mockUserProvider.isConnected).thenReturn(true);
      when(mockSensorProvider.state).thenReturn(DataState.loaded);
      when(mockSensorProvider.isConnected).thenReturn(true);
      when(mockSensorProvider.getTemperatureDisplay()).thenReturn('25.5');
      when(mockSensorProvider.getHumidityDisplay()).thenReturn('60.0');
      when(mockSensorProvider.getPhDisplay()).thenReturn('7.2');
      when(mockSensorProvider.getGasLevelDisplay()).thenReturn('Low');

      // Act
      await tester.pumpWidget(createTestWidget());

      // Assert
      expect(find.text('Composting Tips'), findsOneWidget);
      expect(
          find.text(
              'Maintain temperature between 35-50°C for optimal decomposition.'),
          findsOneWidget);
      expect(
          find.text('Ensure humidity stays between 40-60%.'), findsOneWidget);
    });

    testWidgets('should trigger refresh when pull to refresh is used',
        (WidgetTester tester) async {
      // Arrange
      when(mockUserProvider.userName).thenReturn('John Doe');
      when(mockUserProvider.state).thenReturn(UserState.loaded);
      when(mockUserProvider.isConnected).thenReturn(true);
      when(mockUserProvider.getUserDetails()).thenAnswer((_) async => {});
      when(mockSensorProvider.state).thenReturn(DataState.loaded);
      when(mockSensorProvider.isConnected).thenReturn(true);
      when(mockSensorProvider.refreshData()).thenAnswer((_) async => {});
      when(mockSensorProvider.getTemperatureDisplay()).thenReturn('25.5');
      when(mockSensorProvider.getHumidityDisplay()).thenReturn('60.0');
      when(mockSensorProvider.getPhDisplay()).thenReturn('7.2');
      when(mockSensorProvider.getGasLevelDisplay()).thenReturn('Low');

      // Act
      await tester.pumpWidget(createTestWidget());
      await tester.fling(
          find.byType(RefreshIndicator), const Offset(0, 300), 1000);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      // Assert
      verify(mockUserProvider.getUserDetails()).called(1);
      verify(mockSensorProvider.refreshData()).called(1);
    });
  });
}
