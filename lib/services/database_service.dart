import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/service_request_model.dart';
import '../models/application_model.dart';
import '../models/message_model.dart';
import '../models/review_model.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ===== USER OPERATIONS =====
  
  Future<void> updateUser(String userId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('users').doc(userId).update(data);
    } catch (e) {
      print('Update user error: $e');
      rethrow;
    }
  }

  Stream<UserModel> getUserStream(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .snapshots()
        .map((doc) => UserModel.fromFirestore(doc));
  }

  Future<UserModel?> getUserById(String userId) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Get user error: $e');
      return null;
    }
  }

  // ===== SERVICE REQUEST OPERATIONS =====
  
  Future<String> createServiceRequest(ServiceRequest request) async {
    try {
      DocumentReference doc = await _firestore
          .collection('service_requests')
          .add(request.toMap());
      return doc.id;
    } catch (e) {
      print('Create request error: $e');
      rethrow;
    }
  }

  Stream<List<ServiceRequest>> getServiceRequestsStream({String? status, String? clientId}) {
    Query query = _firestore.collection('service_requests');
    
    if (status != null) {
      query = query.where('status', isEqualTo: status);
    }
    
    if (clientId != null) {
      query = query.where('clientId', isEqualTo: clientId);
    }
    
    return query
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ServiceRequest.fromFirestore(doc))
            .toList());
  }

  Stream<ServiceRequest> getServiceRequestStream(String requestId) {
    return _firestore
        .collection('service_requests')
        .doc(requestId)
        .snapshots()
        .map((doc) => ServiceRequest.fromFirestore(doc));
  }

  Future<void> updateServiceRequest(String requestId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('service_requests').doc(requestId).update(data);
    } catch (e) {
      print('Update request error: $e');
      rethrow;
    }
  }

  Future<void> deleteServiceRequest(String requestId) async {
    try {
      await _firestore.collection('service_requests').doc(requestId).delete();
    } catch (e) {
      print('Delete request error: $e');
      rethrow;
    }
  }

  // ===== APPLICATION OPERATIONS =====
  
  Future<String> createApplication(Application application) async {
    try {
      DocumentReference doc = await _firestore
          .collection('applications')
          .add(application.toMap());
      
      // Increment applications count
      await _firestore.collection('service_requests')
          .doc(application.requestId)
          .update({
        'applicationsCount': FieldValue.increment(1),
      });
      
      return doc.id;
    } catch (e) {
      print('Create application error: $e');
      rethrow;
    }
  }

  Stream<List<Application>> getApplicationsStream({String? requestId, String? volunteerId}) {
    Query query = _firestore.collection('applications');
    
    if (requestId != null) {
      query = query.where('requestId', isEqualTo: requestId);
    }
    
    if (volunteerId != null) {
      query = query.where('volunteerId', isEqualTo: volunteerId);
    }
    
    return query
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Application.fromFirestore(doc))
            .toList());
  }

  Future<void> updateApplication(String applicationId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('applications').doc(applicationId).update(data);
    } catch (e) {
      print('Update application error: $e');
      rethrow;
    }
  }

  // ===== CHAT OPERATIONS =====
  
  Future<String> getOrCreateChat(String requestId, String userId1, String userId2) async {
    try {
      String chatId = _generateChatId(requestId, userId1, userId2);
      
      DocumentSnapshot chatDoc = await _firestore.collection('chats').doc(chatId).get();
      
      if (!chatDoc.exists) {
        await _firestore.collection('chats').doc(chatId).set({
          'requestId': requestId,
          'participants': [userId1, userId2],
          'createdAt': FieldValue.serverTimestamp(),
          'lastMessage': '',
          'lastMessageTime': FieldValue.serverTimestamp(),
        });
      }
      
      return chatId;
    } catch (e) {
      print('Get or create chat error: $e');
      rethrow;
    }
  }

  String _generateChatId(String requestId, String userId1, String userId2) {
    List<String> ids = [userId1, userId2]..sort();
    return '${requestId}_${ids[0]}_${ids[1]}';
  }

  Future<void> sendMessage(Message message) async {
    try {
      await _firestore.collection('messages').add(message.toMap());
      
      // Update chat last message
      await _firestore.collection('chats').doc(message.chatId).update({
        'lastMessage': message.text,
        'lastMessageTime': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Send message error: $e');
      rethrow;
    }
  }

  Stream<List<Message>> getMessagesStream(String chatId) {
    return _firestore
        .collection('messages')
        .where('chatId', isEqualTo: chatId)
        .orderBy('timestamp', descending: true)
        .limit(100)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Message.fromFirestore(doc))
            .toList());
  }

  Stream<List<Map<String, dynamic>>> getUserChatsStream(String userId) {
    return _firestore
        .collection('chats')
        .where('participants', arrayContains: userId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => {
                  'id': doc.id,
                  ...doc.data() as Map<String, dynamic>,
                })
            .toList());
  }

  // ===== REVIEW OPERATIONS =====
  
  Future<void> createReview(Review review) async {
    try {
      await _firestore.collection('reviews').add(review.toMap());
      
      // Update user rating
      DocumentSnapshot userDoc = await _firestore.collection('users')
          .doc(review.revieweeId)
          .get();
      
      if (userDoc.exists) {
        Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;
        double currentRating = (userData['rating'] ?? 0.0).toDouble();
        int totalReviews = (userData['totalReviews'] ?? 0);
        
        double newRating = ((currentRating * totalReviews) + review.rating) / (totalReviews + 1);
        
        await _firestore.collection('users').doc(review.revieweeId).update({
          'rating': newRating,
          'totalReviews': totalReviews + 1,
        });
      }
    } catch (e) {
      print('Create review error: $e');
      rethrow;
    }
  }

  Stream<List<Review>> getReviewsStream(String userId) {
    return _firestore
        .collection('reviews')
        .where('revieweeId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Review.fromFirestore(doc))
            .toList());
  }
}