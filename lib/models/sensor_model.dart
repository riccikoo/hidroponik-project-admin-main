class SensorData {
  final String sensorName;
  final double value;
  final DateTime timestamp;

  SensorData({
    required this.sensorName,
    required this.value,
    required this.timestamp,
  });

  factory SensorData.fromJson(Map<String, dynamic> json) {
    return SensorData(
      sensorName: json['sensorName'] ?? '', // nama sensor dari backend
      value: (json['value'] ?? 0).toDouble(),
      timestamp: DateTime.tryParse(json['timestamp'] ?? '') ?? DateTime.now(),
    );
  }
}
