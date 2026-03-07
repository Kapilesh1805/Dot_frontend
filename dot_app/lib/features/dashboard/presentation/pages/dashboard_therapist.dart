import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dot_app/core/themes/app_theme.dart';
import 'package:dot_app/features/auth/data/providers/auth_provider.dart';
import 'package:dot_app/features/dashboard/data/services/therapist_service.dart';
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
  late TextEditingController _passwordController;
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
    _passwordController = TextEditingController();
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
    _passwordController.dispose();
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
      final provider = Provider.of<TherapistChildProvider>(context, listen: false);
      await provider.loadTherapistsFromServer();
      setState(() {
        _therapists = provider.therapists;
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

    // Keep a reference accessible to the dialog closures
    final Map<String, dynamic> therapist = isEditing ? _therapists[index] : <String, dynamic>{};

    if (isEditing) {

      // Helper to safely convert dynamic values to String for controllers
      String toStringSafe(dynamic v) {
        if (v == null) return '';
        if (v is String) return v;
        if (v is num || v is bool) return v.toString();
        if (v is Map) return v['value']?.toString() ?? v.toString();
        return v.toString();
      }

      // Name may be stored as a String or as a Map (e.g., { firstName, lastName })
      String name = '';
      final nameField = therapist['name'] ?? therapist['Name'];
      if (nameField != null) {
        if (nameField is String) {
          name = nameField;
        } else if (nameField is Map) {
          final first = nameField['firstName'] ?? nameField['first'] ?? '';
          final last = nameField['lastName'] ?? nameField['last'] ?? '';
          name = ('$first $last').trim();
        } else {
          name = nameField.toString();
        }
      } else {
        final first = therapist['firstName'] ?? '';
        final last = therapist['lastName'] ?? '';
        name = '${first ?? ''} ${last ?? ''}'.trim();
      }

      _nameController.text = name;
      _ageController.text = toStringSafe(therapist['age']);
      _contactController.text = toStringSafe(therapist['contactNo'] ?? therapist['phoneNumber'] ?? therapist['contact']);
      _emailController.text = toStringSafe(therapist['email']);
      _addressController.text = toStringSafe(therapist['address']);
      _qualificationController.text = toStringSafe(therapist['qualification']);
      _experienceController.text = toStringSafe(therapist['experience']);
      _passwordController.clear();
      final genderVal = therapist['gender'] ?? therapist['Gender'] ?? '';
      _selectedGender = genderVal is String && genderVal.isNotEmpty ? genderVal : 'Male';
    } else {
      _nameController.clear();
      _ageController.clear();
      _contactController.clear();
      _emailController.clear();
      _addressController.clear();
      _qualificationController.clear();
      _experienceController.clear();
      _passwordController.clear();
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
              if (!isEditing) ...[
                const SizedBox(height: 12),
                // Password (required by backend for therapist creation)
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    hintText: 'Min 6 chars, uppercase, lowercase, number',
                    prefixIcon: const Icon(Icons.lock_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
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
            onPressed: () async {
              var operationSucceeded = false;
              if (_nameController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter therapist name')),
                );
                return;
              }
              if (!isEditing) {
                final password = _passwordController.text.trim();
                final strongPassword = RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{6,}$');
                if (password.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter a password')),
                  );
                  return;
                }
                if (!strongPassword.hasMatch(password)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Password must contain uppercase, lowercase, number and be at least 6 characters')),
                  );
                  return;
                }
              }

              if (isEditing) {
                // Persist updates to backend and update provider
                try {
                  final service = TherapistService();

                  final therapistId = (therapist['id'] ?? therapist['_id'] ?? therapist['Id'])?.toString() ?? '';

                  // Build payload
                  final updatedAge = int.tryParse(_ageController.text) ?? 0;
                  if (therapistId.isNotEmpty) {
                      // Trim inputs to avoid sending whitespace-only values
                      final qualificationVal = _qualificationController.text.trim();
                      final contactVal = _contactController.text.trim();

                      // Log payload for debugging if needed
                      debugPrint('Updating therapist payload -> name: ${_nameController.text}, qualification: "$qualificationVal", contactNo: "$contactVal"');

                      final resp = await service.updateTherapist(
                        therapistId: therapistId,
                        name: _nameController.text.trim(),
                        age: updatedAge,
                        gender: _selectedGender,
                        contactNo: contactVal,
                        email: _emailController.text.trim(),
                        address: _addressController.text.trim(),
                        qualification: qualificationVal,
                        experience: _experienceController.text.trim(),
                      );
                    if (resp.isNotEmpty) {
                      // Ensure the returned data is a mutable map and normalize key names for UI
                      final updatedTherapist = Map<String, dynamic>.from(resp);

                      // Normalize common fields so UI consistently reads `name`, `phoneNumber`, and `id`
                      updatedTherapist['id'] = updatedTherapist['id'] ?? updatedTherapist['_id']?.toString() ?? updatedTherapist['Id']?.toString();
                      updatedTherapist['name'] = updatedTherapist['name'] ?? updatedTherapist['Name'] ?? updatedTherapist['fullName'] ??
                          ((updatedTherapist['firstName'] != null && updatedTherapist['firstName'].toString().isNotEmpty)
                              ? '${updatedTherapist['firstName']} ${updatedTherapist['lastName'] ?? ''}'.trim()
                              : null) ??
                          updatedTherapist['email'] ?? '';
                      updatedTherapist['phoneNumber'] = updatedTherapist['phoneNumber'] ?? updatedTherapist['contactNo'] ?? updatedTherapist['contact'];
                      updatedTherapist['gender'] = (updatedTherapist['gender'] ?? updatedTherapist['Gender'] ?? '').toString();

                      // Update provider and local list by id (safer than relying on index positions)
                      final provider = Provider.of<TherapistChildProvider>(context, listen: false);
                      provider.updateTherapistById(therapistId, updatedTherapist);

                      // Refresh full list from server to ensure persisted state is reflected in UI
                      try {
                        await provider.loadTherapistsFromServer();
                        setState(() {
                          _therapists = provider.therapists;
                        });
                      } catch (e) {
                        debugPrint('Error refreshing therapist list: $e');
                      }

                      // If current authenticated user is the same as the updated therapist, refresh profile
                      try {
                        final auth = Provider.of<AuthProvider>(context, listen: false);
                        if (auth.userId != null && auth.userId == therapistId) {
                          await auth.fetchProfile();
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Your profile has been refreshed')));
                        }
                      } catch (e) {
                        debugPrint('Error refreshing auth profile: $e');
                      }

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Therapist "${_nameController.text}" updated successfully')),
                      );
                      operationSucceeded = true;
                    } else {
                      // Backend did not return data; fallback to local update
                      setState(() {
                        _therapists[index]['name'] = _nameController.text;
                        _therapists[index]['age'] = updatedAge;
                        _therapists[index]['gender'] = _selectedGender;
                        _therapists[index]['contactNo'] = _contactController.text;
                        _therapists[index]['email'] = _emailController.text;
                        _therapists[index]['address'] = _addressController.text;
                        _therapists[index]['qualification'] = _qualificationController.text;
                        _therapists[index]['experience'] = _experienceController.text;
                      });

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Therapist "${_nameController.text}" updated locally (no server response)')),
                      );
                    }
                  } else {
                    // No ID found - local update only
                    setState(() {
                      _therapists[index]['name'] = _nameController.text;
                      _therapists[index]['age'] = updatedAge;
                      _therapists[index]['gender'] = _selectedGender;
                      _therapists[index]['contactNo'] = _contactController.text;
                      _therapists[index]['email'] = _emailController.text;
                      _therapists[index]['address'] = _addressController.text;
                      _therapists[index]['qualification'] = _qualificationController.text;
                      _therapists[index]['experience'] = _experienceController.text;
                    });

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Therapist "${_nameController.text}" updated locally')),
                    );
                    operationSucceeded = true;
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to update therapist: $e')));
                  return;
                }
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

                // Call backend to create therapist
                try {
                  final service = TherapistService();
                  debugPrint('Attempting therapist create: email=${_emailController.text.trim()}, name=${_nameController.text.trim()}');
                  final resp = await service.createTherapist(
                    name: _nameController.text,
                    password: _passwordController.text.trim(),
                    age: int.tryParse(_ageController.text) ?? 0,
                    gender: _selectedGender,
                    contactNo: _contactController.text,
                    email: _emailController.text,
                    address: _addressController.text,
                    qualification: _qualificationController.text,
                    experience: _experienceController.text,
                  );

                  if (resp.isNotEmpty && (resp['id'] != null || resp['name'] != null)) {
                    final newTherapist = Map<String, dynamic>.from(resp);
                    Provider.of<TherapistChildProvider>(context, listen: false).addTherapist(newTherapist);
                    setState(() => _therapists.add(newTherapist));
                    try {
                      await Provider.of<TherapistChildProvider>(context, listen: false).loadTherapistsFromServer();
                    } catch (_) {}
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Therapist "${_nameController.text}" added successfully')));
                    operationSucceeded = true;
                  } else {
                    throw Exception('Therapist creation failed. Please verify required fields.');
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to add therapist: $e')));
                  return;
                }
              }
              if (operationSucceeded) {
                Navigator.pop(context);
              }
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
                  // Normalize display fields to handle backend shape differences
                  final displayName = (therapist['Name'] ?? therapist['name'] ?? therapist['firstName'] ?? '${therapist['firstName'] ?? ''} ${therapist['lastName'] ?? ''}').toString().trim();
                  final displayInitial = displayName.isNotEmpty ? displayName[0].toUpperCase() : '?';
                  final contactNo = therapist['phoneNumber'] ?? therapist['contactNo'] ?? therapist['contact'] ?? 'N/A';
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
                                displayInitial,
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
                                  displayName.isNotEmpty ? displayName : 'N/A',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                // Qualification (visible only when present)
                                if (therapist['qualification'] != null && therapist['qualification'].toString().trim().isNotEmpty)
                                  Text(
                                    therapist['qualification'].toString(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.white70,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                const SizedBox(height: 10),
                                // Info Row 1: Gender only (DOB removed)
                                Row(
                                  children: [
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Icon(Icons.wc, size: 14, color: Colors.white70),
                                          const SizedBox(width: 4),
                                          Text(
                                            therapist['gender']?.toString() ?? 'N/A',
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
                                              contactNo ?? 'N/A',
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


