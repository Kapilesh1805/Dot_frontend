import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dot_app/core/themes/app_theme.dart';
import '../../data/providers/therapist_child_provider.dart';

class DashboardTherapist extends StatefulWidget {
  const DashboardTherapist({super.key});

  @override
  State<DashboardTherapist> createState() => _DashboardTherapistState();
}

class _DashboardTherapistState extends State<DashboardTherapist> {
  List<dynamic> _therapists = [];
  bool _loading = true;

  // Controllers for form
  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _contactController;
  late TextEditingController _emailController;
  late TextEditingController _addressController;
  late TextEditingController _qualificationController;
  late TextEditingController _experienceController;
  String _selectedGender = 'Male';

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _ageController = TextEditingController();
    _contactController = TextEditingController();
    _emailController = TextEditingController();
    _addressController = TextEditingController();
    _qualificationController = TextEditingController();
    _experienceController = TextEditingController();
    _loadTherapists();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _contactController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _qualificationController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  Future<void> _loadTherapists() async {
    // ========================================
    // 🔧 BACKEND CONNECTIVITY - THERAPIST LIST
    // ========================================
    // Endpoint: GET /therapists/list
    // Service Method: TherapistService.fetchTherapists()
    // Expected Response: List<Therapist>
    // Response Format: [
    //   {
    //     id: string,
    //     name: string,
    //     age: number,
    //     gender: string,
    //     contactNo: string,
    //     email: string,
    //     address: string,
    //     qualification: string,
    //     experience: string
    //   }
    // ]
    // On Error: Shows empty state
    // ========================================
    
    setState(() => _loading = true);
    try {
      // Simulate data for now
      await Future.delayed(const Duration(milliseconds: 500));
      setState(() {
        _therapists = [];
        _loading = false;
      });
    } catch (e) {
      debugPrint('Error loading therapists: $e');
      setState(() {
        _therapists = [];
        _loading = false;
      });
    }
  }

  void _showAddTherapistDialog({int? index}) {
    final isEditing = index != null;
    
    if (isEditing) {
      final therapist = _therapists[index];
      _nameController.text = therapist['name'] ?? '';
      _ageController.text = therapist['age']?.toString() ?? '';
      _contactController.text = therapist['contactNo'] ?? '';
      _emailController.text = therapist['email'] ?? '';
      _addressController.text = therapist['address'] ?? '';
      _qualificationController.text = therapist['qualification'] ?? '';
      _experienceController.text = therapist['experience'] ?? '';
      _selectedGender = therapist['gender'] ?? 'Male';
    } else {
      _nameController.clear();
      _ageController.clear();
      _contactController.clear();
      _emailController.clear();
      _addressController.clear();
      _qualificationController.clear();
      _experienceController.clear();
      _selectedGender = 'Male';
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? 'Edit Therapist' : 'Add New Therapist'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Name Field
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Name',
                  hintText: 'e.g., Dr. John Smith',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Age and Gender Row
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ageController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Age',
                        hintText: 'e.g., 35',
                        prefixIcon: const Icon(Icons.cake),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedGender,
                      decoration: InputDecoration(
                        labelText: 'Gender',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Male', child: Text('Male')),
                        DropdownMenuItem(value: 'Female', child: Text('Female')),
                        DropdownMenuItem(value: 'Other', child: Text('Other')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedGender = value);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Contact Number
              TextField(
                controller: _contactController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Contact No',
                  hintText: 'e.g., +1-555-0101',
                  prefixIcon: const Icon(Icons.phone),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Email
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Email',
                  hintText: 'e.g., john@example.com',
                  prefixIcon: const Icon(Icons.email),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Address
              TextField(
                controller: _addressController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Address',
                  hintText: 'e.g., 123 Medical St, Health City',
                  prefixIcon: const Icon(Icons.location_on),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Qualification
              TextField(
                controller: _qualificationController,
                decoration: InputDecoration(
                  labelText: 'Qualification',
                  hintText: 'e.g., M.S. Speech Language Pathology',
                  prefixIcon: const Icon(Icons.school),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Experience
              TextField(
                controller: _experienceController,
                decoration: InputDecoration(
                  labelText: 'Experience',
                  hintText: 'e.g., 8 years',
                  prefixIcon: const Icon(Icons.work),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_nameController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter therapist name')),
                );
                return;
              }

              if (isEditing) {
                // Backend call: PUT /therapists/{id}
                // Expected request: {
                //   "name": "Dr. John Smith",
                //   "age": 35,
                //   "gender": "Male",
                //   "contactNo": "+1-555-0101",
                //   "email": "john@example.com",
                //   "address": "123 Medical St",
                //   "qualification": "M.S. Speech Language Pathology",
                //   "experience": "8 years"
                // }

                setState(() {
                  _therapists[index]['name'] = _nameController.text;
                  _therapists[index]['age'] = int.tryParse(_ageController.text) ?? 0;
                  _therapists[index]['gender'] = _selectedGender;
                  _therapists[index]['contactNo'] = _contactController.text;
                  _therapists[index]['email'] = _emailController.text;
                  _therapists[index]['address'] = _addressController.text;
                  _therapists[index]['qualification'] = _qualificationController.text;
                  _therapists[index]['experience'] = _experienceController.text;
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Therapist "${_nameController.text}" updated successfully',
                    ),
                  ),
                );
              } else {
                // Backend call: POST /therapists/create
                // Expected request: {
                //   "name": "Dr. John Smith",
                //   "age": 35,
                //   "gender": "Male",
                //   "contactNo": "+1-555-0101",
                //   "email": "john@example.com",
                //   "address": "123 Medical St",
                //   "qualification": "M.S. Speech Language Pathology",
                //   "experience": "8 years"
                // }

                final newTherapist = <String, dynamic>{
                  'id': 'therapist_${Provider.of<TherapistChildProvider>(context, listen: false).therapists.length + 1}',
                  'name': _nameController.text,
                  'age': int.tryParse(_ageController.text) ?? 0,
                  'gender': _selectedGender,
                  'contactNo': _contactController.text,
                  'email': _emailController.text,
                  'address': _addressController.text,
                  'qualification': _qualificationController.text,
                  'experience': _experienceController.text,
                };

                // Add to provider instead of local state
                Provider.of<TherapistChildProvider>(context, listen: false)
                    .addTherapist(newTherapist);
                
                // Also update local state for consistency
                setState(() {
                  _therapists.add(newTherapist);
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Therapist "${_nameController.text}" added successfully',
                    ),
                  ),
                );
              }
              Navigator.pop(context);
            },
            child: Text(isEditing ? 'Update' : 'Add Therapist'),
          ),
        ],
      ),
    );
  }

  // Activities/Games section removed - use dedicated Activity page from sidebar
  // All activity management is now centralized in the Activity page for better UX

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Consumer<TherapistChildProvider>(
      builder: (context, provider, _) {
        final therapists = provider.therapists;
        
        return SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 12 : 16,
              vertical: 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with Add Button
            isMobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Therapists',
                        style: Theme.of(context)
                            .textTheme
                            .displaySmall
                            ?.copyWith(color: AppTheme.textPrimaryColor),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _showAddTherapistDialog,
                          icon: const Icon(Icons.add),
                          label: const Text('Add Therapist'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3B82F6),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Therapists',
                        style: Theme.of(context)
                            .textTheme
                            .displaySmall
                            ?.copyWith(color: AppTheme.textPrimaryColor),
                      ),
                      ElevatedButton.icon(
                        onPressed: _showAddTherapistDialog,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Therapist'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3B82F6),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
            const SizedBox(height: 24),

            // Therapists List
            if (_loading)
              const Center(child: CircularProgressIndicator())
                else if (therapists.isEmpty)
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.person_outline,
                      size: 64,
                      color: Colors.grey[300],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No therapists yet',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Click "Add Therapist" to create one',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[400],
                      ),
                    ),
                  ],
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: therapists.length,
                itemBuilder: (context, index) {
                  final therapist = therapists[index];
                  return GestureDetector(
                    onTap: () => _showAddTherapistDialog(index: index),
                    child: Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      elevation: 2,
                      color: const Color(0xFF3B82F6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          // Avatar Circle
                          Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFF3B82F6),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF3B82F6).withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                (therapist['name'] ?? '?')[0].toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          // Details Column
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                // Name (visible first)
                                Text(
                                  therapist['name'] ?? 'N/A',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                // Qualification (visible second)
                                Text(
                                  therapist['qualification'] ?? 'N/A',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white70,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                // Info Row 1: Age, Gender
                                Row(
                                  children: [
                                    // Age
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Icon(Icons.cake, size: 14, color: Colors.white70),
                                          const SizedBox(width: 4),
                                          Text(
                                            therapist['age']?.toString() ?? 'N/A',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.white,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Gender
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Icon(Icons.wc, size: 14, color: Colors.white70),
                                          const SizedBox(width: 4),
                                          Text(
                                            therapist['gender'] ?? 'N/A',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.white,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                // Info Row 2: Contact, Email
                                Row(
                                  children: [
                                    // Contact
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Icon(Icons.phone, size: 14, color: Colors.white70),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              therapist['contactNo'] ?? 'N/A',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: Colors.white,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Email (truncated)
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Icon(Icons.email, size: 14, color: Colors.white70),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              therapist['email'] ?? 'N/A',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 10,
                                                color: Colors.white,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Edit Button
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.white, size: 20),
                            onPressed: () => _showAddTherapistDialog(index: index),
                            tooltip: 'Edit therapist',
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
              ],
            ),
          )
        );
        },
      );
  }
}


