import 'package:cloud_firestore/cloud_firestore.dart';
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

  factory Application.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Application(
      id: doc.id,
      requestId: data['requestId'] ?? '',
      volunteerId: data['volunteerId'] ?? '',
      volunteerName: data['volunteerName'] ?? '',
      volunteerPhoto: data['volunteerPhoto'] ?? '',
      message: data['message'] ?? '',
      status: data['status'] ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      volunteerRating: (data['volunteerRating'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'requestId': requestId,
      'volunteerId': volunteerId,
      'volunteerName': volunteerName,
      'volunteerPhoto': volunteerPhoto,
      'message': message,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'volunteerRating': volunteerRating,
    };
  }
}