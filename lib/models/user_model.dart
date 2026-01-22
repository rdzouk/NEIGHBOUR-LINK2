class UserModel {
  final String id;
  final String email;
  final String name;
  final String userType; // 'client' or 'volunteer'
  final String? photoUrl;
  final String? phone;
  final String? bio;
  final List<String> skills;
  final Map<String, dynamic>? location;
  final double rating;
  final int totalReviews;
  final int completedTasks;
  final DateTime createdAt;
  final bool isVerified;
  final List<String> badges;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.userType,
    this.photoUrl,
    this.phone,
    this.bio,
    this.skills = const [],
    this.location,
    this.rating = 0.0,
    this.totalReviews = 0,
    this.completedTasks = 0,
    required this.createdAt,
    this.isVerified = false,
    this.badges = const [],
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      userType: json['userType'] ?? 'client',
      photoUrl: json['photoUrl'],
      phone: json['phone'],
      bio: json['bio'],
      skills: List<String>.from(json['skills'] ?? []),
      location: json['location'],
      rating: (json['rating'] ?? 0.0).toDouble(),
      totalReviews: json['totalReviews'] ?? 0,
      completedTasks: json['completedTasks'] ?? 0,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      isVerified: json['isVerified'] ?? false,
      badges: List<String>.from(json['badges'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'userType': userType,
      'photoUrl': photoUrl,
      'phone': phone,
      'bio': bio,
      'skills': skills,
      'location': location,
      'rating': rating,
      'totalReviews': totalReviews,
      'completedTasks': completedTasks,
      'createdAt': createdAt.toIso8601String(),
      'isVerified': isVerified,
      'badges': badges,
    };
  }
}