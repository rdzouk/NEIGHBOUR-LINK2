class Application {
  final String id;
  final String requestId;
  final String volunteerId;
  final String volunteerName;
  final String volunteerPhoto;
  final String message;
  final String status; // pending, accepted, rejected
  final DateTime createdAt;
  final double volunteerRating;

  Application({
    required this.id,
    required this.requestId,
    required this.volunteerId,
    required this.volunteerName,
    required this.volunteerPhoto,
    required this.message,
    this.status = 'pending',
    required this.createdAt,
    this.volunteerRating = 0.0,
  });

  factory Application.fromJson(Map<String, dynamic> json) {
    return Application(
      id: json['id'] ?? '',
      requestId: json['requestId'] ?? '',
      volunteerId: json['volunteerId'] ?? '',
      volunteerName: json['volunteerName'] ?? '',
      volunteerPhoto: json['volunteerPhoto'] ?? '',
      message: json['message'] ?? '',
      status: json['status'] ?? 'pending',
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      volunteerRating: (json['volunteerRating'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'requestId': requestId,
      'volunteerId': volunteerId,
      'volunteerName': volunteerName,
      'volunteerPhoto': volunteerPhoto,
      'message': message,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'volunteerRating': volunteerRating,
    };
  }
}
