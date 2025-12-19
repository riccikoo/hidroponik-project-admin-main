class UserMessage {
  final int? id;
  final int? userId;
  final String message;
  final DateTime timestamp;

  UserMessage({
    this.id,
    this.userId,
    required this.message,
    required this.timestamp,
  });

  // --- fromJson: Mengubah data dari API (JSON) menjadi Object Flutter ---
  factory UserMessage.fromJson(Map<String, dynamic> json) {
    return UserMessage(
      id: json['id'],
      userId: json['user_id'],
      message: json['message'] ?? '',
      // Parsing timestamp dari string ISO8601 (format standar Flask) ke DateTime
      timestamp: json['timestamp'] != null 
          ? DateTime.parse(json['timestamp']) 
          : DateTime.now(),
    );
  }

  // --- toJson: Mengubah Object Flutter menjadi Map (JSON) untuk dikirim ke API ---
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'message': message,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}