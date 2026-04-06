import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_spacing.dart';
import '../../models/warehouse.dart';
import '../../providers/warehouse_provider.dart';

class WarehouseInventoryScreen extends StatefulWidget {
  const WarehouseInventoryScreen({super.key});

  @override
  State<WarehouseInventoryScreen> createState() => _WarehouseInventoryScreenState();
}

class _WarehouseInventoryScreenState extends State<WarehouseInventoryScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadWarehouses();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadWarehouses() async {
    // Use addPostFrameCallback to ensure initialization happens after build phase
    // This prevents the "setState() or markNeedsBuild() called during build" error
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final warehouseProvider = Provider.of<WarehouseProvider>(context, listen: false);
      await warehouseProvider.init();
    });
  }

  List<Warehouse> _filterWarehouses(List<Warehouse> warehouses) {
    if (_searchQuery.isEmpty) {
      return warehouses;
    }
    return warehouses.where((warehouse) {
      return warehouse.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          warehouse.address.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  void _showUpdateOccupancyDialog(Warehouse warehouse) {
    final occupancyController = TextEditingController(
      text: warehouse.currentOccupancy.toString(),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Update Occupancy'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Warehouse: ${warehouse.name}'),
            SizedBox(height: AppSpacing.sm),
            Text('Capacity: ${warehouse.capacity}'),
            SizedBox(height: AppSpacing.md),
            TextField(
              controller: occupancyController,
              decoration: InputDecoration(
                labelText: 'Current Occupancy',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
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
              final newOccupancy = int.tryParse(occupancyController.text);
              if (newOccupancy != null) {
                if (newOccupancy > warehouse.capacity) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Occupancy cannot exceed capacity'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                  return;
                }

                final warehouseProvider = Provider.of<WarehouseProvider>(context, listen: false);
                await warehouseProvider.updateWarehouseOccupancy(
                  warehouse.id,
                  newOccupancy,
                );

                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Occupancy updated successfully'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              }
            },
            child: Text('Update'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Warehouse Inventory'),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search warehouses',
                prefixIcon: Icon(Icons.search, color: AppColors.primary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.md),
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),

          // Warehouse List
          Expanded(
            child: Consumer<WarehouseProvider>(
              builder: (context, warehouseProvider, child) {
                if (warehouseProvider.isLoading) {
                  return Center(child: CircularProgressIndicator());
                }

                final warehouses = _filterWarehouses(warehouseProvider.warehouses);

                if (warehouses.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.warehouse_outlined,
                          size: 64,
                          color: AppColors.textLight,
                        ),
                        SizedBox(height: AppSpacing.md),
                        Text(
                          _searchQuery.isEmpty
                              ? 'No warehouses found'
                              : 'No warehouses match your search',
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
                  itemCount: warehouses.length,
                  itemBuilder: (context, index) {
                    final warehouse = warehouses[index];
                    final occupancyPercentage = warehouse.capacity > 0
                        ? (warehouse.currentOccupancy / warehouse.capacity * 100).toInt()
                        : 0;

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
                                    warehouse.name,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(Icons.edit, color: AppColors.primary),
                                  onPressed: () => _showUpdateOccupancyDialog(warehouse),
                                ),
                              ],
                            ),
                            SizedBox(height: AppSpacing.xs),
                            Row(
                              children: [
                                Icon(Icons.location_on, size: 16, color: AppColors.textLight),
                                SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: Text(
                                    warehouse.address,
                                    style: TextStyle(color: AppColors.textLight),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: AppSpacing.sm),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Capacity',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textLight,
                                      ),
                                    ),
                                    Text(
                                      '${warehouse.capacity}',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Current Occupancy',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textLight,
                                      ),
                                    ),
                                    Text(
                                      '${warehouse.currentOccupancy}',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Utilization',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textLight,
                                      ),
                                    ),
                                    Text(
                                      '$occupancyPercentage%',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: occupancyPercentage > 80
                                            ? AppColors.error
                                            : occupancyPercentage > 50
                                                ? AppColors.warning
                                                : AppColors.success,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            SizedBox(height: AppSpacing.sm),
                            LinearProgressIndicator(
                              value: warehouse.capacity > 0
                                  ? warehouse.currentOccupancy / warehouse.capacity
                                  : 0,
                              backgroundColor: Colors.grey[300],
                              valueColor: AlwaysStoppedAnimation<Color>(
                                occupancyPercentage > 80
                                    ? AppColors.error
                                    : occupancyPercentage > 50
                                        ? AppColors.warning
                                        : AppColors.success,
                              ),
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
