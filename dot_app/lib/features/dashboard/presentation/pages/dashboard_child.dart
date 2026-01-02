import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dot_app/core/themes/app_theme.dart';
import '../../data/providers/therapist_child_provider.dart';

class DashboardChild extends StatefulWidget {
  const DashboardChild({Key? key}) : super(key: key);

  @override
  State<DashboardChild> createState() => _DashboardChildState();
}

class _DashboardChildState extends State<DashboardChild> {
  List<dynamic> _children = [];
  bool _loading = true;

  // Controllers for form
  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _conditionController;
  late TextEditingController _parentNameController;
  late TextEditingController _parentContactController;
  String _selectedGender = 'Male';

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _ageController = TextEditingController();
    _conditionController = TextEditingController();
    _parentNameController = TextEditingController();
    _parentContactController = TextEditingController();
    _loadChildren();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _conditionController.dispose();
    _parentNameController.dispose();
    _parentContactController.dispose();
    super.dispose();
  }

  Future<void> _loadChildren() async {
    // ========================================
    // 🔧 BACKEND CONNECTIVITY - CHILDREN LIST
    // ========================================
    // Endpoint: GET /children/list
    // Service Method: ChildService.fetchChildren()
    // Expected Response: List<Child>
    // Response Format: [
    //   {
    //     id: string,
    //     name: string,
    //     age: number,
    //     gender: string,
    //     grade: string,
    //     parentName: string,
    //     parentContact: string,
    //     status: string ("active" | "inactive"),
    //     therapistAssigned: boolean
    //   }
    // ]
    // On Error: Shows empty state
    // ========================================
    
    setState(() => _loading = true);
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      setState(() {
        _children = [];
        _loading = false;
      });
    } catch (e) {
      print('Error loading children: $e');
      setState(() {
        _children = [];
        _loading = false;
      });
    }
  }

  void _showAddChildDialog({int? index}) {
    final isEditing = index != null;
    
    if (isEditing) {
      final child = _children[index];
      _nameController.text = child['name'] ?? '';
      _ageController.text = child['age']?.toString() ?? '';
      _conditionController.text = child['condition'] ?? '';
      _parentNameController.text = child['parentName'] ?? '';
      _parentContactController.text = child['parentContact'] ?? '';
      _selectedGender = child['gender'] ?? 'Male';
    } else {
      _nameController.clear();
      _ageController.clear();
      _conditionController.clear();
      _parentNameController.clear();
      _parentContactController.clear();
      _selectedGender = 'Male';
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? 'Edit Child' : 'Add New Child'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Name Field
              TextField(
                controller: _nameController,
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
              // Condition
              TextField(
                controller: _conditionController,
                decoration: InputDecoration(
                  labelText: 'Condition',
                  hintText: 'e.g., Autism, ADHD',
                  prefixIcon: const Icon(Icons.medical_information),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Parent Name
              TextField(
                controller: _parentNameController,
                decoration: InputDecoration(
                  labelText: 'Parent Name',
                  hintText: 'e.g., Sarah Johnson',
                  prefixIcon: const Icon(Icons.supervised_user_circle),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Parent Contact
              TextField(
                controller: _parentContactController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Parent Contact',
                  hintText: 'e.g., +1-555-0201',
                  prefixIcon: const Icon(Icons.phone),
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
                  const SnackBar(content: Text('Please enter child name')),
                );
                return;
              }

              if (isEditing) {
                // Backend call: PUT /children/{id}
                // Expected request: {
                //   "name": "Emma",
                //   "age": "8",
                //   "gender": "Female",
                //   "grade": "Grade 2",
                //   "parentName": "Sarah Johnson",
                //   "parentContact": "+1-555-0201"
                // }

                setState(() {
                  _children[index]['name'] = _nameController.text;
                  _children[index]['age'] = _ageController.text;
                  _children[index]['gender'] = _selectedGender;
                  _children[index]['condition'] = _conditionController.text;
                  _children[index]['parentName'] = _parentNameController.text;
                  _children[index]['parentContact'] = _parentContactController.text;
                });

                // Update in provider so it reflects immediately
                final provider = Provider.of<TherapistChildProvider>(context, listen: false);
                final updatedChild = _children[index];
                provider.updateChild(index, updatedChild);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Child "${_nameController.text}" updated successfully',
                    ),
                  ),
                );
              } else {
                // Backend call: POST /children/create
                // Expected request: {
                //   "name": "Emma",
                //   "age": 8,
                //   "gender": "Female",
                //   "grade": "Grade 2",
                //   "parentName": "Sarah Johnson",
                //   "parentContact": "+1-555-0201"
                // }

                final newChild = <String, String>{
                  'id': 'child_${DateTime.now().millisecondsSinceEpoch}',
                  'name': _nameController.text,
                  'age': _ageController.text,
                  'gender': _selectedGender,
                  'condition': _conditionController.text,
                  'parentName': _parentNameController.text,
                  'parentContact': _parentContactController.text,
                };

                // Add child to provider so it appears in the list
                final provider = Provider.of<TherapistChildProvider>(context, listen: false);
                provider.addChild(newChild);

                // Also update local state for consistency
                setState(() {
                  _children.add(newChild);
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Child "${_nameController.text}" added successfully',
                    ),
                  ),
                );
              }
              Navigator.pop(context);
            },
            child: Text(isEditing ? 'Update' : 'Add Child'),
          ),
        ],
      ),
    );
  }

  @override
  @override
  Widget build(BuildContext context) {
    return Consumer<TherapistChildProvider>(
      builder: (context, provider, _) {
        final children = provider.children;
        
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with Add Button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Children',
                    style: Theme.of(context)
                        .textTheme
                        .displaySmall
                        ?.copyWith(color: AppTheme.textPrimaryColor),
                  ),
                  ElevatedButton.icon(
                onPressed: _showAddChildDialog,
                icon: const Icon(Icons.add),
                label: const Text('Add Child'),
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

          // Children List
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (children.isEmpty)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.child_care,
                    size: 64,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No children yet',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Click "Add Child" to create one',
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
              itemCount: children.length,
              itemBuilder: (context, index) {
                final child = children[index];
                return GestureDetector(
                  onTap: () => _showAddChildDialog(index: index),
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
                              color: Colors.white30,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.white.withOpacity(0.2),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                (child['name'] ?? '?')[0].toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF3B82F6),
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
                                  child['name'] ?? 'N/A',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                // Condition (visible second)
                                Text(
                                  child['condition'] ?? 'N/A',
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
                                            '${child['age'] ?? 'N/A'}',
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
                                            child['gender'] ?? 'N/A',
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
                                // Info Row 2: Parent Name, Parent Contact
                                Row(
                                  children: [
                                    // Parent Name
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Icon(Icons.supervised_user_circle, size: 14, color: Colors.white70),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              child['parentName'] ?? 'N/A',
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
                                    // Parent Contact (truncated)
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Icon(Icons.phone, size: 14, color: Colors.white70),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              child['parentContact'] ?? 'N/A',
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
                            onPressed: () => _showAddChildDialog(index: index),
                            tooltip: 'Edit child',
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
        );
        },
      );
    }
}
