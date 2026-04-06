import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_spacing.dart';
import '../../providers/assignment_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/shipment_provider.dart';
import '../../models/assignment.dart';
import '../../models/user.dart';
import '../../models/shipment.dart';

/// Admin Assignments Screen
/// View and manage driver assignments.
class AdminAssignmentsScreen extends StatefulWidget {
  const AdminAssignmentsScreen({super.key});

  @override
  State<AdminAssignmentsScreen> createState() => _AdminAssignmentsScreenState();
}

class _AdminAssignmentsScreenState extends State<AdminAssignmentsScreen> {
  String _filter = 'all'; // all, pending, active, completed

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AssignmentProvider>().init();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Driver Assignments'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateAssignmentDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('New Assignment'),
      ),
      body: Column(
        children: [
          _buildFilterSection(),
          Expanded(
            child: Consumer<AssignmentProvider>(
              builder: (context, assignmentProvider, child) {
                if (assignmentProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (assignmentProvider.lastStatusError != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 48, color: Colors.red),
                        const SizedBox(height: 16),
                        Text('Error: ${assignmentProvider.lastStatusError}'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => assignmentProvider.init(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                final assignments = _filter == 'all'
                    ? assignmentProvider.assignments
                    : assignmentProvider.filterAssignmentsByStatus(_filter);

                if (assignments.isEmpty) {
                  return const Center(
                    child: Text('No assignments found'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: assignments.length,
                  itemBuilder: (context, index) {
                    final assignment = assignments[index];
                    final status = assignment.status;

                    return Card(
                      margin: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _getStatusColor(status),
                          child: const Icon(Icons.person, color: Colors.white),
                        ),
                        title: Text('Assignment ${assignment.id.substring(0, 8)}'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text('Driver: ${assignment.driverId.substring(0, 8)}...'),
                            Text('Shipment: ${assignment.shipmentId.substring(0, 8)}...'),
                            Text('Status: ${_getStatusText(status)}'),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Chip(
                              label: Text(_getStatusText(status)),
                              backgroundColor: _getStatusColor(status),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _showEditAssignmentDialog(context, assignment);
                                } else if (value == 'delete') {
                                  _showDeleteConfirmation(context, assignment);
                                } else if (value == 'accept') {
                                  _updateAssignmentStatus(context, assignment, 'accepted');
                                } else if (value == 'reject') {
                                  _updateAssignmentStatus(context, assignment, 'rejected');
                                } else if (value == 'complete') {
                                  _updateAssignmentStatus(context, assignment, 'completed');
                                }
                              },
                              itemBuilder: (context) => [
                                const PopupMenuItem(
                                  value: 'edit',
                                  child: Row(
                                    children: [
                                      Icon(Icons.edit, size: 20),
                                      SizedBox(width: 8),
                                      Text('Edit'),
                                    ],
                                  ),
                                ),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(Icons.delete, size: 20, color: Colors.red),
                                      SizedBox(width: 8),
                                      Text('Delete', style: TextStyle(color: Colors.red)),
                                    ],
                                  ),
                                ),
                                const PopupMenuDivider(),
                                if (assignment.status == 'pending') ...[
                                  const PopupMenuItem(
                                    value: 'accept',
                                    child: Row(
                                      children: [
                                        Icon(Icons.check_circle, size: 20, color: Colors.green),
                                        SizedBox(width: 8),
                                        Text('Accept'),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'reject',
                                    child: Row(
                                      children: [
                                        Icon(Icons.cancel, size: 20, color: Colors.orange),
                                        SizedBox(width: 8),
                                        Text('Reject'),
                                      ],
                                    ),
                                  ),
                                ],
                                if (assignment.status == 'accepted')
                                  const PopupMenuItem(
                                    value: 'complete',
                                    child: Row(
                                      children: [
                                        Icon(Icons.done_all, size: 20, color: Colors.blue),
                                        SizedBox(width: 8),
                                        Text('Mark Complete'),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                        onTap: () {
                          _showAssignmentDetails(context, assignment);
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection() {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'all',
                  label: Text('All'),
                  icon: Icon(Icons.list),
                ),
                ButtonSegment(
                  value: 'pending',
                  label: Text('Pending'),
                  icon: Icon(Icons.pending),
                ),
                ButtonSegment(
                  value: 'accepted',
                  label: Text('Accepted'),
                  icon: Icon(Icons.check_circle),
                ),
                ButtonSegment(
                  value: 'rejected',
                  label: Text('Rejected'),
                  icon: Icon(Icons.cancel),
                ),
                ButtonSegment(
                  value: 'completed',
                  label: Text('Completed'),
                  icon: Icon(Icons.done_all),
                ),
              ],
              selected: {_filter},
              onSelectionChanged: (Set<String> selection) {
                setState(() {
                  _filter = selection.first;
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showAssignmentDetails(BuildContext context, assignment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Assignment ${assignment.id}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Driver: ${assignment.driverId}'),
            const SizedBox(height: 8),
            Text('Shipment: ${assignment.shipmentId}'),
            const SizedBox(height: 8),
            Text('Status: ${_getStatusText(assignment.status)}'),
            const SizedBox(height: 8),
            Text('Assigned: ${assignment.assignmentDate}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Pending';
      case 'accepted':
        return 'Accepted';
      case 'completed':
        return 'Completed';
      case 'rejected':
        return 'Rejected';
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return AppColors.warning;
      case 'accepted':
        return AppColors.info;
      case 'completed':
        return AppColors.success;
      case 'rejected':
        return Colors.grey;
      default:
        return AppColors.primary;
    }
  }

  void _showCreateAssignmentDialog(BuildContext context) {
    final assignmentProvider = context.read<AssignmentProvider>();
    final userProvider = context.read<UserProvider>();
    final shipmentProvider = context.read<ShipmentProvider>();
    
    String? selectedDriverId;
    String? selectedShipmentId;
    
    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final drivers = userProvider.users.where((u) => u.role == 'driver').toList();
          final shipments = shipmentProvider.shipments.where((s) => s.status == 'pending' || s.status == 'in_transit').toList();
          
          return AlertDialog(
            title: const Text('Create New Assignment'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Select Driver', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Choose a driver',
                    ),
                    value: selectedDriverId,
                    items: drivers.map((driver) => DropdownMenuItem(
                      value: driver.id,
                      child: Text(driver.name ?? driver.email),
                    )).toList(),
                    onChanged: (value) {
                      setDialogState(() {
                        selectedDriverId = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text('Select Shipment', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Choose a shipment',
                    ),
                    value: selectedShipmentId,
                    items: shipments.map((shipment) => DropdownMenuItem(
                      value: shipment.id,
                      child: Text('${shipment.id.substring(0, 8)}... - ${shipment.destinationAddress}'),
                    )).toList(),
                    onChanged: (value) {
                      setDialogState(() {
                        selectedShipmentId = value;
                      });
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: selectedDriverId != null && selectedShipmentId != null
                    ? () async {
                        // Generate a simple UUID
                        final uuid = '${DateTime.now().millisecondsSinceEpoch}-${DateTime.now().microsecond}';
                        final assignment = Assignment(
                          id: uuid,
                          shipmentId: selectedShipmentId!,
                          driverId: selectedDriverId!,
                          assignmentDate: DateTime.now(),
                          status: 'pending',
                          createdAt: DateTime.now(),
                        );
                        await assignmentProvider.add(assignment);
                        if (context.mounted) {
                          Navigator.pop(dialogContext);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Assignment created successfully')),
                          );
                        }
                      }
                    : null,
                child: const Text('Create'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showEditAssignmentDialog(BuildContext context, Assignment assignment) {
    final assignmentProvider = context.read<AssignmentProvider>();
    final userProvider = context.read<UserProvider>();
    final shipmentProvider = context.read<ShipmentProvider>();
    
    String? selectedDriverId = assignment.driverId;
    String? selectedShipmentId = assignment.shipmentId;
    String selectedStatus = assignment.status;
    
    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final drivers = userProvider.users.where((u) => u.role == 'driver').toList();
          final shipments = shipmentProvider.shipments.toList();
          
          return AlertDialog(
            title: const Text('Edit Assignment'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Driver', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                    value: selectedDriverId,
                    items: drivers.map((driver) => DropdownMenuItem(
                      value: driver.id,
                      child: Text(driver.name ?? driver.email),
                    )).toList(),
                    onChanged: (value) {
                      setDialogState(() {
                        selectedDriverId = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text('Shipment', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                    value: selectedShipmentId,
                    items: shipments.map((shipment) => DropdownMenuItem(
                      value: shipment.id,
                      child: Text('${shipment.id.substring(0, 8)}...'),
                    )).toList(),
                    onChanged: (value) {
                      setDialogState(() {
                        selectedShipmentId = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text('Status', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                    value: selectedStatus,
                    items: const [
                      DropdownMenuItem(value: 'pending', child: Text('Pending')),
                      DropdownMenuItem(value: 'accepted', child: Text('Accepted')),
                      DropdownMenuItem(value: 'rejected', child: Text('Rejected')),
                      DropdownMenuItem(value: 'completed', child: Text('Completed')),
                    ],
                    onChanged: (value) {
                      setDialogState(() {
                        selectedStatus = value ?? 'pending';
                      });
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () async {
                  final updatedAssignment = Assignment(
                    id: assignment.id,
                    shipmentId: selectedShipmentId ?? assignment.shipmentId,
                    driverId: selectedDriverId ?? assignment.driverId,
                    assignmentDate: assignment.assignmentDate,
                    status: selectedStatus,
                    createdAt: assignment.createdAt,
                  );
                  await assignmentProvider.updateAssignment(assignment.id, updatedAssignment);
                  if (context.mounted) {
                    Navigator.pop(dialogContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Assignment updated successfully')),
                    );
                  }
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Assignment assignment) {
    final assignmentProvider = context.read<AssignmentProvider>();
    
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Assignment'),
        content: Text('Are you sure you want to delete this assignment?\n\nDriver: ${assignment.driverId.substring(0, 8)}...\nShipment: ${assignment.shipmentId.substring(0, 8)}...'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await assignmentProvider.deleteAssignment(assignment.id);
              if (context.mounted) {
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Assignment deleted')),
                );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _updateAssignmentStatus(BuildContext context, Assignment assignment, String newStatus) async {
    final assignmentProvider = context.read<AssignmentProvider>();
    final updatedAssignment = Assignment(
      id: assignment.id,
      shipmentId: assignment.shipmentId,
      driverId: assignment.driverId,
      assignmentDate: assignment.assignmentDate,
      status: newStatus,
      createdAt: assignment.createdAt,
    );
    await assignmentProvider.updateAssignment(assignment.id, updatedAssignment);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Assignment status updated to ${_getStatusText(newStatus)}')),
      );
    }
  }
}
