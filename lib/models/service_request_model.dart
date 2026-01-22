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

  factory ServiceRequest.fromJson(Map<String, dynamic> json) {
    return ServiceRequest(
      id: json['id'] ?? '',
      clientId: json['clientId'] ?? '',
      clientName: json['clientName'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      status: json['status'] ?? 'pending',
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      scheduledDate: json['scheduledDate'] != null 
          ? DateTime.parse(json['scheduledDate']) 
          : null,
      location: json['location'],
      requiredSkills: List<String>.from(json['requiredSkills'] ?? []),
      assignedVolunteerId: json['assignedVolunteerId'],
      assignedVolunteerName: json['assignedVolunteerName'],
      applicationsCount: json['applicationsCount'] ?? 0,
      isUrgent: json['isUrgent'] ?? false,
      imageUrls: List<String>.from(json['imageUrls'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'clientId': clientId,
      'clientName': clientName,
      'title': title,
      'description': description,
      'category': category,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'scheduledDate': scheduledDate?.toIso8601String(),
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