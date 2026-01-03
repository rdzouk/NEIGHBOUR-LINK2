import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../providers/auth_provider.dart';
import '../../providers/service_provider.dart';
import '../../services/database_service.dart';
import '../../models/application_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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

  @override
  Widget build(BuildContext context) {
    final serviceProvider = Provider.of<ServiceProvider>(context, listen: false);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundImage: application.volunteerPhoto.isNotEmpty
                      ? NetworkImage(application.volunteerPhoto)
                      : null,
                  child: application.volunteerPhoto.isEmpty
                      ? Text(application.volunteerName[0].toUpperCase())
                      : null,
                ),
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
                if (application.status == 'pending')
                  Icon(Icons.schedule, color: Colors.orange[700])
                else if (application.status == 'accepted')
                  Icon(Icons.check_circle, color: Colors.green[700])
                else
                  Icon(Icons.cancel, color: Colors.red[700]),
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
                        await serviceProvider.acceptApplication(
                          application.id,
                          requestId,
                          application.volunteerId,
                          application.volunteerName,
                        );
                        
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Application accepted!'),
                              backgroundColor: Colors.green,
                            ),
                          );
                          Navigator.pop(context);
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
          ],
        ),
      ),
    );
  }
}
