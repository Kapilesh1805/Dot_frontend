import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/providers/therapist_child_provider.dart';

class DashboardAssignments extends StatefulWidget {
  const DashboardAssignments({super.key});

  @override
  State<DashboardAssignments> createState() => _DashboardAssignmentsState();
}

class _DashboardAssignmentsState extends State<DashboardAssignments> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final provider = Provider.of<TherapistChildProvider>(context, listen: false);
      await provider.loadTherapistsFromServer();
      await provider.loadChildrenFromServer();
      setState(() => _loading = false);
    } catch (e) {
      setState(() {
        _loading = false;
      });
      debugPrint('Error loading assignments data: $e');
    }
  }

  Future<void> _assignChildToTherapist(Map child, String therapistId) async {
    final childId = child['id'] ?? child['_id'] ?? child['Id'];
    try {
      final provider = Provider.of<TherapistChildProvider>(context, listen: false);
      final success = await provider.assignChildToTherapist(
        childId: childId.toString(),
        therapistId: therapistId,
        withActivities: true,
      );
      if (!mounted) return;
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Assigned successfully')));
        setState(() {});
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to assign')));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TherapistChildProvider>(context);
    final children = provider.children;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Assignments'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
            tooltip: 'Refresh',
          )
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Therapists list
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Therapists', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            Expanded(
                              child: provider.therapists.isEmpty
                                  ? const Center(child: Text('No therapists found'))
                                  : ListView.builder(
                                      itemCount: provider.therapists.length,
                                      itemBuilder: (context, i) {
                                        final t = provider.therapists[i];
                                        final tid = (t['id'] ?? t['_id'] ?? t['Id'])?.toString();
                                        return ListTile(
                                          title: Text(t['Name'] ?? t['name'] ?? 'Therapist'),
                                          subtitle: Text(t['email'] ?? ''),
                                          trailing: Text('Children: ${t['childrenAssigned'] ?? '-'}'),
                                          onTap: () {
                                            // Show a simple dialog to assign a child to this therapist
                                            showDialog(
                                              context: context,
                                              builder: (ctx) {
                                                String? selectedChildId;
                                                return AlertDialog(
                                                  title: Text('Assign child to ${t['Name'] ?? t['name'] ?? 'therapist'}'),
                                                  content: SizedBox(
                                                    width: 320,
                                                    child: DropdownButtonFormField<String>(
                                                      items: children
                                                          .map((c) => DropdownMenuItem(value: (c['id'] ?? c['_id'] ?? c['Id'])?.toString(), child: Text(c['name'] ?? 'Child')))
                                                          .toList(),
                                                      onChanged: (val) => selectedChildId = val,
                                                      decoration: const InputDecoration(labelText: 'Child'),
                                                    ),
                                                  ),
                                                  actions: [
                                                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                                                    ElevatedButton(
                                                      onPressed: selectedChildId == null
                                                          ? null
                                                          : () {
                                                              Navigator.pop(ctx);
                                                              final child = children.firstWhere((c) => (c['id'] ?? c['_id'] ?? c['Id'])?.toString() == selectedChildId);
                                                              _assignChildToTherapist(child, tid!);
                                                            },
                                                      child: const Text('Assign'),
                                                    ),
                                                  ],
                                                );
                                              },
                                            );
                                          },
                                        );
                                      },
                                    ),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Children list
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Children', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            Expanded(
                              child: children.isEmpty
                                  ? const Center(child: Text('No children found'))
                                  : ListView.builder(
                                      itemCount: children.length,
                                      itemBuilder: (context, i) {
                                        final c = children[i];
                                        return ListTile(
                                          title: Text(c['name'] ?? 'Unnamed'),
                                          subtitle: Text('Therapist: ${c['assignedTherapist']?['Name'] ?? c['assignedTherapist'] ?? 'Not assigned'}'),
                                          trailing: ElevatedButton(
                                            onPressed: () async {
                                              // choose therapist from list
                                              final chosenId = await showDialog<String?>(
                                                context: context,
                                                builder: (ctx) {
                                                  String? sel;
                                                  return AlertDialog(
                                                    title: const Text('Choose therapist'),
                                                    content: DropdownButtonFormField<String>(
                                                      items: provider.therapists.map((t) => DropdownMenuItem(value: (t['id'] ?? t['_id'] ?? t['Id'])?.toString(), child: Text(t['Name'] ?? t['name'] ?? 'Therapist'))).toList(),
                                                      onChanged: (v) => sel = v,
                                                    ),
                                                    actions: [
                                                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                                                      ElevatedButton(onPressed: () => Navigator.pop(ctx, sel), child: const Text('Assign')),
                                                    ],
                                                  );
                                                },
                                              );

                                              if (chosenId != null) {
                                                _assignChildToTherapist(c, chosenId);
                                              }
                                            },
                                            child: const Text('Assign'),
                                          ),
                                        );
                                      },
                                    ),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
