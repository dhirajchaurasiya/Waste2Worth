import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fireflutter/widgets/error_widgets.dart' as CustomWidgets;
import 'package:fireflutter/models/app_error.dart';

void main() {
  group('Error Widgets Tests', () {
    testWidgets(
        'CustomErrorWidget should display error message and retry button',
        (WidgetTester tester) async {
      // Arrange
      final error = AppError.networkError;
      bool retryPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomWidgets.ErrorWidget(
              error: error,
              onRetry: () {
                retryPressed = true;
              },
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('Connection Problem'), findsOneWidget);
      expect(find.text(error.message), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);
      expect(find.byIcon(Icons.wifi_off), findsOneWidget);

      // Act
      await tester.tap(find.text('Try Again'));
      await tester.pump();

      // Assert
      expect(retryPressed, true);
    });

    testWidgets(
        'CustomErrorWidget should not show retry button when showRetry is false',
        (WidgetTester tester) async {
      // Arrange
      final error = AppError.sensorError;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomWidgets.ErrorWidget(
              error: error,
              showRetry: false,
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('Sensor Offline'), findsOneWidget);
      expect(find.text(error.message), findsOneWidget);
      expect(find.text('Try Again'), findsNothing);
      expect(find.byIcon(Icons.sensors_off), findsOneWidget);
    });

    testWidgets('OfflineIndicator should display offline message',
        (WidgetTester tester) async {
      // Arrange
      const message = 'Device is offline';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomWidgets.OfflineIndicator(message: message),
          ),
        ),
      );

      // Assert
      expect(find.text(message), findsOneWidget);
      expect(find.byIcon(Icons.offline_bolt), findsOneWidget);
    });

    testWidgets('LoadingWidget should display loading indicator and message',
        (WidgetTester tester) async {
      // Arrange
      const message = 'Loading data...';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomWidgets.LoadingWidget(message: message),
          ),
        ),
      );

      // Assert
      expect(find.text(message), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets(
        'CustomErrorWidget should display correct icon for different error types',
        (WidgetTester tester) async {
      // Test Firebase error
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomWidgets.ErrorWidget(error: AppError.firebaseError),
          ),
        ),
      );

      expect(find.byIcon(Icons.cloud_off), findsOneWidget);
      expect(find.text('Service Unavailable'), findsOneWidget);

      // Test sensor error
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomWidgets.ErrorWidget(error: AppError.sensorError),
          ),
        ),
      );

      expect(find.byIcon(Icons.sensors_off), findsOneWidget);
      expect(find.text('Sensor Offline'), findsOneWidget);

      // Test unknown error
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomWidgets.ErrorWidget(error: AppError.unknownError),
          ),
        ),
      );

      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      expect(find.text('Something Went Wrong'), findsOneWidget);
    });
  });
}
