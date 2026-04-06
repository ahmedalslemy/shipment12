import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_spacing.dart';
import '../../providers/shipment_provider.dart';
import '../../models/shipment.dart';

/// Customer My Shipments Screen
/// View all shipments with filtering and sorting options.
class MyShipmentsScreen extends StatefulWidget {
  const MyShipmentsScreen({super.key});

  @override
  State<MyShipmentsScreen> createState() => _MyShipmentsScreenState();
}

class _MyShipmentsScreenState extends State<MyShipmentsScreen> {
  String _filter = 'all'; // all, active, delivered, cancelled
  String _sort = 'date_desc'; // date_desc, date_asc, status
  String _searchQuery = '';
  DateTime? _startDate;
  DateTime? _endDate;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ShipmentProvider>().init();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Shipments'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterDialog(),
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

                final filteredShipments = _filterShipments(shipmentProvider.shipments);

                if (filteredShipments.isEmpty) {
                  return const Center(
                    child: Text('No shipments found'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: filteredShipments.length,
                  itemBuilder: (context, index) {
                    final shipment = filteredShipments[index];
                    final status = shipment.status;

                    return Card(
                      margin: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _getStatusColor(status),
                          child: const Icon(Icons.local_shipping, color: Colors.white),
                        ),
                        title: Text('Shipment ${shipment.id}'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text('Status: $status'),
                            if (shipment.customerId != null)
                              Text('Customer: ${shipment.customerId}'),
                            Text('Warehouse: ${shipment.originWarehouseId ?? 'N/A'}'),
                            Text('Destination: ${shipment.destinationAddress}'),
                          ],
                        ),
                        trailing: Chip(
                          label: Text(status),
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

  List<Shipment> _filterShipments(List<Shipment> shipments) {
    List<Shipment> filtered;

    // Apply status filter
    switch (_filter) {
      case 'active':
        filtered = shipments.where((s) => s.status == 'in_transit' || s.status == 'pending').toList();
        break;
      case 'delivered':
        filtered = shipments.where((s) => s.status == 'delivered').toList();
        break;
      case 'cancelled':
        filtered = shipments.where((s) => s.status == 'cancelled').toList();
        break;
      default:
        filtered = List.from(shipments);
    }

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((s) =>
          s.id.toLowerCase().contains(query) ||
          s.destinationAddress.toLowerCase().contains(query) ||
          (s.itemDescription?.toLowerCase().contains(query) ?? false)
      ).toList();
    }

    // Apply date filter
    if (_startDate != null && _endDate != null) {
      filtered = filtered.where((s) {
        if (s.createdAt == null) return false;
        return s.createdAt!.isAfter(_startDate!.subtract(const Duration(days: 1))) &&
               s.createdAt!.isBefore(_endDate!.add(const Duration(days: 1)));
      }).toList();
    }

    // Apply sort
    filtered.sort((a, b) {
      switch (_sort) {
        case 'date_asc':
          return a.createdAt.compareTo(b.createdAt);
        case 'date_desc':
        default:
          return b.createdAt.compareTo(a.createdAt);
      }
    });

    return filtered;
  }

  Widget _buildFilterSection() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search shipments...',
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
          child: Column(
            children: [
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'all',
                    label: Text('All'),
                    icon: Icon(Icons.list),
                  ),
                  ButtonSegment(
                    value: 'active',
                    label: Text('Active'),
                    icon: Icon(Icons.local_shipping),
                  ),
                  ButtonSegment(
                    value: 'delivered',
                    label: Text('Delivered'),
                    icon: Icon(Icons.check_circle),
                  ),
                  ButtonSegment(
                    value: 'cancelled',
                    label: Text('Cancelled'),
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
              const SizedBox(height: AppSpacing.md),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'date_desc',
                    label: Text('Newest First'),
                    icon: Icon(Icons.arrow_downward),
                  ),
                  ButtonSegment(
                    value: 'date_asc',
                    label: Text('Oldest First'),
                    icon: Icon(Icons.arrow_upward),
                  ),
                ],
                selected: {_sort},
                onSelectionChanged: (Set<String> selection) {
                  setState(() {
                    _sort = selection.first;
                  });
                },
              ),
            ],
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

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return AppColors.warning; // Pending
      case 'in_transit':
        return AppColors.info; // In Transit
      case 'delivered':
        return AppColors.success; // Delivered
      case 'cancelled':
        return Colors.grey; // Cancelled
      default:
        return AppColors.primary;
    }
  }

  void _showShipmentDetails(BuildContext context, Shipment shipment) {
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
              Text('Volume: ${shipment.volume} m³'),
              const SizedBox(height: 8),
              Text('Destination: ${shipment.destinationAddress}'),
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

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Shipments'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.filter_list),
              title: const Text('Status'),
              onTap: () {
                _showStatusFilter();
              },
            ),
            ListTile(
              leading: const Icon(Icons.sort),
              title: const Text('Sort Order'),
              onTap: () {
                _showSortFilter();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showStatusFilter() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter by Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.pending),
              title: const Text('Pending'),
              onTap: () {
                setState(() => _filter = 'pending');
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.local_shipping),
              title: const Text('In Transit'),
              onTap: () {
                setState(() => _filter = 'in_transit');
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.check_circle),
              title: const Text('Delivered'),
              onTap: () {
                setState(() => _filter = 'delivered');
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showSortFilter() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sort Order'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.arrow_downward),
              title: const Text('Newest First'),
              onTap: () {
                setState(() => _sort = 'date_desc');
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.arrow_upward),
              title: const Text('Oldest First'),
              onTap: () {
                setState(() => _sort = 'date_asc');
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
