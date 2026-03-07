import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dot_app/features/dashboard/data/providers/therapist_child_provider.dart';

class DashboardHome extends StatefulWidget {
  final String therapistId;

  const DashboardHome({super.key, required this.therapistId});

  @override
  State<DashboardHome> createState() => _DashboardHomeState();
}

class _DashboardHomeState extends State<DashboardHome> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final provider = Provider.of<TherapistChildProvider>(context, listen: false);
    await provider.fetchTherapistName(widget.therapistId);
    await provider.loadActivitiesByTherapist(widget.therapistId);
    await provider.loadMissingActivities(widget.therapistId);
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TherapistChildProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Welcome Therapist ${provider.therapistName ?? ''}'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Activities List',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
              ),
            ),
            _buildActivitiesList(provider.activities),
          ],
        ),
      ),
    );
  }

  Widget _buildActivitiesList(List<Map<String, dynamic>> activities) {
    if (activities.isEmpty) {
      return const Center(
        child: Text(
          'No activities created yet.',
          style: TextStyle(color: Colors.black, fontSize: 16),
        ),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: activities.length,
      itemBuilder: (context, index) {
        final activity = activities[index];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Text(
            activity['activityName'] ?? 'Unnamed Activity',
            style: const TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.w500),
          ),
        );
      },
    );
  }
}