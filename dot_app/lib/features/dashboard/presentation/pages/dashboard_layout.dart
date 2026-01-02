import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/models/user_role.dart';
import '../../../auth/data/providers/auth_provider.dart';
import '../../data/providers/therapist_child_provider.dart';
import '../../data/providers/dashboard_navigation_provider.dart';
import '../widgets/dashboard_sidebar.dart';
import '../widgets/add_activity_dialog.dart';
import 'dashboard_home.dart';
import 'dashboard_child_activity.dart';
import 'dashboard_therapist.dart';
import 'dashboard_child.dart';
import 'dashboard_report.dart';
import 'dashboard_alerts.dart';
import 'dashboard_my_account.dart';
import 'dashboard_cognitive_skills.dart';

class DashboardLayout extends StatefulWidget {
  const DashboardLayout({super.key});

  @override
  State<DashboardLayout> createState() => _DashboardLayoutState();
}

class _DashboardLayoutState extends State<DashboardLayout> {
  @override
  void initState() {
    super.initState();
    // Reset navigation to first page (Dashboard/Home) when entering dashboard
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardNavigationProvider>().reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthProvider, DashboardNavigationProvider>(
      builder: (context, authProvider, navigationProvider, _) {
        final userRole = authProvider.userRole;
        final selectedIndex = navigationProvider.selectedIndex;

        if (userRole == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('DOT')),
            body: const Center(
              child: Text('Role not assigned. Please log in again.'),
            ),
          );
        }

        // Get pages based on role
        final pages = _getPagesByRole(userRole);

        return LayoutBuilder(
          builder: (context, constraints) {
            final isMobile = constraints.maxWidth < 1024;

            if (isMobile) {
              // Mobile layout with drawer and AppBar
              return Scaffold(
                backgroundColor: Colors.white,
                appBar: AppBar(
                  title: const Text('DOT'),
                  backgroundColor: Colors.white,
                  elevation: 1,
                  iconTheme: const IconThemeData(color: Colors.black),
                  actions: [
                    // Hospital logo in top right
                    Padding(
                      padding: const EdgeInsets.only(right: 16.0),
                      child: Image.asset(
                        'assets/images/Hosp.png',
                        height: 40,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),
                drawer: Drawer(
                  child: DashboardSidebar(
                    selectedIndex: selectedIndex,
                    onItemSelected: (index) {
                      navigationProvider.selectPage(index);
                      Navigator.pop(context); // Close drawer
                    },
                    userRole: userRole,
                    onSignOut: () {
                      Navigator.pop(context);
                      _handleSignOut(context, authProvider);
                    },
                  ),
                ),
                body: SafeArea(
                  child: Stack(
                    children: [
                      // Main content - scrollable
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: pages[selectedIndex],
                      ),
                      
                      // Floating action button with 3 dots in bottom right
                      Positioned(
                        bottom: 16,
                        right: 16,
                        child: GestureDetector(
                          onTap: () {
                            _showMobileRightPanelModal(context, userRole);
                          },
                          child: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFF1FC7E9),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 4,
                                    height: 4,
                                    margin: const EdgeInsets.only(bottom: 4),
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  Container(
                                    width: 4,
                                    height: 4,
                                    margin: const EdgeInsets.only(bottom: 4),
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  Container(
                                    width: 4,
                                    height: 4,
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            
            // Desktop layout - three column
            return Scaffold(
              backgroundColor: Colors.white,
              body: Row(
                children: [
                  // Left sidebar
                  DashboardSidebar(
                    selectedIndex: selectedIndex,
                    onItemSelected: (index) {
                      navigationProvider.selectPage(index);
                    },
                    userRole: userRole,
                    onSignOut: () => _handleSignOut(context, authProvider),
                  ),

                  // Main content
                  Expanded(
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: IndexedStack(
                          index: selectedIndex,
                          children: pages,
                        ),
                      ),
                    ),
                  ),

                  // Right column (hospital logo, date, quick actions, messages)
                  Container(
                    width: 300,
                    color: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Hospital Logo Section - Hide for child role
                          if (userRole != UserRole.children)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 24.0),
                              child: Image.asset(
                                'assets/images/Hosp.png',
                                height: 80,
                                fit: BoxFit.contain,
                              ),
                            ),

                          // Date section
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Date',
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black,
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.more_vert, size: 18),
                                      onPressed: () {},
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                _buildDateSection(),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Quick Actions
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Quick Action',
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black,
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.more_vert, size: 18),
                                      onPressed: () {},
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                if (userRole == UserRole.superAdmin) ...[
                                  // Add Therapist Button
                                  Container(
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Color(0xFF1FC7E9),
                                          Color(0xFF0A6BD8),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        onTap: () => _addTherapist(),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                                          child: Row(
                                            children: [
                                              const Icon(Icons.person_add, color: Colors.white, size: 20),
                                              const SizedBox(width: 8),
                                              const Text(
                                                'ADD THERAPIST',
                                                style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  // ADD CHILD Icon
                                  GestureDetector(
                                    onTap: () => _addChild(),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      children: [
                                        Icon(Icons.person_add, color: const Color(0xFF1FC7E9), size: 24),
                                        const SizedBox(width: 8),
                                        const Text(
                                          'ADD CHILD',
                                          style: TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.w600),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  // ADD ACTIVITY Icon
                                  GestureDetector(
                                    onTap: () => _addActivity(),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      children: [
                                        Icon(Icons.add_box, color: const Color(0xFF1FC7E9), size: 24),
                                        const SizedBox(width: 8),
                                        const Text(
                                          'ADD ACTIVITY',
                                          style: TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.w600),
                                        ),
                                      ],
                                    ),
                                  ),
                                ] else if (userRole == UserRole.therapist) ...[
                                  Container(
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Color(0xFF1FC7E9),
                                          Color(0xFF0A6BD8),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        onTap: () {},
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                                          child: Row(
                                            children: [
                                              const Icon(Icons.person_add, color: Colors.white, size: 20),
                                              const SizedBox(width: 8),
                                              const Text(
                                                'ADD CHILD',
                                                style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),

                          // Messages
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Message',
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.more_vert, size: 18),
                                    onPressed: () {},
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              _buildMessageItem(
                                'Dr. Alfredo Torres',
                                '1 Minute Ago',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  List<Widget> _getPagesByRole(UserRole role) {
    switch (role) {
      case UserRole.superAdmin:
        return const [
          DashboardHome(),
          DashboardChildActivity(showAddButton: true),
          DashboardTherapist(),
          DashboardChild(),
          DashboardReport(),
          DashboardAlerts(),
          DashboardMyAccount(),
        ];
      case UserRole.therapist:
        return const [
          DashboardHome(),
          DashboardChildActivity(showAddButton: true),
          DashboardChild(),
          DashboardReport(),
          DashboardAlerts(),
          DashboardMyAccount(),
        ];
      case UserRole.children:
        return const [
          DashboardHome(),
          DashboardChildActivity(showAddButton: false),
          DashboardReport(),
          DashboardAlerts(),
          DashboardCognitiveSkills(moduleName: 'Cognitive Development'),
          DashboardMyAccount(),
        ];
    }
  }

  Widget _buildMessageItem(String name, String time) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFF1FC7E9),
            child: Text(
              name[0],
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                Text(
                  time,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSection() {
    final now = DateTime.now();
    final year = now.year.toString();
    final month = _getMonthName(now.month);
    final day = now.day.toString();
    
    final nextDate = now.add(const Duration(days: 1));
    final nextYear = nextDate.year.toString();
    final nextMonth = _getMonthName(nextDate.month);
    final nextDay = nextDate.day.toString();

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Current date (left - highlighted)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF1FC7E9),
                Color(0xFF0A6BD8),
              ],
            ),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                year,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              ),
              Text(
                month,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              ),
              Text(
                day,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        // Next date (right - grey)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(4),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                nextYear,
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              Text(
                nextMonth,
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              Text(
                nextDay,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _getMonthName(int month) {
    const months = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'
    ];
    return months[month - 1];
  }

  void _handleSignOut(BuildContext context, AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Sign Out'),
          content: const Text('Are you sure you want to sign out?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                authProvider.logout();
              },
              child: const Text(
                'Sign Out',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  void _addTherapist() {
    final nameController = TextEditingController();
    final ageController = TextEditingController();
    final contactController = TextEditingController();
    final emailController = TextEditingController();
    final addressController = TextEditingController();
    final qualificationController = TextEditingController();
    final experienceController = TextEditingController();
    String selectedGender = 'Male';

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: const Color(0xFF2C3E50),
          child: Container(
            width: 500,
            padding: const EdgeInsets.all(32),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Add New Therapist',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Name
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFF1FC7E9)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextField(
                      controller: nameController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.person, color: Colors.white),
                        labelText: 'Name',
                        labelStyle: const TextStyle(color: Colors.grey),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Age and Gender row
                  Row(
                    children: [
                      Expanded(
                        flex: 1,
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFF1FC7E9)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: TextField(
                            controller: ageController,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.person, color: Colors.white),
                              labelText: 'Age',
                              labelStyle: const TextStyle(color: Colors.grey),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 1,
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFF1FC7E9)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: StatefulBuilder(
                              builder: (context, setState) {
                                return DropdownButtonFormField<String>(
                                  items: const [
                                    DropdownMenuItem(value: 'Male', child: Text('Male')),
                                    DropdownMenuItem(value: 'Female', child: Text('Female')),
                                    DropdownMenuItem(value: 'Other', child: Text('Other')),
                                  ],
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() {
                                        selectedGender = value;
                                      });
                                    }
                                  },
                                  initialValue: selectedGender,
                                  decoration: const InputDecoration(
                                    labelText: 'Gender',
                                    labelStyle: TextStyle(color: Colors.grey),
                                    border: InputBorder.none,
                                  ),
                                  dropdownColor: const Color(0xFF2C3E50),
                                  style: const TextStyle(color: Colors.white),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Contact No
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFF1FC7E9)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextField(
                      controller: contactController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.phone, color: Colors.white),
                        labelText: 'Contact No',
                        labelStyle: const TextStyle(color: Colors.grey),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Email
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFF1FC7E9)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextField(
                      controller: emailController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.email, color: Colors.white),
                        labelText: 'Email',
                        labelStyle: const TextStyle(color: Colors.grey),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Address
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFF1FC7E9)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextField(
                      controller: addressController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.location_on, color: Colors.white),
                        labelText: 'Address',
                        labelStyle: const TextStyle(color: Colors.grey),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Qualification
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFF1FC7E9)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextField(
                      controller: qualificationController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.school, color: Colors.white),
                        labelText: 'Qualification',
                        labelStyle: const TextStyle(color: Colors.grey),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Experience
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFF1FC7E9)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextField(
                      controller: experienceController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.work, color: Colors.white),
                        labelText: 'Experience',
                        labelStyle: const TextStyle(color: Colors.grey),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(color: Color(0xFF7B68EE), fontSize: 16),
                        ),
                      ),
                      const SizedBox(width: 24),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7B68EE),
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () {
                          // Store data before any navigation/disposal
                          final therapistData = {
                            'name': nameController.text,
                            'age': ageController.text,
                            'gender': selectedGender,
                            'contact': contactController.text,
                            'email': emailController.text,
                            'address': addressController.text,
                            'qualification': qualificationController.text,
                            'experience': experienceController.text,
                          };
                          final therapistName = nameController.text;
                          
                          // Dispose controllers
                          nameController.dispose();
                          ageController.dispose();
                          contactController.dispose();
                          emailController.dispose();
                          addressController.dispose();
                          qualificationController.dispose();
                          experienceController.dispose();
                          
                          // Close dialog
                          Navigator.of(context).pop();
                          
                          // Get the provider and add therapist after dialog closes
                          final provider = Provider.of<TherapistChildProvider>(context, listen: false);
                          provider.addTherapist(therapistData);
                          
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Therapist "$therapistName" added successfully'),
                                backgroundColor: Colors.green[600],
                                duration: const Duration(seconds: 2),
                              ),
                            );
                            
                            // Navigate to Therapist page to display the new therapist
                            context.read<DashboardNavigationProvider>().selectPage(2);
                          }
                        },
                        child: const Text(
                          'Add Therapist',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _addChild() {
    final nameController = TextEditingController();
    final ageController = TextEditingController();
    final conditionController = TextEditingController();
    final parentNameController = TextEditingController();
    final parentContactController = TextEditingController();
    String selectedGender = 'Male';

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: const Color(0xFF2C3E50),
          child: Container(
            width: 500,
            padding: const EdgeInsets.all(32),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Add New Child',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Child Name
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFF1FC7E9)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextField(
                      controller: nameController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.person, color: Colors.white),
                        labelText: 'Child Name',
                        labelStyle: const TextStyle(color: Colors.grey),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Age and Gender row
                  Row(
                    children: [
                      Expanded(
                        flex: 1,
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFF1FC7E9)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: TextField(
                            controller: ageController,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.person, color: Colors.white),
                              labelText: 'Age',
                              labelStyle: const TextStyle(color: Colors.grey),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 1,
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFF1FC7E9)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: StatefulBuilder(
                              builder: (context, setState) {
                                return DropdownButtonFormField<String>(
                                  items: const [
                                    DropdownMenuItem(value: 'Male', child: Text('Male')),
                                    DropdownMenuItem(value: 'Female', child: Text('Female')),
                                    DropdownMenuItem(value: 'Other', child: Text('Other')),
                                  ],
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() {
                                        selectedGender = value;
                                      });
                                    }
                                  },
                                  initialValue: selectedGender,
                                  decoration: const InputDecoration(
                                    labelText: 'Gender',
                                    labelStyle: TextStyle(color: Colors.grey),
                                    border: InputBorder.none,
                                  ),
                                  dropdownColor: const Color(0xFF2C3E50),
                                  style: const TextStyle(color: Colors.white),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Condition
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFF1FC7E9)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextField(
                      controller: conditionController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.medical_information, color: Colors.white),
                        labelText: 'Condition',
                        labelStyle: const TextStyle(color: Colors.grey),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Parent Name
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFF1FC7E9)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextField(
                      controller: parentNameController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.person, color: Colors.white),
                        labelText: 'Parent Name',
                        labelStyle: const TextStyle(color: Colors.grey),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Parent Contact
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFF1FC7E9)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextField(
                      controller: parentContactController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.phone, color: Colors.white),
                        labelText: 'Parent Contact',
                        labelStyle: const TextStyle(color: Colors.grey),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(color: Color(0xFF7B68EE), fontSize: 16),
                        ),
                      ),
                      const SizedBox(width: 24),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7B68EE),
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () {
                          // Store data before any navigation/disposal
                          final childData = {
                            'name': nameController.text,
                            'age': ageController.text,
                            'gender': selectedGender,
                            'condition': conditionController.text,
                            'parentName': parentNameController.text,
                            'parentContact': parentContactController.text,
                          };
                          final childName = nameController.text;
                          
                          // Dispose controllers
                          nameController.dispose();
                          ageController.dispose();
                          conditionController.dispose();
                          parentNameController.dispose();
                          parentContactController.dispose();
                          
                          // Close dialog
                          Navigator.of(context).pop();
                          
                          // Get the provider and add child after dialog closes
                          final provider = Provider.of<TherapistChildProvider>(context, listen: false);
                          provider.addChild(childData);
                          
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Child "$childName" added successfully'),
                                backgroundColor: Colors.green[600],
                                duration: const Duration(seconds: 2),
                              ),
                            );
                            
                            // Navigate to Child page to display the new child
                            context.read<DashboardNavigationProvider>().selectPage(3);
                          }
                        },
                        child: const Text(
                          'Add Child',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _addActivity() async {
    // Get current activities list from provider BEFORE showing dialog
    final provider = Provider.of<TherapistChildProvider>(context, listen: false);
    final currentActivities = provider.activities;

    // Show dialog and await result
    final newActivity = await AddActivityDialog.show(
      context: context,
      currentActivities: currentActivities,
    );

    // Dialog has fully closed - safe to update UI
    if (newActivity != null && mounted) {
      // Get fresh provider reference after dialog closes
      final freshProvider = Provider.of<TherapistChildProvider>(context, listen: false);
      final activityName = newActivity['name'] ?? 'Activity';
      
      // Add to provider
      freshProvider.addActivity(newActivity);
      
      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Activity "$activityName" added successfully'),
            backgroundColor: Colors.green[600],
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void _showMobileRightPanelModal(BuildContext context, UserRole userRole) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header with close button
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Quick Actions',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(Icons.close, size: 24),
                      ),
                    ],
                  ),
                ),
                
                // Date section
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Date',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildDateSection(),
                    ],
                  ),
                ),
                
                // Quick Actions section
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Actions',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (userRole == UserRole.superAdmin) ...[
                        SizedBox(
                          width: double.infinity,
                          child: Material(
                            color: const Color(0xFF1FC7E9),
                            borderRadius: BorderRadius.circular(8),
                            child: InkWell(
                              onTap: () {
                                Navigator.pop(context);
                                _addTherapist();
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                                child: Row(
                                  children: [
                                    const Icon(Icons.person_add, color: Colors.white, size: 20),
                                    const SizedBox(width: 12),
                                    const Expanded(
                                      child: Text(
                                        'Add Therapist',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            child: InkWell(
                              onTap: () {
                                Navigator.pop(context);
                                _addChild();
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                                child: Row(
                                  children: [
                                    const Icon(Icons.person_add, color: Color(0xFF1FC7E9), size: 20),
                                    const SizedBox(width: 12),
                                    const Text(
                                      'Add Child',
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            child: InkWell(
                              onTap: () {
                                Navigator.pop(context);
                                _addActivity();
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                                child: Row(
                                  children: [
                                    const Icon(Icons.add_box, color: Color(0xFF1FC7E9), size: 20),
                                    const SizedBox(width: 12),
                                    const Text(
                                      'Add Activity',
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ] else if (userRole == UserRole.therapist) ...[
                        SizedBox(
                          width: double.infinity,
                          child: Material(
                            color: const Color(0xFF1FC7E9),
                            borderRadius: BorderRadius.circular(8),
                            child: InkWell(
                              onTap: () {
                                Navigator.pop(context);
                                _addChild();
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                                child: Row(
                                  children: [
                                    const Icon(Icons.person_add, color: Colors.white, size: 20),
                                    const SizedBox(width: 12),
                                    const Expanded(
                                      child: Text(
                                        'Add Child',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                
                // Messages section
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Messages',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildMessageItem(
                      'Dr. Alfredo Torres',
                      '1 Min Ago',
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

