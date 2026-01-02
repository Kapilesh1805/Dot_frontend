import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AddActivityDialog {
  static Future<Map<String, dynamic>?> show({
    required BuildContext context,
    required List<dynamic> currentActivities,
  }) async {
    final activityNameController = TextEditingController();
    final activityDescriptionController = TextEditingController();
    final activityStepsController = TextEditingController();
    final activityModificationController = TextEditingController();
    String? selectedMediaType;
    String? selectedFileName;
    Uint8List? selectedMediaBytes;

    return showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, dialogSetState) => AlertDialog(
          title: const Text('Add New Activity'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Activity Name Field
                TextField(
                  controller: activityNameController,
                  decoration: InputDecoration(
                    labelText: 'Activity Name',
                    hintText: 'e.g., Clay Letters',
                    prefixIcon: const Icon(Icons.edit),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Description Field
                TextField(
                  controller: activityDescriptionController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Description',
                    hintText: 'Describe the activity...',
                    prefixIcon: const Icon(Icons.description),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Steps Field (one per line)
                TextField(
                  controller: activityStepsController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: 'Steps',
                    hintText: 'Enter each step on a new line',
                    prefixIcon: const Icon(Icons.list),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Assistance / Modification Field (one per line)
                TextField(
                  controller: activityModificationController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Assistance / Modification',
                    hintText: 'Enter each modification on a new line',
                    prefixIcon: const Icon(Icons.build),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Media Selection Section
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Select Media Demo (Required)',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      // Media Type Selection Buttons
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                try {
                                  final ImagePicker picker = ImagePicker();
                                  final XFile? image = await picker.pickImage(
                                    source: ImageSource.gallery,
                                    imageQuality: 80,
                                  );
                                  
                                  if (image != null) {
                                    // Read the bytes from the file
                                    final bytes = await image.readAsBytes();
                                    dialogSetState(() {
                                      selectedMediaType = 'image';
                                      selectedFileName = image.name;
                                      selectedMediaBytes = bytes;
                                    });
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Error selecting image: $e'),
                                        backgroundColor: Colors.red[600],
                                      ),
                                    );
                                  }
                                }
                              },
                              icon: const Icon(Icons.image),
                              label: const Text('Choose Image'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: selectedMediaType == 'image'
                                    ? const Color(0xFF3B82F6)
                                    : Colors.grey[300],
                                foregroundColor: selectedMediaType == 'image'
                                    ? Colors.white
                                    : Colors.black87,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                try {
                                  final ImagePicker picker = ImagePicker();
                                  final XFile? video = await picker.pickVideo(
                                    source: ImageSource.gallery,
                                  );
                                  
                                  if (video != null) {
                                    dialogSetState(() {
                                      selectedMediaType = 'video';
                                      selectedFileName = video.name;
                                    });
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Error selecting video: $e'),
                                        backgroundColor: Colors.red[600],
                                      ),
                                    );
                                  }
                                }
                              },
                              icon: const Icon(Icons.videocam),
                              label: const Text('Choose Video'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: selectedMediaType == 'video'
                                    ? const Color(0xFF3B82F6)
                                    : Colors.grey[300],
                                foregroundColor: selectedMediaType == 'video'
                                    ? Colors.white
                                    : Colors.black87,
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      // Selected File Display
                      if (selectedFileName != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF3B82F6).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    selectedMediaType == 'image'
                                        ? Icons.image
                                        : Icons.videocam,
                                    color: const Color(0xFF3B82F6),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          selectedFileName!,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          selectedMediaType == 'image' ? 'Image file' : 'Video file',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.close, size: 20),
                                    onPressed: () {
                                      dialogSetState(() {
                                        selectedFileName = null;
                                        selectedMediaType = null;
                                        selectedMediaBytes = null;
                                      });
                                    },
                                  ),
                                ],
                              ),
                              // Show preview for images
                              if (selectedMediaType == 'image' && selectedMediaBytes != null) ...[
                                const SizedBox(height: 8),
                                Container(
                                  height: 100,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: const Color(0xFF3B82F6)),
                                  ),
                                  child: Image.memory(
                                    selectedMediaBytes!,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ] else
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'No file selected',
                            style: TextStyle(
                              color: Colors.red[600],
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                // Cleanup controllers AFTER dialog closes
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  activityNameController.dispose();
                  activityDescriptionController.dispose();
                });
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                // Validate form FIRST before any state changes
                final nameText = activityNameController.text.trim();
                final descriptionText = activityDescriptionController.text.trim();
                
                if (nameText.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter activity name')),
                  );
                  return;
                }

                if (descriptionText.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter activity description')),
                  );
                  return;
                }

                if (selectedFileName == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please select a media file (image or video)')),
                  );
                  return;
                }

                // All validation passed - prepare data
                // Convert multiline steps/modifications into lists
                final stepsList = activityStepsController.text
                    .split('\n')
                    .map((s) => s.trim())
                    .where((s) => s.isNotEmpty)
                    .toList();

                final modificationList = activityModificationController.text
                    .split('\n')
                    .map((s) => s.trim())
                    .where((s) => s.isNotEmpty)
                    .toList();

                final newActivity = {
                  'id': 'activity_${currentActivities.length + 1}',
                  'name': nameText.toUpperCase(),
                  'description': descriptionText,
                  'steps': stepsList,
                  'assistanceModification': modificationList,
                  'category': 'Custom',
                  'duration': '15 minutes',
                  'difficulty': 'medium',
                  'emoji': '⭐',
                  'status': 'pending',
                  'image': selectedMediaType == 'image' 
                      ? selectedFileName 
                      : 'assets/images/placeholder.png',
                  'mediaType': selectedMediaType,
                  'mediaName': selectedFileName,
                  'mediaBytes': selectedMediaBytes,
                  'mediaSize': selectedMediaBytes?.length ?? 0,
                  'instructions': stepsList,
                  'materialsNeeded': [],
                  'howCanWeUseIt': [],
                };

                // Close dialog FIRST with data
                Navigator.pop(context, newActivity);
                
                // Cleanup controllers AFTER dialog closes
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  activityNameController.dispose();
                  activityDescriptionController.dispose();
                  activityStepsController.dispose();
                  activityModificationController.dispose();
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6),
                foregroundColor: Colors.white,
              ),
              child: const Text('Add Activity'),
            ),
          ],
        ),
      ),
    );
  }
}
