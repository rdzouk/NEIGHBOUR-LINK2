import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../providers/auth_provider.dart';
import '../../providers/service_provider.dart';
import '../../services/database_service.dart';
import '../../models/application_model.dart';
import '../chat/chat_screen.dart';

class ApplicationsScreen extends StatelessWidget {
  final String requestId;

  const ApplicationsScreen({super.key, required this.requestId});

  @override
  Widget build(BuildContext context) {
    final databaseService = DatabaseService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Applications'),
      ),
      body: StreamBuilder<List<Application>>(
        stream: databaseService.getApplicationsStream(requestId: requestId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text('No applications yet'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final application = snapshot.data![index];
              return ApplicationCard(
                application: application,
                requestId: requestId,
              );
            },
          );
        },
      ),
    );
  }
}

class ApplicationCard extends StatelessWidget {
  final Application application;
  final String requestId;

  const ApplicationCard({
    super.key,
    required this.application,
    required this.requestId,
  });

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'accepted':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.schedule;
      case 'accepted':
        return Icons.check_circle;
      case 'rejected':
        return Icons.cancel;
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final serviceProvider = Provider.of<ServiceProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // For local testing, create a default avatar if no photo
    Widget avatarWidget;
    if (application.volunteerPhoto.isNotEmpty && 
        application.volunteerPhoto != 'assets/images/placeholder.jpg') {
      avatarWidget = CircleAvatar(
        backgroundImage: NetworkImage(application.volunteerPhoto),
      );
    } else {
      avatarWidget = CircleAvatar(
        backgroundColor: Colors.blue[100],
        child: Text(
          application.volunteerName.isNotEmpty 
            ? application.volunteerName[0].toUpperCase()
            : 'V',
          style: TextStyle(
            color: Colors.blue[700],
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                avatarWidget,
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        application.volunteerName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      RatingBarIndicator(
                        rating: application.volunteerRating,
                        itemBuilder: (context, index) => const Icon(
                          Icons.star,
                          color: Colors.amber,
                        ),
                        itemCount: 5,
                        itemSize: 16.0,
                      ),
                    ],
                  ),
                ),
                // Status indicator
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(application.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _getStatusColor(application.status),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _getStatusIcon(application.status),
                        size: 14,
                        color: _getStatusColor(application.status),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        application.status.toUpperCase(),
                        style: TextStyle(
                          color: _getStatusColor(application.status),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              application.message,
              style: const TextStyle(fontSize: 14),
            ),
            if (application.status == 'pending') ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        serviceProvider.updateApplication(
                          application.id,
                          {'status': 'rejected'},
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                      ),
                      child: const Text('Reject'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        bool success = await serviceProvider.acceptApplication(
                          application.id,
                          requestId,
                          application.volunteerId,
                          application.volunteerName,
                        );
                        
                        if (context.mounted) {
                          if (success) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Application accepted!'),
                                backgroundColor: Colors.green,
                              ),
                            );
                            // Create a chat between client and volunteer
                            final databaseService = DatabaseService();
                            await databaseService.getOrCreateChat(
                              requestId,
                              authProvider.currentUser!.id,
                              application.volunteerId,
                            );
                            Navigator.pop(context);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  serviceProvider.errorMessage ?? 
                                  'Failed to accept application',
                                ),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                      ),
                      child: const Text('Accept'),
                    ),
                  ),
                ],
              ),
            ],
            
            // Show chat button if application is accepted
            if (application.status == 'accepted') ...[
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () async {
                  final databaseService = DatabaseService();
                  String chatId = await databaseService.getOrCreateChat(
                    requestId,
                    authProvider.currentUser!.id,
                    application.volunteerId,
                  );
                  if (context.mounted) {
                    // Navigate to chat screen
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatScreen(
                          chatId: chatId,
                          otherUserName: application.volunteerName,
                        ),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.chat),
                label: const Text('Message Volunteer'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  minimumSize: const Size(double.infinity, 40),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
