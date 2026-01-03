import 'package:cloud_firestore/cloud_firestore.dart';
class ServiceRequest {
  final String id;
  final String clientId;
  final String clientName;
  final String title;
  final String description;
  final String category;
  final String status; // pending, active, completed, cancelled
  final DateTime createdAt;
  final DateTime? scheduledDate;
  final Map<String, dynamic>? location;
  final List<String> requiredSkills;
  final String? assignedVolunteerId;
  final String? assignedVolunteerName;
  final int applicationsCount;
  final bool isUrgent;
  final List<String> imageUrls;

  ServiceRequest({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.title,
    required this.description,
    required this.category,
    this.status = 'pending',
    required this.createdAt,
    this.scheduledDate,
    this.location,
    this.requiredSkills = const [],
    this.assignedVolunteerId,
    this.assignedVolunteerName,
    this.applicationsCount = 0,
    this.isUrgent = false,
    this.imageUrls = const [],
  });

  factory ServiceRequest.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return ServiceRequest(
      id: doc.id,
      clientId: data['clientId'] ?? '',
      clientName: data['clientName'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      status: data['status'] ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      scheduledDate: data['scheduledDate'] != null 
          ? (data['scheduledDate'] as Timestamp).toDate() 
          : null,
      location: data['location'],
      requiredSkills: List<String>.from(data['requiredSkills'] ?? []),
      assignedVolunteerId: data['assignedVolunteerId'],
      assignedVolunteerName: data['assignedVolunteerName'],
      applicationsCount: data['applicationsCount'] ?? 0,
      isUrgent: data['isUrgent'] ?? false,
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'clientId': clientId,
      'clientName': clientName,
      'title': title,
      'description': description,
      'category': category,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'scheduledDate': scheduledDate != null 
          ? Timestamp.fromDate(scheduledDate!) 
          : null,
      'location': location,
      'requiredSkills': requiredSkills,
      'assignedVolunteerId': assignedVolunteerId,
      'assignedVolunteerName': assignedVolunteerName,
      'applicationsCount': applicationsCount,
      'isUrgent': isUrgent,
      'imageUrls': imageUrls,
    };
  }
}