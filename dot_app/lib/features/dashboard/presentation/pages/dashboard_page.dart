import 'package:flutter/material.dart';
import 'package:dot_app/features/dashboard/presentation/widgets/dashboard_sidebar.dart';
import 'package:dot_app/features/dashboard/presentation/pages/dashboard_home.dart';
import 'package:dot_app/features/dashboard/presentation/pages/dashboard_activity.dart';
import 'package:dot_app/features/dashboard/presentation/pages/dashboard_therapist.dart';
import 'package:dot_app/features/dashboard/presentation/pages/dashboard_child.dart';
import 'package:dot_app/features/dashboard/presentation/pages/dashboard_report.dart';
import 'package:dot_app/features/dashboard/presentation/pages/dashboard_alerts.dart';
import 'package:dot_app/features/dashboard/presentation/pages/dashboard_settings.dart';
import 'package:dot_app/features/dashboard/presentation/pages/dashboard_my_account.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({Key? key}) : super(key: key);

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    DashboardHome(),
    DashboardActivity(),
    DashboardTherapist(),
    DashboardChild(),
    DashboardReport(),
    DashboardAlerts(),
    DashboardSettings(),
    DashboardMyAccount(),
  ];

  void _onItemSelected(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(
        children: [
          // Left sidebar
          DashboardSidebar(
            selectedIndex: _selectedIndex,
            onItemSelected: _onItemSelected,
          ),

          // Main content
          Expanded(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: IndexedStack(
                  index: _selectedIndex,
                  children: _pages,
                ),
              ),
            ),
          ),

          // Right column (date, quick actions, messages)
          Container(
            width: 320,
            color: Colors.transparent,
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Date cards
                Card(
                  color: const Color(0xFF15202B),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Quick Actions', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white)),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0A6BD8), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                          onPressed: () {},
                          icon: const Icon(Icons.add, color: Colors.white),
                          label: const Text('Add Therapist', style: TextStyle(color: Colors.white)),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                          onPressed: () {},
                          icon: const Icon(Icons.person_add, color: Color(0xFF0A6BD8)),
                          label: const Text('Add Child', style: TextStyle(color: Colors.black)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(color: const Color(0xFF15202B), borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Messages', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white)),
                        const SizedBox(height: 12),
                        const Text('No new messages', style: TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
