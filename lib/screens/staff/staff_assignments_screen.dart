import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_spacing.dart';
import '../../models/assignment.dart';
import '../../models/shipment.dart';
import '../../models/user.dart';
import '../../providers/assignment_provider.dart';
import '../../providers/shipment_provider.dart';
import '../../providers/user_provider.dart';

class StaffAssignmentsScreen extends StatefulWidget {
  const StaffAssignmentsScreen({super.key});

  @override
  State<StaffAssignmentsScreen> createState() => _StaffAssignmentsScreenState();
}

class _StaffAssignmentsScreenState extends State<StaffAssignmentsScreen> {
  String _selectedStatus = 'all';
  final List<String> _statusOptions = ['all', 'pending', 'accepted', 'rejected', 'completed'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final assignmentProvider = Provider.of<AssignmentProvider>(context, listen: false);
    final shipmentProvider = Provider.of<ShipmentProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    
    await assignmentProvider.init();
    await shipmentProvider.init();
    await userProvider.init();
  }

  List<Assignment> _filterAssignments(List<Assignment> assignments) {
    if (_selectedStatus == 'all') {
      return assignments;
    }
    return assignments.where((assignment) => assignment.status == _selectedStatus).toList();
  }

  Shipment? _getShipmentById(String shipmentId, List<Shipment> shipments) {
    try {
      return shipments.firstWhere((s) => s.id == shipmentId);
    } catch (e) {
      return null;
    }
  }

  User? _getDriverById(String driverId, List<User> users) {
    try {
      return users.firstWhere((u) => u.id == driverId);
    } catch (e) {
      return null;
    }
  }

  void _showCreateAssignmentDialog() {
    final shipmentProvider = Provider.of<ShipmentProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    
    String? selectedShipmentId;
    String? selectedDriverId;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Create Assignment'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Select Shipment'),
                SizedBox(height: AppSpacing.xs),
                DropdownButtonFormField<String>(
                  value: selectedShipmentId,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Choose a shipment',
                  ),
                  items: shipmentProvider.shipments
                      .where((s) => s.status == 'pending')
                      .map((shipment) {
                    return DropdownMenuItem(
                      value: shipment.id,
                      child: Text(shipment.itemDescription),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setDialogState(() {
                      selectedShipmentId = value;
                    });
                  },
                ),
                SizedBox(height: AppSpacing.md),
                Text('Select Driver'),
                SizedBox(height: AppSpacing.xs),
                DropdownButtonFormField<String>(
                  value: selectedDriverId,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Choose a driver',
                  ),
                  items: userProvider.users
                      .where((u) => u.role == 'driver')
                      .map((driver) {
                    return DropdownMenuItem(
                      value: driver.id,
                      child: Text(driver.name ?? driver.email),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setDialogState(() {
                      selectedDriverId = value;
                    });
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (selectedShipmentId == null || selectedDriverId == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Please select both shipment and driver'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                  return;
                }

                final assignmentProvider = Provider.of<AssignmentProvider>(context, listen: false);
                final assignment = Assignment(
                  id: '', // Will be generated by Supabase
                  shipmentId: selectedShipmentId!,
                  driverId: selectedDriverId!,
                  assignmentDate: DateTime.now(),
                  status: 'pending',
                  createdAt: DateTime.now(),
                );

                await assignmentProvider.add(assignment);

                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Assignment created successfully'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              },
              child: Text('Create'),
            ),
          ],
        ),
      ),
    );
  }

  void _showUpdateStatusDialog(Assignment assignment) {
    String newStatus = assignment.status;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Update Assignment Status'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Current Status: ${assignment.status}'),
              SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                value: newStatus,
                decoration: InputDecoration(
                  labelText: 'New Status',
                  border: OutlineInputBorder(),
                ),
                items: ['pending', 'accepted', 'rejected', 'completed']
                    .map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(status.toUpperCase()),
                  );
                }).toList(),
                onChanged: (value) {
                  setDialogState(() {
                    newStatus = value!;
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final assignmentProvider = Provider.of<AssignmentProvider>(context, listen: false);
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
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Status updated successfully'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              },
              child: Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return AppColors.warning;
      case 'accepted':
        return AppColors.info;
      case 'rejected':
        return AppColors.error;
      case 'completed':
        return AppColors.success;
      default:
        return AppColors.textLight;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Staff Assignments'),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: _showCreateAssignmentDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          // Status Filter
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: DropdownButtonFormField<String>(
              value: _selectedStatus,
              decoration: InputDecoration(
                labelText: 'Filter by Status',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.md),
                ),
              ),
              items: _statusOptions.map((status) {
                return DropdownMenuItem(
                  value: status,
                  child: Text(status == 'all' ? 'All Statuses' : status.toUpperCase()),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedStatus = value!;
                });
              },
            ),
          ),

          // Assignments List
          Expanded(
            child: Consumer3<AssignmentProvider, ShipmentProvider, UserProvider>(
              builder: (context, assignmentProvider, shipmentProvider, userProvider, child) {
                if (assignmentProvider.isLoading || shipmentProvider.isLoading) {
                  return Center(child: CircularProgressIndicator());
                }

                final assignments = _filterAssignments(assignmentProvider.assignments);

                if (assignments.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.assignment_outlined,
                          size: 64,
                          color: AppColors.textLight,
                        ),
                        SizedBox(height: AppSpacing.md),
                        Text(
                          _selectedStatus == 'all'
                              ? 'No assignments found'
                              : 'No assignments with status: ${_selectedStatus.toUpperCase()}',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.textLight,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  itemCount: assignments.length,
                  itemBuilder: (context, index) {
                    final assignment = assignments[index];
                    final shipment = _getShipmentById(assignment.shipmentId, shipmentProvider.shipments);
                    final driver = _getDriverById(assignment.driverId, userProvider.users);

                    return Card(
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Assignment #${assignment.id.length > 8 ? assignment.id.substring(0, 8) : assignment.id}',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.sm,
                                    vertical: AppSpacing.xxs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getStatusColor(assignment.status).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(AppSpacing.sm),
                                    border: Border.all(
                                      color: _getStatusColor(assignment.status),
                                    ),
                                  ),
                                  child: Text(
                                    assignment.status.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: _getStatusColor(assignment.status),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: AppSpacing.sm),
                            if (shipment != null) ...[
                              Row(
                                children: [
                                  Icon(Icons.local_shipping, size: 16, color: AppColors.textLight),
                                  SizedBox(width: AppSpacing.xs),
                                  Expanded(
                                    child: Text(
                                      'Shipment: ${shipment.itemDescription}',
                                      style: TextStyle(color: AppColors.textLight),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: AppSpacing.xs),
                            ],
                            if (driver != null) ...[
                              Row(
                                children: [
                                  Icon(Icons.person, size: 16, color: AppColors.textLight),
                                  SizedBox(width: AppSpacing.xs),
                                  Expanded(
                                    child: Text(
                                      'Driver: ${driver.name ?? driver.email}',
                                      style: TextStyle(color: AppColors.textLight),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: AppSpacing.xs),
                            ],
                            Row(
                              children: [
                                Icon(Icons.calendar_today, size: 16, color: AppColors.textLight),
                                SizedBox(width: AppSpacing.xs),
                                Text(
                                  'Assigned: ${assignment.assignmentDate.day}/${assignment.assignmentDate.month}/${assignment.assignmentDate.year}',
                                  style: TextStyle(color: AppColors.textLight),
                                ),
                              ],
                            ),
                            SizedBox(height: AppSpacing.sm),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton.icon(
                                  onPressed: () => _showUpdateStatusDialog(assignment),
                                  icon: Icon(Icons.edit, size: 16),
                                  label: Text('Update Status'),
                                ),
                              ],
                            ),
                          ],
                        ),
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
}
