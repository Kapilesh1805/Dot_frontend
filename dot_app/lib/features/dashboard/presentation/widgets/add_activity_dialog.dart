import 'package:flutter/material.dart';
import 'package:dot_app/features/dashboard/data/services/activity_service.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';

class AddActivityDialog extends StatefulWidget {
  final List<dynamic> currentActivities;
  final Future<void> Function()? onCreatedRefresh;

  const AddActivityDialog({
    super.key,
    required this.currentActivities,
    this.onCreatedRefresh,
  });

  static Future<Map<String, dynamic>?> show({
    required BuildContext context,
    required List<dynamic> currentActivities,
    Future<void> Function()? onCreatedRefresh,
  }) async {
    return showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AddActivityDialog(
        currentActivities: currentActivities,
        onCreatedRefresh: onCreatedRefresh,
      ),
    );
  }

  @override
  State<AddActivityDialog> createState() => _AddActivityDialogState();
}

class _AddActivityDialogState extends State<AddActivityDialog> {
  final _formKey = GlobalKey<FormState>();
  final _activityService = ActivityService();
  final ImagePicker _imagePicker = ImagePicker();
  
  // Form controllers
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _categoryController = TextEditingController();
  final _assistanceController = TextEditingController();
  
  // Steps management
  final List<String> _steps = [];
  final _stepController = TextEditingController();
  
  // Date handling
  DateTime? _selectedDueDate;

  // Optional image upload
  Uint8List? _selectedImageBytes;
  String? _selectedImageName;
  
  // Loading state
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    _assistanceController.dispose();
    _stepController.dispose();
    super.dispose();
  }

  void _addStep() {
    if (_stepController.text.trim().isNotEmpty) {
      setState(() {
        _steps.add(_stepController.text.trim());
        _stepController.clear();
      });
    }
  }

  void _removeStep(int index) {
    setState(() {
      _steps.removeAt(index);
    });
  }

  Future<void> _selectDueDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate ?? DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        _selectedDueDate = picked;
      });
    }
  }

  Future<void> _pickImage() async {
    try {
      final file = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;

      setState(() {
        _selectedImageBytes = bytes;
        _selectedImageName = file.name;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to pick image: $e'),
          backgroundColor: Colors.red[600],
        ),
      );
    }
  }

  Future<void> _submitActivity() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_steps.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one step'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      debugPrint('📤 Submitting activity...');
      debugPrint('   Name: ${_nameController.text.trim()}');
      debugPrint('   Steps: ${_steps.length}');
      final dueDateIso = _selectedDueDate?.toIso8601String();
      debugPrint('Selected due date raw: $_selectedDueDate');

      final result = await _activityService.createTherapistActivity(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        steps: _steps,
        assistance: _assistanceController.text.trim().isNotEmpty 
            ? _assistanceController.text.trim() 
            : null,
        dueDate: dueDateIso,
        imageBytes: _selectedImageBytes,
        imageFilename: _selectedImageName,
      );

      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });

        if (result['success'] == true) {
          debugPrint('✅ Activity created successfully');

          if (widget.onCreatedRefresh != null) {
            try {
              await widget.onCreatedRefresh!();
            } catch (refreshError) {
              debugPrint('Activity created but refresh failed: $refreshError');
            }
          }

          if (!mounted) return;

          // Return the created activity data
          Navigator.of(context).pop(result['data'] ?? {
            'name': _nameController.text.trim(),
            'description': _descriptionController.text.trim(),
            'category': _categoryController.text.trim(),
            'steps': _steps,
          });
        } else {
          debugPrint('❌ Failed to create activity: ${result['message']}');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to create activity: ${result['message'] ?? 'Unknown error'}'),
              backgroundColor: Colors.red[600],
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('❌ Exception creating activity: $e');
      
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red[600],
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenSize = mediaQuery.size;
    final keyboardInset = mediaQuery.viewInsets.bottom;
    final dialogMaxWidth = screenSize.width < 560 ? screenSize.width * 0.94 : 500.0;
    final dialogMaxHeightRaw = (screenSize.height - keyboardInset) * 0.9;
    final dialogMaxHeight = dialogMaxHeightRaw < 320
        ? 320.0
        : (dialogMaxHeightRaw > 700 ? 700.0 : dialogMaxHeightRaw);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: dialogMaxWidth,
          maxHeight: dialogMaxHeight,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Add New Activity',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            // Form Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Activity Name
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Activity Name *',
                          hintText: 'Enter activity name',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.title),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter activity name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Category
                      TextFormField(
                        controller: _categoryController,
                        decoration: const InputDecoration(
                          labelText: 'Category *',
                          hintText: 'e.g., Fine Motor, Gross Motor, Social',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.category),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter category';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Description
                      TextFormField(
                        controller: _descriptionController,
                        decoration: const InputDecoration(
                          labelText: 'Description *',
                          hintText: 'Describe the activity',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.description),
                        ),
                        maxLines: 3,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter description';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Steps Section
                      const Text(
                        'Steps *',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _stepController,
                              decoration: const InputDecoration(
                                hintText: 'Add a step',
                                border: OutlineInputBorder(),
                              ),
                              onSubmitted: (_) => _addStep(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: _addStep,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF3B82F6),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.all(16),
                            ),
                            child: const Icon(Icons.add),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Steps List
                      if (_steps.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: Column(
                            children: List.generate(
                              _steps.length,
                              (index) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 28,
                                      height: 28,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF3B82F6),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Text(
                                          '${index + 1}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(_steps[index]),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, size: 20),
                                      color: Colors.red[600],
                                      onPressed: () => _removeStep(index),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),

                      // Assistance/Modification
                      TextFormField(
                        controller: _assistanceController,
                        decoration: const InputDecoration(
                          labelText: 'Assistance/Modification (Optional)',
                          hintText: 'Enter assistance notes',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.help_outline),
                        ),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 16),

                      // Activity Image (Optional)
                      const Text(
                        'Activity Image (Optional)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _isSubmitting ? null : _pickImage,
                              icon: const Icon(Icons.image_outlined),
                              label: Text(
                                _selectedImageName ?? 'Choose image',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          if (_selectedImageBytes != null) ...[
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: _isSubmitting
                                  ? null
                                  : () {
                                      setState(() {
                                        _selectedImageBytes = null;
                                        _selectedImageName = null;
                                      });
                                    },
                              icon: const Icon(Icons.close),
                              tooltip: 'Remove image',
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Due Date
                      InkWell(
                        onTap: _selectDueDate,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Due Date (Optional)',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.calendar_today),
                          ),
                          child: Text(
                            _selectedDueDate != null
                                ? '${_selectedDueDate!.day}/${_selectedDueDate!.month}/${_selectedDueDate!.year}'
                                : 'Select due date',
                            style: TextStyle(
                              color: _selectedDueDate != null ? Colors.black : Colors.grey[600],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Action Buttons
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _isSubmitting ? null : _submitActivity,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3B82F6),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text('Create Activity'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

