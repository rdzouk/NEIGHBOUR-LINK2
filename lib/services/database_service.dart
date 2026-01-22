import 'dart:async';
import '../models/user_model.dart';
import '../models/service_request_model.dart';
import '../models/application_model.dart';
import '../models/message_model.dart';
import '../models/review_model.dart';

class DatabaseService {
  // In-memory storage for demo purposes
  final List<UserModel> _users = [];
  final List<ServiceRequest> _serviceRequests = [];
  final List<Application> _applications = [];
  final List<Message> _messages = [];
  final List<Review> _reviews = [];
  final List<Map<String, dynamic>> _chats = [];

  // Stream controllers for real-time updates
  final StreamController<List<ServiceRequest>> _requestsController = 
      StreamController<List<ServiceRequest>>.broadcast();
  final StreamController<List<Application>> _applicationsController = 
      StreamController<List<Application>>.broadcast();
  final StreamController<List<Message>> _messagesController = 
      StreamController<List<Message>>.broadcast();

  // ===== USER OPERATIONS =====
  
  Future<void> updateUser(String userId, Map<String, dynamic> data) async {
    final index = _users.indexWhere((user) => user.id == userId);
    if (index != -1) {
      final user = _users[index];
      _users[index] = UserModel(
        id: user.id,
        email: data['email'] ?? user.email,
        name: data['name'] ?? user.name,
        userType: data['userType'] ?? user.userType,
        photoUrl: data['photoUrl'] ?? user.photoUrl,
        phone: data['phone'] ?? user.phone,
        bio: data['bio'] ?? user.bio,
        skills: List<String>.from(data['skills'] ?? user.skills),
        location: data['location'] ?? user.location,
        rating: (data['rating'] ?? user.rating).toDouble(),
        totalReviews: data['totalReviews'] ?? user.totalReviews,
        completedTasks: data['completedTasks'] ?? user.completedTasks,
        createdAt: user.createdAt,
        isVerified: data['isVerified'] ?? user.isVerified,
        badges: List<String>.from(data['badges'] ?? user.badges),
      );
    }
  }

  Stream<UserModel?> getUserStream(String userId) {
    final controller = StreamController<UserModel?>();
    
    Timer.periodic(const Duration(seconds: 2), (timer) {
      final user = _users.firstWhere(
        (user) => user.id == userId,
        orElse: () => _createDefaultUser(userId),
      );
      controller.add(user);
    });
    
    return controller.stream;
  }

  Future<UserModel?> getUserById(String userId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _users.firstWhere(
      (user) => user.id == userId,
      orElse: () => _createDefaultUser(userId),
    );
  }

  UserModel _createDefaultUser(String userId) {
    return UserModel(
      id: userId,
      email: 'user@example.com',
      name: 'User $userId',
      userType: 'client',
      createdAt: DateTime.now(),
    );
  }

  Future<void> addUser(UserModel user) async {
    _users.add(user);
  }

  // ===== SERVICE REQUEST OPERATIONS =====
  
  Future<String> createServiceRequest(ServiceRequest request) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final newRequest = ServiceRequest(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      clientId: request.clientId,
      clientName: request.clientName,
      title: request.title,
      description: request.description,
      category: request.category,
      createdAt: DateTime.now(),
      scheduledDate: request.scheduledDate,
      requiredSkills: request.requiredSkills,
      isUrgent: request.isUrgent,
    );
    
    _serviceRequests.insert(0, newRequest);
    _requestsController.add(List.from(_serviceRequests));
    return newRequest.id;
  }

  Stream<List<ServiceRequest>> getServiceRequestsStream({String? status, String? clientId}) {
    if (status != null || clientId != null) {
      return _requestsController.stream.map((requests) {
        return requests.where((request) {
          bool matches = true;
          if (status != null) matches = matches && request.status == status;
          if (clientId != null) matches = matches && request.clientId == clientId;
          return matches;
        }).toList();
      });
    }
    return _requestsController.stream;
  }

  Stream<ServiceRequest?> getServiceRequestStream(String requestId) {
    final controller = StreamController<ServiceRequest?>();
    
    Timer.periodic(const Duration(seconds: 2), (timer) {
      final request = _serviceRequests.firstWhere(
        (r) => r.id == requestId,
        orElse: () => ServiceRequest(
          id: '',
          clientId: '',
          clientName: '',
          title: '',
          description: '',
          category: '',
          createdAt: DateTime.now(),
        ),
      );
      controller.add(request);
    });
    
    return controller.stream;
  }

  Future<void> updateServiceRequest(String requestId, Map<String, dynamic> data) async {
    final index = _serviceRequests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      final request = _serviceRequests[index];
      _serviceRequests[index] = ServiceRequest(
        id: request.id,
        clientId: request.clientId,
        clientName: request.clientName,
        title: data['title'] ?? request.title,
        description: data['description'] ?? request.description,
        category: data['category'] ?? request.category,
        status: data['status'] ?? request.status,
        createdAt: request.createdAt,
        scheduledDate: data['scheduledDate'] ?? request.scheduledDate,
        requiredSkills: List<String>.from(data['requiredSkills'] ?? request.requiredSkills),
        isUrgent: data['isUrgent'] ?? request.isUrgent,
        assignedVolunteerId: data['assignedVolunteerId'] ?? request.assignedVolunteerId,
        assignedVolunteerName: data['assignedVolunteerName'] ?? request.assignedVolunteerName,
        applicationsCount: data['applicationsCount'] ?? request.applicationsCount,
      );
      _requestsController.add(List.from(_serviceRequests));
    }
  }

  Future<void> deleteServiceRequest(String requestId) async {
    _serviceRequests.removeWhere((r) => r.id == requestId);
    _requestsController.add(List.from(_serviceRequests));
  }

  // ===== APPLICATION OPERATIONS =====
  
  Future<String> createApplication(Application application) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final newApplication = Application(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      requestId: application.requestId,
      volunteerId: application.volunteerId,
      volunteerName: application.volunteerName,
      volunteerPhoto: application.volunteerPhoto,
      message: application.message,
      createdAt: DateTime.now(),
      volunteerRating: application.volunteerRating,
    );
    
    _applications.add(newApplication);
    
    // Update request applications count
    final requestIndex = _serviceRequests.indexWhere((r) => r.id == application.requestId);
    if (requestIndex != -1) {
      final request = _serviceRequests[requestIndex];
      _serviceRequests[requestIndex] = ServiceRequest(
        id: request.id,
        clientId: request.clientId,
        clientName: request.clientName,
        title: request.title,
        description: request.description,
        category: request.category,
        status: request.status,
        createdAt: request.createdAt,
        scheduledDate: request.scheduledDate,
        requiredSkills: request.requiredSkills,
        isUrgent: request.isUrgent,
        applicationsCount: request.applicationsCount + 1,
      );
      _requestsController.add(List.from(_serviceRequests));
    }
    
    _applicationsController.add(List.from(_applications));
    return newApplication.id;
  }

  Stream<List<Application>> getApplicationsStream({String? requestId, String? volunteerId}) {
    return _applicationsController.stream.map((applications) {
      return applications.where((app) {
        bool matches = true;
        if (requestId != null) matches = matches && app.requestId == requestId;
        if (volunteerId != null) matches = matches && app.volunteerId == volunteerId;
        return matches;
      }).toList();
    });
  }

  Future<void> updateApplication(String applicationId, Map<String, dynamic> data) async {
    final index = _applications.indexWhere((app) => app.id == applicationId);
    if (index != -1) {
      final app = _applications[index];
      _applications[index] = Application(
        id: app.id,
        requestId: app.requestId,
        volunteerId: app.volunteerId,
        volunteerName: app.volunteerName,
        volunteerPhoto: app.volunteerPhoto,
        message: app.message,
        status: data['status'] ?? app.status,
        createdAt: app.createdAt,
        volunteerRating: app.volunteerRating,
      );
      _applicationsController.add(List.from(_applications));
    }
  }

  // ===== CHAT OPERATIONS =====
  
  Future<String> getOrCreateChat(String requestId, String userId1, String userId2) async {
    await Future.delayed(const Duration(milliseconds: 300));
    String chatId = _generateChatId(requestId, userId1, userId2);
    
    if (!_chats.any((chat) => chat['id'] == chatId)) {
      _chats.add({
        'id': chatId,
        'requestId': requestId,
        'participants': [userId1, userId2],
        'createdAt': DateTime.now(),
        'lastMessage': '',
        'lastMessageTime': DateTime.now(),
      });
    }
    
    return chatId;
  }

  String _generateChatId(String requestId, String userId1, String userId2) {
    List<String> ids = [userId1, userId2]..sort();
    return '${requestId}_${ids[0]}_${ids[1]}';
  }

  Future<void> sendMessage(Message message) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final newMessage = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      chatId: message.chatId,
      senderId: message.senderId,
      senderName: message.senderName,
      text: message.text,
      timestamp: DateTime.now(),
    );
    
    _messages.add(newMessage);
    _messagesController.add(List.from(_messages));
    
    // Update chat last message
    final chatIndex = _chats.indexWhere((chat) => chat['id'] == message.chatId);
    if (chatIndex != -1) {
      _chats[chatIndex]['lastMessage'] = message.text;
      _chats[chatIndex]['lastMessageTime'] = DateTime.now();
    }
  }

  Stream<List<Message>> getMessagesStream(String chatId) {
    return _messagesController.stream.map((messages) {
      return messages
          .where((msg) => msg.chatId == chatId)
          .toList()
          .reversed
          .toList();
    });
  }

  Stream<List<Map<String, dynamic>>> getUserChatsStream(String userId) {
    final controller = StreamController<List<Map<String, dynamic>>>();
    
    Timer.periodic(const Duration(seconds: 3), (timer) {
      final userChats = _chats
          .where((chat) => List<String>.from(chat['participants']).contains(userId))
          .toList();
      controller.add(userChats);
    });
    
    return controller.stream;
  }

  // ===== REVIEW OPERATIONS =====
  
  Future<void> createReview(Review review) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final newReview = Review(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      requestId: review.requestId,
      reviewerId: review.reviewerId,
      reviewerName: review.reviewerName,
      revieweeId: review.revieweeId,
      revieweeName: review.revieweeName,
      rating: review.rating,
      comment: review.comment,
      createdAt: DateTime.now(),
    );
    
    _reviews.add(newReview);
    
    // Update user rating
    final userIndex = _users.indexWhere((user) => user.id == review.revieweeId);
    if (userIndex != -1) {
      final user = _users[userIndex];
      final newRating = ((user.rating * user.totalReviews) + review.rating) / (user.totalReviews + 1);
      
      _users[userIndex] = UserModel(
        id: user.id,
        email: user.email,
        name: user.name,
        userType: user.userType,
        photoUrl: user.photoUrl,
        phone: user.phone,
        bio: user.bio,
        skills: user.skills,
        location: user.location,
        rating: newRating,
        totalReviews: user.totalReviews + 1,
        completedTasks: user.completedTasks + 1,
        createdAt: user.createdAt,
        isVerified: user.isVerified,
        badges: user.badges,
      );
    }
  }

  Stream<List<Review>> getReviewsStream(String userId) {
    final controller = StreamController<List<Review>>();
    
    Timer.periodic(const Duration(seconds: 3), (timer) {
      final userReviews = _reviews
          .where((review) => review.revieweeId == userId)
          .toList();
      controller.add(userReviews);
    });
    
    return controller.stream;
  }

  // Initialize with sample data
  void initializeSampleData() {
    // Add sample users
    _users.addAll([
      UserModel(
        id: '1',
        email: 'client@example.com',
        name: 'John Doe',
        userType: 'client',
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
        bio: 'Looking for help with various tasks around the house',
      ),
      UserModel(
        id: '2',
        email: 'volunteer@example.com',
        name: 'Jane Smith',
        userType: 'volunteer',
        rating: 4.5,
        totalReviews: 12,
        completedTasks: 15,
        createdAt: DateTime.now().subtract(const Duration(days: 60)),
        bio: 'Experienced volunteer with skills in gardening and tech support',
        skills: ['Gardening', 'Computer Skills', 'Teaching'],
        badges: ['Top Volunteer', 'Quick Responder'],
      ),
      UserModel(
        id: '3',
        email: 'volunteer2@example.com',
        name: 'Bob Wilson',
        userType: 'volunteer',
        rating: 4.8,
        totalReviews: 8,
        completedTasks: 10,
        createdAt: DateTime.now().subtract(const Duration(days: 45)),
        bio: 'Professional handyman and tutor',
        skills: ['Carpentry', 'Plumbing', 'Tutoring'],
      ),
    ]);
    
    // Add sample requests
    _serviceRequests.addAll([
      ServiceRequest(
        id: '1',
        clientId: '1',
        clientName: 'John Doe',
        title: 'Help with gardening',
        description: 'Need help trimming hedges and weeding the garden. The garden is about 50 sqm.',
        category: 'Gardening',
        status: 'pending',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        requiredSkills: ['Gardening', 'Physical Work'],
        applicationsCount: 2,
      ),
      ServiceRequest(
        id: '2',
        clientId: '1',
        clientName: 'John Doe',
        title: 'Computer setup assistance',
        description: 'Help setting up a new computer and installing software for my home office.',
        category: 'Tech Support',
        status: 'active',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        requiredSkills: ['Computer Skills'],
        assignedVolunteerId: '2',
        assignedVolunteerName: 'Jane Smith',
        applicationsCount: 5,
      ),
      ServiceRequest(
        id: '3',
        clientId: '1',
        clientName: 'John Doe',
        title: 'Math tutoring for high school student',
        description: 'Need help with algebra and geometry for my son in 10th grade.',
        category: 'Tutoring',
        status: 'pending',
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        requiredSkills: ['Teaching', 'Math'],
        isUrgent: true,
        applicationsCount: 1,
      ),
    ]);
    
    // Add sample applications
    _applications.addAll([
      Application(
        id: '1',
        requestId: '1',
        volunteerId: '2',
        volunteerName: 'Jane Smith',
        volunteerPhoto: '',
        message: 'I have extensive gardening experience and would love to help! I have my own tools.',
        status: 'pending',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        volunteerRating: 4.5,
      ),
      Application(
        id: '2',
        requestId: '1',
        volunteerId: '3',
        volunteerName: 'Bob Wilson',
        volunteerPhoto: '',
        message: 'Professional landscaper with 5 years experience. Available this weekend.',
        status: 'pending',
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        volunteerRating: 4.8,
      ),
    ]);
    
    // Add sample reviews
    _reviews.addAll([
      Review(
        id: '1',
        requestId: '2',
        reviewerId: '1',
        reviewerName: 'John Doe',
        revieweeId: '2',
        revieweeName: 'Jane Smith',
        rating: 5.0,
        comment: 'Excellent work! Very knowledgeable and professional.',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        tags: ['Professional', 'Punctual', 'Helpful'],
      ),
    ]);
    
    // Initialize streams
    _requestsController.add(List.from(_serviceRequests));
    _applicationsController.add(List.from(_applications));
    _messagesController.add(List.from(_messages));
  }
}
