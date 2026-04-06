import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_spacing.dart';
import '../../providers/shipment_provider.dart';
import '../../models/shipment.dart';
import '../../providers/warehouse_provider.dart';
import '../../providers/user_provider.dart';

/// Admin Shipments Screen
/// View and manage all shipments in the system.
class AdminShipmentsScreen extends StatefulWidget {
  const AdminShipmentsScreen({super.key});

  @override
  State<AdminShipmentsScreen> createState() => _AdminShipmentsScreenState();
}

class _AdminShipmentsScreenState extends State<AdminShipmentsScreen> {
  String _filter = 'all';
  String _searchQuery = '';
  DateTime? _startDate;
  DateTime? _endDate;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeProviders();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _initializeProviders() async {
    await Future.wait([
      context.read<ShipmentProvider>().init(),
      context.read<WarehouseProvider>().init(),
      context.read<UserProvider>().init(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Shipments'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddShipmentDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterSection(),
          Expanded(
            child: Consumer<ShipmentProvider>(
              builder: (context, shipmentProvider, child) {
                if (shipmentProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (shipmentProvider.lastStatusError != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 48, color: Colors.red),
                        const SizedBox(height: 16),
                        Text('Error: ${shipmentProvider.lastStatusError}'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => shipmentProvider.init(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                final allShipments = shipmentProvider.shipments;
                final shipments = _filterShipments(allShipments);

                if (shipments.isEmpty) {
                  return const Center(
                    child: Text('No shipments found'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: shipments.length,
                  itemBuilder: (context, index) {
                    final shipment = shipments[index];
                    final status = shipment.status;

                    return Card(
                      margin: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _getStatusColor(status),
                          child: Icon(Icons.local_shipping, color: Colors.white),
                        ),
                        title: Text('Shipment ${shipment.id.substring(0, 8)}...'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text('Status: ${_formatStatus(status)}'),
                            if (shipment.customerId != null)
                              Text('Customer: ${shipment.customerId?.substring(0, 8) ?? 'N/A'}...'),
                            Text('Warehouse: ${shipment.originWarehouseId?.substring(0, 8) ?? 'N/A'}...'),
                            Text('Destination: ${_truncateAddress(shipment.destinationAddress)}'),
                          ],
                        ),
                        trailing: Chip(
                          label: Text(_formatStatus(status)),
                          backgroundColor: _getStatusColor(status),
                        ),
                        onTap: () {
                          _showShipmentDetails(context, shipment);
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
      case 'pending':
        return 'Pending';
      case 'in_transit':
        return 'In Transit';
      case 'delivered':
        return 'Delivered';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status;
    }
  }

  String _truncateAddress(String address) {
    if (address.length > 25) {
      return '${address.substring(0, 25)}...';
    }
    return address;
  }

  Widget _buildFilterSection() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search by ID or destination...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                        });
                      },
                    )
                  : null,
              border: const OutlineInputBorder(),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _selectDateRange(context),
                  icon: const Icon(Icons.date_range),
                  label: Text(_startDate != null && _endDate != null
                      ? '${_formatDate(_startDate!)} - ${_formatDate(_endDate!)}'
                      : 'Filter by Date'),
                ),
              ),
              if (_startDate != null) ...[
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _startDate = null;
                      _endDate = null;
                    });
                  },
                  icon: const Icon(Icons.clear),
                  tooltip: 'Clear date filter',
                ),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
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
                  value: 'in_transit',
                  label: Text('In Transit'),
                  icon: Icon(Icons.local_shipping),
                ),
                ButtonSegment(
                  value: 'delivered',
                  label: Text('Delivered'),
                  icon: Icon(Icons.check_circle),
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
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2023),
      lastDate: DateTime.now(),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
    );
    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  List<Shipment> _filterShipments(List<Shipment> shipments) {
    var filtered = shipments;

    if (_filter != 'all') {
      filtered = filtered.where((s) => s.status == _filter).toList();
    }

    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((s) =>
          s.id.toLowerCase().contains(query) ||
          s.destinationAddress.toLowerCase().contains(query) ||
          (s.itemDescription?.toLowerCase().contains(query) ?? false)
      ).toList();
    }

    if (_startDate != null && _endDate != null) {
      filtered = filtered.where((s) {
        if (s.createdAt == null) return false;
        return s.createdAt!.isAfter(_startDate!.subtract(const Duration(days: 1))) &&
               s.createdAt!.isBefore(_endDate!.add(const Duration(days: 1)));
      }).toList();
    }

    return filtered;
  }

  void _showShipmentDetails(BuildContext context, shipment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Shipment ${shipment.id}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Status: ${shipment.status}'),
              const SizedBox(height: 8),
              Text('Item: ${shipment.itemDescription}'),
              const SizedBox(height: 8),
              Text('Weight: ${shipment.weight} kg'),
              const SizedBox(height: 8),
              Text('Destination: ${shipment.destinationAddress}'),
              if (shipment.customerId != null) ...[
                const SizedBox(height: 8),
                Text('Customer: ${shipment.customerId}'),
              ],
              if (shipment.driverId != null) ...[
                const SizedBox(height: 8),
                Text('Driver: ${shipment.driverId}'),
              ],
              if (shipment.originWarehouseId != null) ...[
                const SizedBox(height: 8),
                Text('Warehouse: ${shipment.originWarehouseId}'),
              ],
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

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return AppColors.warning;
      case 'in_transit':
        return AppColors.info;
      case 'delivered':
        return AppColors.success;
      case 'completed':
        return AppColors.primary;
      default:
        return AppColors.primary;
    }
  }

  void _showAddShipmentDialog(BuildContext context) {
    final destinationController = TextEditingController();
    final itemController = TextEditingController();
    final weightController = TextEditingController();
    final volumeController = TextEditingController();
    String? selectedWarehouseId;
    String selectedStatus = 'pending';

    showDialog(
      context: context,
      builder: (dialogContext) => Consumer2<WarehouseProvider, UserProvider>(
        builder: (context, warehouseProvider, userProvider, child) {
          final warehouses = warehouseProvider.warehouses;
          final customers = userProvider.users.where((u) => u.role == 'customer').toList();

          return AlertDialog(
            title: const Text('Create New Shipment'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: destinationController,
                    decoration: const InputDecoration(labelText: 'Destination Address *'),
                  ),
                  TextField(
                    controller: itemController,
                    decoration: const InputDecoration(labelText: 'Item Description *'),
                  ),
                  TextField(
                    controller: weightController,
                    decoration: const InputDecoration(labelText: 'Weight (kg) *'),
                    keyboardType: TextInputType.number,
                  ),
                  TextField(
                    controller: volumeController,
                    decoration: const InputDecoration(labelText: 'Volume (m³) *'),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),
                  if (warehouses.isNotEmpty) ...[
                    DropdownButtonFormField<String>(
                      value: selectedWarehouseId,
                      decoration: const InputDecoration(labelText: 'Origin Warehouse'),
                      items: warehouses.map((w) => DropdownMenuItem(
                        value: w.id,
                        child: Text(w.name),
                      )).toList(),
                      onChanged: (value) {
                        selectedWarehouseId = value;
                      },
                    ),
                  ],
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: selectedStatus,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: const [
                      DropdownMenuItem(value: 'pending', child: Text('Pending')),
                      DropdownMenuItem(value: 'in_transit', child: Text('In Transit')),
                      DropdownMenuItem(value: 'delivered', child: Text('Delivered')),
                    ],
                    onChanged: (value) {
                      selectedStatus = value ?? 'pending';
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
                  if (destinationController.text.isEmpty || 
                      itemController.text.isEmpty ||
                      weightController.text.isEmpty ||
                      volumeController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please fill all required fields')),
                    );
                    return;
                  }

                  final shipment = Shipment(
                    id: '',
                    destinationAddress: destinationController.text,
                    status: selectedStatus,
                    itemDescription: itemController.text,
                    weight: double.tryParse(weightController.text) ?? 0,
                    volume: double.tryParse(volumeController.text) ?? 0,
                    originWarehouseId: selectedWarehouseId,
                    createdAt: DateTime.now(),
                  );

                  try {
                    final shipmentProvider = context.read<ShipmentProvider>();
                    await shipmentProvider.add(shipment);
                    if (dialogContext.mounted) {
                      Navigator.pop(dialogContext);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Shipment created successfully')),
                      );
                    }
                  } catch (e) {
                    if (dialogContext.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to create shipment: $e')),
                      );
                    }
                  }
                },
                child: const Text('Create'),
              ),
            ],
          );
        },
      ),
    );
  }
}
