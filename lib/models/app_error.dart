class AppError {
  final String message;
  final String code;
  final DateTime timestamp;
  final ErrorType type;

  AppError({
    required this.message,
    required this.code,
    required this.type,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  static AppError get networkError => AppError(
        message:
            'Network connection failed. Please check your internet connection.',
        code: 'NETWORK_ERROR',
        type: ErrorType.network,
      );

  static AppError get firebaseError => AppError(
        message: 'Unable to connect to Firebase. Please try again later.',
        code: 'FIREBASE_ERROR',
        type: ErrorType.firebase,
      );

  static AppError get sensorError => AppError(
        message: 'Sensor data unavailable. Showing last known values.',
        code: 'SENSOR_ERROR',
        type: ErrorType.sensor,
      );

  static AppError get unknownError => AppError(
        message: 'An unexpected error occurred. Please try again.',
        code: 'UNKNOWN_ERROR',
        type: ErrorType.unknown,
      );

  factory AppError.custom(String message, {String? code, ErrorType? type}) {
    return AppError(
      message: message,
      code: code ?? 'CUSTOM_ERROR',
      type: type ?? ErrorType.unknown,
    );
  }
}

enum ErrorType {
  network,
  firebase,
  sensor,
  validation,
  permission,
  unknown,
}
