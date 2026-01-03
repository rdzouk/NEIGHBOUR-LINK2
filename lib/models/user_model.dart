import 'package:cloud_firestore/cloud_firestore.dart';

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

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      userType: data['userType'] ?? 'client',
      photoUrl: data['photoUrl'],
      phone: data['phone'],
      bio: data['bio'],
      skills: List<String>.from(data['skills'] ?? []),
      location: data['location'],
      rating: (data['rating'] ?? 0.0).toDouble(),
      totalReviews: data['totalReviews'] ?? 0,
      completedTasks: data['completedTasks'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      isVerified: data['isVerified'] ?? false,
      badges: List<String>.from(data['badges'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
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
      'createdAt': Timestamp.fromDate(createdAt),
      'isVerified': isVerified,
      'badges': badges,
    };
  }
}