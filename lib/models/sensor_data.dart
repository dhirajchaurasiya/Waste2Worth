class SensorData {
  final double? temperature;
  final double? humidity;
  final double? ph;
  final double? co2;
  final double? nh3;
  final DateTime timestamp;
  final bool isConnected;

  const SensorData({
    this.temperature,
    this.humidity,
    this.ph,
    this.co2,
    this.nh3,
    required this.timestamp,
    this.isConnected = true,
  });

  factory SensorData.fromMap(Map<String, dynamic> map) {
    return SensorData(
      temperature: map['temperature']?.toDouble(),
      humidity: map['humidity']?.toDouble(),
      ph: map['ph']?.toDouble(),
      co2: map['co2']?.toDouble(),
      nh3: map['nh3']?.toDouble(),
      timestamp: map['timestamp'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['timestamp'])
          : DateTime.now(),
      isConnected: map['isConnected'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'temperature': temperature,
      'humidity': humidity,
      'ph': ph,
      'co2': co2,
      'nh3': nh3,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'isConnected': isConnected,
    };
  }

  SensorData copyWith({
    double? temperature,
    double? humidity,
    double? ph,
    double? co2,
    double? nh3,
    DateTime? timestamp,
    bool? isConnected,
  }) {
    return SensorData(
      temperature: temperature ?? this.temperature,
      humidity: humidity ?? this.humidity,
      ph: ph ?? this.ph,
      co2: co2 ?? this.co2,
      nh3: nh3 ?? this.nh3,
      timestamp: timestamp ?? this.timestamp,
      isConnected: isConnected ?? this.isConnected,
    );
  }

  // Default offline data
  static SensorData get offline => SensorData(
        temperature: null,
        humidity: null,
        ph: null,
        co2: null,
        nh3: null,
        timestamp: DateTime.now(),
        isConnected: false,
      );

  String get temperatureDisplay => temperature?.toStringAsFixed(1) ?? '--';
  String get humidityDisplay => humidity?.toStringAsFixed(1) ?? '--';
  String get phDisplay => ph?.toStringAsFixed(1) ?? '--';
  String get gasLevelDisplay {
    if (co2 == null && nh3 == null) return 'Low';
    return 'CO₂: ${co2?.toStringAsFixed(1) ?? '--'}, NH₃: ${nh3?.toStringAsFixed(1) ?? '--'}';
  }
}
