import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_spacing.dart';
import '../../providers/vehicle_provider.dart';
import '../../models/vehicle.dart';

/// Admin Vehicle Management Screen
/// View and manage all vehicles in the system.
class VehicleManagementScreen extends StatefulWidget {
  const VehicleManagementScreen({super.key});

  @override
  State<VehicleManagementScreen> createState() => _VehicleManagementScreenState();
}

class _VehicleManagementScreenState extends State<VehicleManagementScreen> {
  String _filter = 'all'; // all, available, in_use, maintenance, out_of_service

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VehicleProvider>().init();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vehicle Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddVehicleDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterSection(),
          Expanded(
            child: Consumer<VehicleProvider>(
              builder: (context, vehicleProvider, child) {
                if (vehicleProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (vehicleProvider.lastLocationError != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 48, color: Colors.red),
                        const SizedBox(height: 16),
                        Text('Error: ${vehicleProvider.lastLocationError}'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => vehicleProvider.init(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                if (vehicleProvider.vehicles.isEmpty && !vehicleProvider.isLoading) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.directions_car, size: 48, color: Colors.grey),
                        const SizedBox(height: 16),
                        const Text('No vehicles found'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => vehicleProvider.init(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                final vehicles = _filter == 'all'
                    ? vehicleProvider.vehicles
                    : _filterVehiclesByStatus(vehicleProvider.vehicles, _filter);

                if (vehicles.isEmpty) {
                  return const Center(
                    child: Text('No vehicles found'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: vehicles.length,
                  itemBuilder: (context, index) {
                    final vehicle = vehicles[index];
                    final status = vehicle.status;

                    return Card(
                      margin: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _getStatusColor(status),
                          child: Icon(Icons.local_shipping, color: Colors.white),
                        ),
                        title: Text('${vehicle.make} ${vehicle.model}'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text('Plate: ${vehicle.licensePlate}'),
                            Text('Status: ${_formatStatus(status)}'),
                          ],
                        ),
                        trailing: Chip(
                          label: Text(_formatStatus(status)),
                          backgroundColor: _getStatusColor(status),
                        ),
                        onTap: () {
                          _showVehicleDetails(context, vehicle);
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

  String _formatStatus(String status) {
    switch (status.toLowerCase()) {
      case 'available':
        return 'Available';
      case 'en_route':
        return 'En Route';
      case 'maintenance':
        return 'Maintenance';
      case 'out_of_service':
        return 'Out of Service';
      default:
        return status;
    }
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
                  value: 'available',
                  label: Text('Available'),
                  icon: Icon(Icons.check_circle),
                ),
                ButtonSegment(
                  value: 'in_use',
                  label: Text('En Route'),
                  icon: Icon(Icons.local_shipping),
                ),
                ButtonSegment(
                  value: 'maintenance',
                  label: Text('Maintenance'),
                  icon: Icon(Icons.build),
                ),
                ButtonSegment(
                  value: 'out_of_service',
                  label: Text('Out of Service'),
                  icon: Icon(Icons.block),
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

  void _showVehicleDetails(BuildContext context, vehicle) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${vehicle.make} ${vehicle.model}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('License Plate: ${vehicle.licensePlate}'),
            const SizedBox(height: 8),
            Text('Capacity: ${vehicle.capacity} kg'),
            const SizedBox(height: 8),
            Text('Status: ${_formatStatus(vehicle.status)}'),
            if (vehicle.driverId != null) ...[
              const SizedBox(height: 8),
              Text('Driver ID: ${vehicle.driverId?.substring(0, 8)}...'),
            ],
            if (vehicle.currentLocation != null) ...[
              const SizedBox(height: 8),
              Text('Location: ${vehicle.currentLocation}'),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _showEditVehicleDialog(context, vehicle);
            },
            child: const Text('Edit'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _showDeleteConfirmation(context, vehicle);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showEditVehicleDialog(BuildContext context, Vehicle vehicle) {
    final licenseController = TextEditingController(text: vehicle.licensePlate);
    final makeController = TextEditingController(text: vehicle.make);
    final modelController = TextEditingController(text: vehicle.model);
    final capacityController = TextEditingController(text: vehicle.capacity.toString());
    final locationController = TextEditingController(text: vehicle.currentLocation ?? '');
    String selectedStatus = vehicle.status;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Vehicle'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: licenseController,
                decoration: const InputDecoration(labelText: 'License Plate'),
              ),
              TextField(
                controller: makeController,
                decoration: const InputDecoration(labelText: 'Make'),
              ),
              TextField(
                controller: modelController,
                decoration: const InputDecoration(labelText: 'Model'),
              ),
              TextField(
                controller: capacityController,
                decoration: const InputDecoration(labelText: 'Capacity (kg)'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: locationController,
                decoration: const InputDecoration(labelText: 'Location'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedStatus,
                decoration: const InputDecoration(labelText: 'Status'),
                items: const [
                  DropdownMenuItem(value: 'available', child: Text('Available')),
                  DropdownMenuItem(value: 'en_route', child: Text('En Route')),
                  DropdownMenuItem(value: 'maintenance', child: Text('Maintenance')),
                  DropdownMenuItem(value: 'out_of_service', child: Text('Out of Service')),
                ],
                onChanged: (value) {
                  selectedStatus = value ?? vehicle.status;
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
          ElevatedButton(
            onPressed: () async {
              final updatedVehicle = Vehicle(
                id: vehicle.id,
                licensePlate: licenseController.text,
                make: makeController.text,
                model: modelController.text,
                capacity: int.tryParse(capacityController.text) ?? vehicle.capacity,
                currentLocation: locationController.text.isEmpty ? 'Unknown' : locationController.text,
                status: selectedStatus,
                createdAt: vehicle.createdAt,
              );

              try {
                await context.read<VehicleProvider>().updateVehicle(updatedVehicle);
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Vehicle updated successfully')),
                  );
                }
              } catch (e) {
                if (dialogContext.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to update: $e')),
                  );
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Vehicle vehicle) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Vehicle'),
        content: Text('Are you sure you want to delete ${vehicle.make} ${vehicle.model} (${vehicle.licensePlate})?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await context.read<VehicleProvider>().deleteVehicle(vehicle.id);
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Vehicle deleted')),
                  );
                }
              } catch (e) {
                if (dialogContext.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to delete: $e')),
                  );
                }
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  List<Vehicle> _filterVehiclesByStatus(List<Vehicle> vehicles, String filter) {
    switch (filter) {
      case 'available':
        return vehicles.where((v) => v.status.toLowerCase() == 'available').toList();
      case 'in_use':
        return vehicles.where((v) => v.status.toLowerCase() == 'en_route').toList();
      case 'maintenance':
        return vehicles.where((v) => v.status.toLowerCase() == 'maintenance').toList();
      case 'out_of_service':
        return vehicles.where((v) => v.status.toLowerCase() == 'out_of_service').toList();
      default:
        return vehicles;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'available':
        return AppColors.success;
      case 'en_route':
        return AppColors.info;
      case 'maintenance':
        return AppColors.warning;
      case 'out_of_service':
        return Colors.grey;
      default:
        return AppColors.primary;
    }
  }

  void _showAddVehicleDialog(BuildContext context) {
    final licensePlateController = TextEditingController();
    final makeController = TextEditingController();
    final modelController = TextEditingController();
    final capacityController = TextEditingController();
    final locationController = TextEditingController();
    String selectedStatus = 'available';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Vehicle'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: licensePlateController,
                decoration: const InputDecoration(labelText: 'License Plate *'),
              ),
              TextField(
                controller: makeController,
                decoration: const InputDecoration(labelText: 'Make *'),
              ),
              TextField(
                controller: modelController,
                decoration: const InputDecoration(labelText: 'Model *'),
              ),
              TextField(
                controller: capacityController,
                decoration: const InputDecoration(labelText: 'Capacity (kg) *'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: locationController,
                decoration: const InputDecoration(labelText: 'Current Location'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedStatus,
                decoration: const InputDecoration(labelText: 'Status'),
                items: const [
                  DropdownMenuItem(value: 'available', child: Text('Available')),
                  DropdownMenuItem(value: 'en_route', child: Text('En Route')),
                  DropdownMenuItem(value: 'maintenance', child: Text('Maintenance')),
                  DropdownMenuItem(value: 'out_of_service', child: Text('Out of Service')),
                ],
                onChanged: (value) {
                  selectedStatus = value ?? 'available';
                },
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
              if (licensePlateController.text.isEmpty || 
                  makeController.text.isEmpty || 
                  modelController.text.isEmpty ||
                  capacityController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please fill all required fields')),
                );
                return;
              }

              final vehicle = Vehicle(
                id: '',
                licensePlate: licensePlateController.text,
                make: makeController.text,
                model: modelController.text,
                capacity: int.tryParse(capacityController.text) ?? 0,
                currentLocation: locationController.text.isEmpty ? 'Unknown' : locationController.text,
                status: selectedStatus,
                createdAt: DateTime.now(),
              );

              try {
                await context.read<VehicleProvider>().add(vehicle);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Vehicle added successfully')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to add vehicle: $e')),
                  );
                }
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
