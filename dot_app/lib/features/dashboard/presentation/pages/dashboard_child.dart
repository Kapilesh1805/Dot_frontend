import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dot_app/features/dashboard/data/services/therapist_service.dart';
import 'package:dot_app/features/auth/data/providers/auth_provider.dart';
import '../../data/providers/therapist_child_provider.dart';

class DashboardChild extends StatefulWidget {
  const DashboardChild({super.key});

  @override
  State<DashboardChild> createState() => _DashboardChildState();
}

class _DashboardChildState extends State<DashboardChild> {
  bool _loading = true;

  // Controllers for form
  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _conditionController;
  late TextEditingController _parentNameController;
  late TextEditingController _parentContactController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  late TextEditingController _dobController;
  String _selectedGender = 'male';

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _ageController = TextEditingController();
    _conditionController = TextEditingController();
    _parentNameController = TextEditingController();
    _parentContactController = TextEditingController();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _dobController = TextEditingController();

    // Load children based on user role
    _loadChildren();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _conditionController.dispose();
    _parentNameController.dispose();
    _parentContactController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  Future<void> _loadChildren() async {
    setState(() => _loading = true);
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final provider = Provider.of<TherapistChildProvider>(context, listen: false);
      
      final role = authProvider.userRole;
      final userId = authProvider.userId;
      
      debugPrint('🔍 Loading children for role: ${role?.backendValue}, userId: $userId');
      
      // Load children based on role
      await provider.loadChildrenByRole(
        role: role?.backendValue ?? role?.toString(),
        userId: userId,
      );
      
      debugPrint('✅ Children loaded: ${provider.children.length}');
      
      if (mounted) {
        setState(() => _loading = false);
      }
    } catch (e) {
      debugPrint('❌ Error loading children: $e');
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  // Helper to safely get child ID from different possible field names
  String? _getChildId(Map<String, dynamic> child) {
    return (child['id'] ?? child['_id'] ?? child['Id'])?.toString();
  }

  // Helper to safely get field value with fallback to different field names
  String _getFieldValue(Map<String, dynamic> child, List<String> fieldNames, {String defaultValue = ''}) {
    for (var fieldName in fieldNames) {
      if (child[fieldName] != null) {
        return child[fieldName].toString();
      }
    }
    return defaultValue;
  }

  void _showAddChildDialog({int? index}) {
    final provider = Provider.of<TherapistChildProvider>(context, listen: false);
    final children = provider.children;
    final isEditing = index != null;
    final formKey = GlobalKey<FormState>();
    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    final strongPasswordRegex = RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{6,}$');

    if (isEditing) {
      if (index! < 0 || index >= children.length) {
        debugPrint('Invalid index: $index');
        return;
      }

      final child = children[index] as Map<String, dynamic>;
      debugPrint('Editing child data: $child');
      
      // Use helper methods to get values with fallbacks
      _nameController.text = _getFieldValue(child, ['name', 'Name'], defaultValue: '');
      _ageController.text = _getFieldValue(child, ['age', 'Age'], defaultValue: '');
      _conditionController.text = _getFieldValue(child, ['condition', 'Condition'], defaultValue: '');
      _parentNameController.text = _getFieldValue(child, ['parentName', 'ParentName', 'parent_name'], defaultValue: '');
      _parentContactController.text = _getFieldValue(child, ['parentContact', 'ParentContact', 'parent_contact', 'phoneNumber'], defaultValue: '');
      _emailController.text = _getFieldValue(child, ['email'], defaultValue: '');
      _passwordController.clear();
      _dobController.text = _getFieldValue(child, ['dateOfBirth', 'dob', 'DateOfBirth', 'DOB'], defaultValue: '');
      
      String genderValue = _getFieldValue(child, ['gender', 'Gender'], defaultValue: 'male').toLowerCase();
      _selectedGender = (genderValue == 'female') ? 'female' : 'male';
      
      debugPrint('Populated form - Name: ${_nameController.text}, Age: ${_ageController.text}');
    } else {
      _nameController.clear();
      _ageController.clear();
      _conditionController.clear();
      _parentNameController.clear();
      _parentContactController.clear();
      _emailController.clear();
      _passwordController.clear();
      _dobController.clear();
      _selectedGender = 'male';
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isEditing ? 'Edit Child' : 'Add New Child'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Name Field
                      TextFormField(
                        controller: _nameController,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (value) {
                          final name = value?.trim() ?? '';
                          if (name.isEmpty) {
                            return 'Child name is required';
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          labelText: 'Child Name',
                          hintText: 'e.g., Emma',
                          prefixIcon: const Icon(Icons.person),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Email Field
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (value) {
                          final email = value?.trim() ?? '';
                          if (email.isEmpty) {
                            return 'Email is required';
                          }
                          if (!emailRegex.hasMatch(email)) {
                            return 'Enter a valid email';
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          labelText: 'Email',
                          hintText: 'e.g., child@example.com',
                          prefixIcon: const Icon(Icons.email),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      if (!isEditing) ...[
                        const SizedBox(height: 12),
                        // Password Field (required for create)
                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          autocorrect: false,
                          enableSuggestions: false,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          validator: (value) {
                            final password = value?.trim() ?? '';
                            if (password.isEmpty) {
                              return 'Password is required';
                            }
                            if (!strongPasswordRegex.hasMatch(password)) {
                              return 'Password must contain uppercase, lowercase, number and be at least 6 characters';
                            }
                            return null;
                          },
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
                      // Age and Gender Row
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _ageController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'Age',
                                hintText: 'e.g., 8',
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
                              value: _selectedGender,
                              items: const [
                                DropdownMenuItem(
                                  value: 'male',
                                  child: Text('Male'),
                                ),
                                DropdownMenuItem(
                                  value: 'female',
                                  child: Text('Female'),
                                ),
                              ],
                              onChanged: (value) {
                                setDialogState(() {
                                  _selectedGender = value ?? 'male';
                                });
                              },
                              decoration: InputDecoration(
                                labelText: 'Gender',
                                prefixIcon: const Icon(Icons.person_outline),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Parent Name Field
                      TextField(
                        controller: _parentNameController,
                        decoration: InputDecoration(
                          labelText: 'Parent Name',
                          hintText: 'e.g., John Doe',
                          prefixIcon: const Icon(Icons.people),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Parent Contact Field
                      TextField(
                        controller: _parentContactController,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: 'Parent Contact',
                          hintText: 'e.g., +1234567890',
                          prefixIcon: const Icon(Icons.phone),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Date of Birth Field
                      TextField(
                        controller: _dobController,
                        readOnly: true,
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime.now(),
                          );
                          if (date != null) {
                            setDialogState(() {
                              final yyyy = date.year.toString().padLeft(4, '0');
                              final mm = date.month.toString().padLeft(2, '0');
                              final dd = date.day.toString().padLeft(2, '0');
                              _dobController.text = '$yyyy-$mm-$dd';
                            });
                          }
                        },
                        decoration: InputDecoration(
                          labelText: 'Date of Birth',
                          hintText: 'Select Date',
                          prefixIcon: const Icon(Icons.calendar_today),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Add Condition Field
                      TextField(
                        controller: _conditionController,
                        decoration: InputDecoration(
                          labelText: 'Condition',
                          hintText: 'e.g., Autism',
                          prefixIcon: const Icon(Icons.medical_services),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (!(formKey.currentState?.validate() ?? false)) {
                      return;
                    }

                    // Build the child data
                    final childData = <String, dynamic>{
                      'name': _nameController.text.trim(),
                      'age': int.tryParse(_ageController.text) ?? 0,
                      'condition': _conditionController.text.trim(),
                      'parentName': _parentNameController.text.trim(),
                      'parentContact': _parentContactController.text.trim(),
                      'email': _emailController.text.trim(),
                      if (!isEditing) 'password': _passwordController.text.trim(),
                      'dateOfBirth': _dobController.text.trim().isNotEmpty ? _dobController.text.trim() : null,
                      'gender': _selectedGender.toLowerCase(),
                    };

                    // If editing, include the child ID
                    if (isEditing) {
                      final child = children[index!] as Map<String, dynamic>;
                      final childId = _getChildId(child);
                      if (childId != null && childId.isNotEmpty) {
                        childData['id'] = childId;
                      }
                    }

                    try {
                      if (isEditing) {
                        debugPrint('Updating child with data: $childData');
                        await provider.updateChild(childData);
                      } else {
                        final auth = Provider.of<AuthProvider>(context, listen: false);
                        final roleStr = auth.userRole?.backendValue ?? auth.userRole?.toString();
                        final email = (childData['email'] ?? '').toString();
                        final pwd = (childData['password'] ?? '').toString();
                        if (!email.contains('@')) {
                          throw Exception('Please enter a valid email');
                        }
                        if (pwd.length < 6) {
                          throw Exception('Password must be at least 6 characters');
                        }
                        debugPrint('Adding new child with data: $childData');
                        await provider.addChild(
                          childData,
                          role: roleStr,
                          userId: auth.userId,
                        );
                      }
                      
                      // Reload children to get fresh data
                      await _loadChildren();
                      
                      if (!mounted) return;
                      Navigator.of(dialogContext).pop();
                      
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(isEditing ? 'Child updated successfully' : 'Child added successfully'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } catch (e) {
                      debugPrint('Error ${isEditing ? 'updating' : 'adding'} child: $e');
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAssignTherapistDialog(Map<String, dynamic> child, int index) {
    String? selectedTherapistId;
    List<dynamic> therapists = [];
    bool loading = true;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setState) {
          // Load therapists once
          if (loading) {
            TherapistService().fetchTherapists().then((list) {
              setState(() {
                therapists = list;
                loading = false;
              });
            }).catchError((e) {
              setState(() {
                therapists = [];
                loading = false;
              });
            });
          }

          return AlertDialog(
            title: const Text('Assign Therapist'),
            content: loading
                ? const SizedBox(height: 80, child: Center(child: CircularProgressIndicator()))
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (therapists.isEmpty) const Text('No therapists found'),
                      if (therapists.isNotEmpty)
                        DropdownButtonFormField<String>(
                          value: selectedTherapistId,
                          items: therapists
                              .map<DropdownMenuItem<String>>((t) => DropdownMenuItem(
                                    value: _getChildId(t),
                                    child: Text(_getFieldValue(t, ['name', 'Name'], defaultValue: 'Therapist')),
                                  ))
                              .toList(),
                          onChanged: (val) => setState(() => selectedTherapistId = val),
                          decoration: const InputDecoration(labelText: 'Therapist'),
                        ),
                    ],
                  ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: selectedTherapistId == null
                    ? null
                    : () async {
                        Navigator.pop(context);
                        final childId = _getChildId(child);
                        try {
                          final provider = Provider.of<TherapistChildProvider>(context, listen: false);
                          final success = await provider.assignChildToTherapist(
                            childId: childId!,
                            therapistId: selectedTherapistId!,
                            withActivities: true,
                          );
                          if (mounted) {
                            if (success) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Therapist assigned'), backgroundColor: Colors.green),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Failed to assign'), backgroundColor: Colors.red),
                              );
                            }
                          }
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
                            );
                          }
                        }
                      },
                child: const Text('Assign'),
              ),
            ],
          );
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Children'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadChildren,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Container(
        color: Colors.white,
        child: Consumer<TherapistChildProvider>(
          builder: (context, provider, child) {
            final children = provider.children;
            
            if (provider.isLoading || _loading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (children.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.child_care, size: 80, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text(
                      'No children assigned',
                      style: TextStyle(color: Colors.grey[600], fontSize: 18, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Children assigned to you will appear here',
                      style: TextStyle(color: Colors.grey[500], fontSize: 14),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: _loadChildren,
              child: ListView.builder(
                itemCount: children.length,
                itemBuilder: (context, index) {
                  final child = children[index];
                  
                  // Extract child details with fallbacks
                  final childName = _getFieldValue(child, ['name', 'Name'], defaultValue: 'Unnamed');
                  final ageValue = child['age'];
                  final ageText = (ageValue != null && ageValue.toString().trim().isNotEmpty)
                      ? ageValue.toString()
                      : 'N/A';
                  final parentName = _getFieldValue(child, ['parentName', 'ParentName', 'parent_name'], defaultValue: 'N/A');
                  
                  debugPrint('Displaying child $index: name=$childName, age=$ageText, parent=$parentName');
                  
                  return Card(
                    color: Colors.blue.withOpacity(0.8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    child: ListTile(
                      title: Text(
                        childName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(
                            'Age: $ageText',
                            style: const TextStyle(color: Colors.white70, fontSize: 14),
                          ),
                          Text(
                            'Parent: $parentName',
                            style: const TextStyle(color: Colors.white70, fontSize: 14),
                          ),
                        ],
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.edit, color: Colors.white),
                        onPressed: () {
                          if (index < 0 || index >= children.length) {
                            debugPrint('Invalid index: $index');
                            return;
                          }
                          _showAddChildDialog(index: index);
                        },
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          debugPrint('Add button clicked');
          _showAddChildDialog();
        },
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add),
      ),
    );
  }
}
