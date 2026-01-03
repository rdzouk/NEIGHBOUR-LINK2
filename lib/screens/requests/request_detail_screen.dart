import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/service_provider.dart';
import '../../models/service_request_model.dart';
import '../../models/application_model.dart';
import '../../models/user_model.dart';
import '../../services/database_service.dart';
import '../applications/applications_screen.dart';
import '../chat/chat_screen.dart';

class RequestDetailScreen extends StatelessWidget {
  final String requestId;

  const RequestDetailScreen({super.key, required this.requestId});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final databaseService = DatabaseService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Request Details'),
      ),
      body: StreamBuilder<ServiceRequest>(
        stream: databaseService.getServiceRequestStream(requestId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData) {
            return const Center(child: Text('Request not found'));
          }

          final request = snapshot.data!;
          final isOwner = request.clientId == authProvider.currentUser?.id;
          final isVolunteer = authProvider.currentUser?.userType == 'volunteer';

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header with status
                Container(
                  color: _getStatusColor(request.status).withOpacity(0.1),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              request.title,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          if (request.isUrgent)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'URGENT',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(request.status),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          request.status.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Details
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Posted by
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.blue[100],
                            child: Text(
                              request.clientName[0].toUpperCase(),
                              style: TextStyle(
                                color: Colors.blue[700],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Posted by',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                request.clientName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Description
                      const Text(
                        'Description',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        request.description,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Category
                      _buildInfoSection(
                        'Category',
                        request.category,
                        Icons.category_outlined,
                      ),
                      const SizedBox(height: 16),

                      // Date
                      _buildInfoSection(
                        'Posted',
                        DateFormat('MMMM dd, yyyy').format(request.createdAt),
                        Icons.calendar_today_outlined,
                      ),
                      
                      if (request.scheduledDate != null) ...[
                        const SizedBox(height: 16),
                        _buildInfoSection(
                          'Scheduled For',
                          DateFormat('MMMM dd, yyyy').format(request.scheduledDate!),
                          Icons.event_outlined,
                        ),
                      ],

                      // Required Skills
                      if (request.requiredSkills.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        const Text(
                          'Required Skills',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: request.requiredSkills.map((skill) {
                            return Chip(
                              label: Text(skill),
                              backgroundColor: Colors.green[50],
                              labelStyle: TextStyle(
                                color: Colors.green[700],
                              ),
                            );
                          }).toList(),
                        ),
                      ],

                      // Assigned Volunteer
                      if (request.assignedVolunteerId != null) ...[
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.blue[50],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.person, color: Colors.blue[700]),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Assigned To',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    Text(
                                      request.assignedVolunteerName ?? 'Unknown',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (!isVolunteer)
                                IconButton(
                                  icon: const Icon(Icons.chat),
                                  onPressed: () async {
                                    String chatId = await databaseService.getOrCreateChat(
                                      requestId,
                                      authProvider.currentUser!.id,
                                      request.assignedVolunteerId!,
                                    );
                                    if (context.mounted) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => ChatScreen(
                                            chatId: chatId,
                                            otherUserName: request.assignedVolunteerName!,
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 24),

                      // Action buttons
                      if (isOwner && request.status == 'pending') ...[
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ApplicationsScreen(
                                  requestId: requestId,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.people),
                          label: Text(
                            'View Applications (${request.applicationsCount})',
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ],

                      if (isOwner && request.status == 'active') ...[
                        ElevatedButton.icon(
                          onPressed: () {
                            _showCompleteDialog(context, requestId);
                          },
                          icon: const Icon(Icons.check_circle),
                          label: const Text('Mark as Completed'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ],

                      if (isVolunteer && request.status == 'pending') ...[
                        StreamBuilder<List<Application>>(
                          stream: databaseService.getApplicationsStream(
                            requestId: requestId,
                            volunteerId: authProvider.currentUser!.id,
                          ),
                          builder: (context, appSnapshot) {
                            bool hasApplied = appSnapshot.hasData &&
                                appSnapshot.data!.isNotEmpty;

                            return ElevatedButton.icon(
                              onPressed: hasApplied
                                  ? null
                                  : () => _showApplyDialog(context, request),
                              icon: Icon(
                                hasApplied ? Icons.check : Icons.volunteer_activism,
                              ),
                              label: Text(
                                hasApplied ? 'Application Submitted' : 'Apply to Help',
                              ),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoSection(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'active':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showApplyDialog(BuildContext context, ServiceRequest request) {
    final messageController = TextEditingController();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final serviceProvider = Provider.of<ServiceProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Apply to Help'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Tell the requester why you\'re a great fit for this task:'),
            const SizedBox(height: 16),
            TextField(
              controller: messageController,
              decoration: const InputDecoration(
                hintText: 'Your message...',
                border: OutlineInputBorder(),
              ),
              maxLines: 4,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final user = authProvider.currentUser!;
              final application = Application(
                id: '',
                requestId: request.id,
                volunteerId: user.id,
                volunteerName: user.name,
                volunteerPhoto: user.photoUrl ?? '',
                message: messageController.text.trim(),
                createdAt: DateTime.now(),
                volunteerRating: user.rating,
              );

              bool success = await serviceProvider.applyToRequest(application);
              
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Application submitted!'
                          : 'Failed to submit application',
                    ),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  void _showCompleteDialog(BuildContext context, String requestId) {
    final serviceProvider = Provider.of<ServiceProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Complete Request'),
        content: const Text(
          'Mark this request as completed? You\'ll be able to rate the volunteer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              bool success = await serviceProvider.completeRequest(requestId);
              
              if (context.mounted) {
                Navigator.pop(context);
                if (success) {
                  // Show rating dialog
                  _showRatingDialog(context);
                }
              }
            },
            child: const Text('Complete'),
          ),
        ],
      ),
    );
  }

  void _showRatingDialog(BuildContext context) {
    // Rating dialog implementation
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Request completed successfully!'),
        backgroundColor: Colors.green,
      ),
    );
  }
}