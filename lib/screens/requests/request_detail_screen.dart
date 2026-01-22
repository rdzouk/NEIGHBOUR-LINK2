import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/service_request_model.dart';
import '../../models/review_model.dart'; // ADD THIS IMPORT
import '../../services/database_service.dart';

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
      body: StreamBuilder<ServiceRequest?>(
        stream: databaseService.getServiceRequestStream(requestId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.id.isEmpty) {
            return const Center(child: Text('Request not found'));
          }

          final request = snapshot.data!;
          final isOwner = request.clientId == authProvider.currentUser?.id;
          final isVolunteer = authProvider.currentUser?.userType == 'volunteer';

          return const SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ... (rest of your existing UI code remains the same until _showRatingDialog)
              ],
            ),
          );
        },
      ),
    );
  }

  // ... (rest of your existing methods remain the same until _showRatingDialog)

  void _showRatingDialog(BuildContext context, ServiceRequest request) {
    // ADD request parameter
    double rating = 0.0;
    final reviewController = TextEditingController();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final databaseService = DatabaseService();

    // Get volunteer details from the request
    final volunteerId = request.assignedVolunteerId;
    final volunteerName = request.assignedVolunteerName;

    if (volunteerId == null || volunteerName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cannot rate: No volunteer assigned'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Rate Volunteer'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('How was your experience?'),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return IconButton(
                        icon: Icon(
                          index < rating.floor()
                              ? Icons.star
                              : Icons.star_border,
                          color: Colors.amber,
                          size: 40,
                        ),
                        onPressed: () {
                          setState(() {
                            rating = (index + 1).toDouble();
                          });
                        },
                      );
                    }),
                  ),
                  Text(
                    rating > 0
                        ? '$rating ${rating == 1 ? 'star' : 'stars'}'
                        : '',
                    style: TextStyle(
                      color: Colors.amber[700],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: reviewController,
                    decoration: const InputDecoration(
                      hintText: 'Write a review (optional)',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Skip'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (rating > 0) {
                    // Create review
                    final review = Review(
                      id: '',
                      requestId: requestId,
                      reviewerId: authProvider.currentUser!.id,
                      reviewerName: authProvider.currentUser!.name,
                      revieweeId: volunteerId, // Fixed: Use actual volunteer ID
                      revieweeName:
                          volunteerName, // Fixed: Use actual volunteer name
                      rating: rating,
                      comment: reviewController.text.trim(),
                      createdAt: DateTime.now(),
                    );

                    await databaseService.createReview(review);

                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Thank you for your review!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please select a rating'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                child: const Text('Submit Review'),
              ),
            ],
          );
        },
      ),
    );
  }
}