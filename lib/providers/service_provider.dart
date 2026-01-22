import 'package:flutter/foundation.dart';
import '../models/service_request_model.dart';
import '../models/application_model.dart';
import '../services/database_service.dart';

class ServiceProvider with ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  
  List<ServiceRequest> _allRequests = [];
  List<ServiceRequest> _myRequests = [];
  List<Application> _myApplications = [];
  
  bool _isLoading = false;
  String? _errorMessage;

  List<ServiceRequest> get allRequests => _allRequests;
  List<ServiceRequest> get myRequests => _myRequests;
  List<Application> get myApplications => _myApplications;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  ServiceProvider() {
    // Initialize sample data on first load
    _databaseService.initializeSampleData();
    _loadInitialData();
  }

  void _loadInitialData() {
    // Listen to requests stream
    _databaseService.getServiceRequestsStream().listen(
      (requests) {
        _allRequests = requests;
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = 'Failed to load requests';
        notifyListeners();
      },
    );

    // Listen to applications stream
    _databaseService.getApplicationsStream().listen(
      (applications) {
        _myApplications = applications;
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = 'Failed to load applications';
        notifyListeners();
      },
    );
  }

  // Get available requests for volunteers
  void loadAvailableRequests() {
    _databaseService.getServiceRequestsStream(status: 'pending').listen(
      (requests) {
        _allRequests = requests;
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = 'Failed to load requests';
        notifyListeners();
      },
    );
  }

  // Get user's own requests (for clients)
  void loadMyRequests(String userId) {
    _databaseService.getServiceRequestsStream(clientId: userId).listen(
      (requests) {
        _myRequests = requests;
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = 'Failed to load your requests';
        notifyListeners();
      },
    );
  }

  // Get user's applications (for volunteers)
  void loadMyApplications(String volunteerId) {
    _databaseService.getApplicationsStream(volunteerId: volunteerId).listen(
      (applications) {
        _myApplications = applications;
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = 'Failed to load your applications';
        notifyListeners();
      },
    );
  }

  Future<void> updateApplication(String id, Map<String, dynamic> data) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _databaseService.updateApplication(id, data);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to update application';
      notifyListeners();
    }
  }

  Future<bool> createRequest(ServiceRequest request) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _databaseService.createServiceRequest(request);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to create request';
      notifyListeners();
      return false;
    }
  }

  Future<bool> applyToRequest(Application application) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _databaseService.createApplication(application);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to apply';
      notifyListeners();
      return false;
    }
  }

  Future<bool> acceptApplication(
    String applicationId,
    String requestId,
    String volunteerId,
    String volunteerName,
  ) async {
    try {
      _isLoading = true;
      notifyListeners();

      // Update application status
      await _databaseService.updateApplication(applicationId, {
        'status': 'accepted',
      });

      // Update request with assigned volunteer
      await _databaseService.updateServiceRequest(requestId, {
        'status': 'active',
        'assignedVolunteerId': volunteerId,
        'assignedVolunteerName': volunteerName,
      });

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to accept application';
      notifyListeners();
      return false;
    }
  }

  Future<bool> completeRequest(String requestId) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _databaseService.updateServiceRequest(requestId, {
        'status': 'completed',
      });

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to complete request';
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}