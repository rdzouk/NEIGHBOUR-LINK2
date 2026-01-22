import '../models/user_model.dart';

class AuthService {
  // In-memory user storage
  UserModel? _currentUser;
  final List<UserModel> _registeredUsers = [];

  UserModel? get currentUser => _currentUser;

  // Sign up with email and password
  Future<UserModel?> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String userType,
  }) async {
    try {
      // Simulate API delay
      await Future.delayed(const Duration(seconds: 1));

      // Check if user already exists
      if (_registeredUsers.any((user) => user.email == email)) {
        throw Exception('Email already registered');
      }

      // Create new user
      final newUser = UserModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        email: email,
        name: name,
        userType: userType,
        createdAt: DateTime.now(),
      );

      _registeredUsers.add(newUser);
      _currentUser = newUser;
      
      return newUser;
    } catch (e) {
      print('Sign up error: $e');
      rethrow;
    }
  }

  // Sign in with email and password
  Future<UserModel?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      // Simulate API delay
      await Future.delayed(const Duration(seconds: 1));

      // For demo purposes, accept any password
      // Find user by email
      UserModel? user = _registeredUsers.firstWhere(
        (user) => user.email == email,
        orElse: () => _createDemoUser(email),
      );

      _currentUser = user;
      return user;
    } catch (e) {
      print('Sign in error: $e');
      throw Exception('Invalid credentials');
    }
  }

  // Create a demo user if not found (for testing)
  UserModel _createDemoUser(String email) {
    final newUser = UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      email: email,
      name: email.split('@').first,
      userType: email.contains('volunteer') ? 'volunteer' : 'client',
      createdAt: DateTime.now(),
    );
    
    _registeredUsers.add(newUser);
    return newUser;
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      _currentUser = null;
    } catch (e) {
      print('Sign out error: $e');
      rethrow;
    }
  }

  // Get current user data
  Future<UserModel?> getCurrentUserData() async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      return _currentUser;
    } catch (e) {
      print('Get user data error: $e');
      return null;
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      // Simulate password reset process
      await Future.delayed(const Duration(seconds: 1));
      print('Password reset email sent to $email');
    } catch (e) {
      print('Reset password error: $e');
      rethrow;
    }
  }
}

