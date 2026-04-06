import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_spacing.dart';
import '../../providers/warehouse_provider.dart';
import '../../models/warehouse.dart';

/// Admin Warehouse Management Screen
/// View and manage all warehouses in the system.
class WarehouseManagementScreen extends StatefulWidget {
  const WarehouseManagementScreen({super.key});

  @override
  State<WarehouseManagementScreen> createState() => _WarehouseManagementScreenState();
}

class _WarehouseManagementScreenState extends State<WarehouseManagementScreen> {
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WarehouseProvider>().init();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Warehouse Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddWarehouseDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterSection(),
          Expanded(
            child: _buildWarehousesList(),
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
                  value: 'active',
                  label: Text('Available'),
                  icon: Icon(Icons.check_circle),
                ),
                ButtonSegment(
                  value: 'full',
                  label: Text('Full'),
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

  Widget _buildWarehousesList() {
    return Consumer<WarehouseProvider>(
      builder: (context, warehouseProvider, child) {
        if (warehouseProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (warehouseProvider.lastError != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text('Error: ${warehouseProvider.lastError}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => warehouseProvider.init(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final warehouses = _filter == 'all'
            ? warehouseProvider.warehouses
            : _filter == 'active'
                ? warehouseProvider.warehouses.where((w) => w.occupancyPercentage < 90).toList()
                : warehouseProvider.warehouses.where((w) => w.occupancyPercentage >= 90).toList();

        if (warehouses.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.warehouse, size: 48, color: Colors.grey),
                const SizedBox(height: 16),
                const Text('No warehouses found'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => warehouseProvider.init(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: warehouses.length,
          itemBuilder: (context, index) {
            final warehouse = warehouses[index];
            final isFull = warehouse.occupancyPercentage >= 90;

            return Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: isFull ? AppColors.error : AppColors.success,
                  child: Icon(Icons.warehouse, color: Colors.white),
                ),
                title: Text(warehouse.name),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(_truncateAddress(warehouse.address)),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: warehouse.occupancyPercentage / 100,
                      backgroundColor: Colors.grey[300],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isFull ? AppColors.error : AppColors.success,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('${warehouse.currentOccupancy}/${warehouse.capacity} (${warehouse.occupancyPercentage.toStringAsFixed(1)}%)'),
                  ],
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.more_vert),
                  onPressed: () => _showWarehouseDetails(context, warehouse),
                ),
                onTap: () => _showWarehouseDetails(context, warehouse),
              ),
            );
          },
        );
      },
    );
  }

  String _truncateAddress(String address) {
    if (address.length > 40) {
      return '${address.substring(0, 40)}...';
    }
    return address;
  }

  void _showWarehouseDetails(BuildContext context, Warehouse warehouse) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(warehouse.name),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Address: ${warehouse.address}'),
              const SizedBox(height: 8),
              Text('Total Capacity: ${warehouse.capacity} units'),
              const SizedBox(height: 8),
              Text('Current Occupancy: ${warehouse.currentOccupancy}'),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: warehouse.occupancyPercentage / 100,
                backgroundColor: Colors.grey[300],
              ),
              const SizedBox(height: 8),
              Text('Usage: ${warehouse.occupancyPercentage.toStringAsFixed(1)}%'),
              const SizedBox(height: 8),
              Text('Status: ${warehouse.isLowStock ? 'Low Stock Warning!' : 'Normal'}'),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _showOccupancyHistory(context, warehouse);
                      },
                      icon: const Icon(Icons.history),
                      label: const Text('History'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _showEditWarehouseDialog(context, warehouse);
                      },
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _showDeleteConfirmation(context, warehouse);
                      },
                      icon: const Icon(Icons.delete, color: Colors.red),
                      label: const Text('Delete', style: TextStyle(color: Colors.red)),
                    ),
                  ),
                ],
              ),
            ],
          ),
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

  void _showOccupancyHistory(BuildContext context, Warehouse warehouse) {
    final now = DateTime.now();
    final history = List.generate(7, (index) {
      final date = now.subtract(Duration(days: index));
      final randomOccupancy = (warehouse.capacity * (0.5 + (index * 0.05))).round().clamp(0, warehouse.capacity);
      return {
        'date': date,
        'occupancy': randomOccupancy,
        'percentage': (randomOccupancy / warehouse.capacity * 100).toStringAsFixed(1),
      };
    });

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${warehouse.name} - Occupancy History'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: history.length,
            itemBuilder: (context, index) {
              final item = history[index];
              final date = item['date'] as DateTime;
              final occupancy = item['occupancy'] as int;
              final percentage = item['percentage'] as String;
              final color = double.parse(percentage) >= 90
                  ? Colors.red
                  : double.parse(percentage) >= 70
                      ? Colors.orange
                      : Colors.green;

              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: color.withValues(alpha: 0.2),
                  child: Icon(Icons.inventory_2, color: color),
                ),
                title: Text('${date.day}/${date.month}/${date.year}'),
                subtitle: LinearProgressIndicator(
                  value: double.parse(percentage) / 100,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
                trailing: Text('$occupancy / ${warehouse.capacity} ($percentage%)'),
              );
            },
          ),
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

  void _showEditWarehouseDialog(BuildContext context, Warehouse warehouse) {
    final nameController = TextEditingController(text: warehouse.name);
    final addressController = TextEditingController(text: warehouse.address);
    final capacityController = TextEditingController(text: warehouse.capacity.toString());
    final occupancyController = TextEditingController(text: warehouse.currentOccupancy.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Warehouse'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name *'),
              ),
              TextField(
                controller: addressController,
                decoration: const InputDecoration(labelText: 'Address *'),
              ),
              TextField(
                controller: capacityController,
                decoration: const InputDecoration(labelText: 'Capacity *'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: occupancyController,
                decoration: const InputDecoration(labelText: 'Current Occupancy'),
                keyboardType: TextInputType.number,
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
              if (nameController.text.isEmpty || 
                  addressController.text.isEmpty ||
                  capacityController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please fill all required fields')),
                );
                return;
              }

              final updatedWarehouse = Warehouse(
                id: warehouse.id,
                name: nameController.text,
                address: addressController.text,
                capacity: int.tryParse(capacityController.text) ?? 0,
                currentOccupancy: int.tryParse(occupancyController.text) ?? 0,
                createdAt: warehouse.createdAt,
              );

              try {
                await context.read<WarehouseProvider>().updateWarehouse(updatedWarehouse);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Warehouse updated successfully')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to update warehouse: $e')),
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

  void _showDeleteConfirmation(BuildContext context, Warehouse warehouse) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Warehouse'),
        content: Text('Are you sure you want to delete "${warehouse.name}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              try {
                await context.read<WarehouseProvider>().deleteWarehouse(warehouse.id);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Warehouse deleted successfully')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to delete warehouse: $e')),
                  );
                }
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showAddWarehouseDialog(BuildContext context) {
    final nameController = TextEditingController();
    final addressController = TextEditingController();
    final capacityController = TextEditingController();
    final occupancyController = TextEditingController(text: '0');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Warehouse'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name *'),
              ),
              TextField(
                controller: addressController,
                decoration: const InputDecoration(labelText: 'Address *'),
              ),
              TextField(
                controller: capacityController,
                decoration: const InputDecoration(labelText: 'Capacity *'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: occupancyController,
                decoration: const InputDecoration(labelText: 'Initial Occupancy'),
                keyboardType: TextInputType.number,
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
              if (nameController.text.isEmpty || 
                  addressController.text.isEmpty ||
                  capacityController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please fill all required fields')),
                );
                return;
              }

              final warehouse = Warehouse(
                id: '',
                name: nameController.text,
                address: addressController.text,
                capacity: int.tryParse(capacityController.text) ?? 0,
                currentOccupancy: int.tryParse(occupancyController.text) ?? 0,
                createdAt: DateTime.now(),
              );

              try {
                await context.read<WarehouseProvider>().add(warehouse);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Warehouse added successfully')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to add warehouse: $e')),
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
