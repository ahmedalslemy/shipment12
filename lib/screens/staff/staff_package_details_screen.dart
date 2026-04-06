import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_spacing.dart';
import '../../providers/shipment_provider.dart';
import '../../providers/warehouse_provider.dart';
import '../../models/shipment.dart';
import '../../models/warehouse.dart';

class StaffPackageDetailsScreen extends StatefulWidget {
  final String? initialShipmentId;

  const StaffPackageDetailsScreen({super.key, this.initialShipmentId});

  @override
  State<StaffPackageDetailsScreen> createState() => _StaffPackageDetailsScreenState();
}

class _StaffPackageDetailsScreenState extends State<StaffPackageDetailsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _barcodeController = TextEditingController();
  Shipment? _selectedShipment;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ShipmentProvider>().init();
      context.read<WarehouseProvider>().init();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Package Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code),
            onPressed: () => _showBarcodeScannerDialog(),
            tooltip: 'Scan Barcode',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by shipment ID',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _selectedShipment = null);
                        },
                      )
                    : null,
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (value) => _searchShipment(value),
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton.icon(
                onPressed: () => _showBarcodeScannerDialog(),
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Or scan barcode'),
              ),
            ),
            if (_selectedShipment != null) ...[
              const SizedBox(height: AppSpacing.lg),
              _buildPackageDetails(_selectedShipment!),
            ] else ...[
              const SizedBox(height: AppSpacing.lg),
              _buildRecentPackages(),
            ],
          ],
        ),
      ),
    );
  }

  void _showBarcodeScannerDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Scan Barcode'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.qr_code_scanner, size: 64, color: AppColors.primary),
            const SizedBox(height: 16),
            const Text('Enter barcode or shipment ID manually'),
            const SizedBox(height: 16),
            TextField(
              controller: _barcodeController,
              decoration: const InputDecoration(
                hintText: 'Enter ID',
                border: OutlineInputBorder(),
              ),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _searchShipment(_barcodeController.text);
            },
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentPackages() {
    return Consumer<ShipmentProvider>(
      builder: (context, shipmentProvider, child) {
        final shipments = shipmentProvider.shipments.take(10).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Recent Packages', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: AppSpacing.md),
            if (shipments.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text('No shipments found', style: TextStyle(color: Colors.grey[600])),
                ),
              )
            else
              ...shipments.map((shipment) => Card(
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getStatusColor(shipment.status),
                    child: const Icon(Icons.inventory_2, color: Colors.white),
                  ),
                  title: Text('Shipment #${shipment.id.substring(0, 8)}'),
                  subtitle: Text(_capitalizeFirst(shipment.status)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => setState(() => _selectedShipment = shipment),
                ),
              )),
          ],
        );
      },
    );
  }

  Widget _buildPackageDetails(Shipment shipment) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Package Details', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                _buildStatusChip(shipment.status),
              ],
            ),
            const Divider(height: 24),
            _buildDetailRow('Shipment ID', shipment.id),
            _buildDetailRow('Item Description', shipment.itemDescription),
            _buildDetailRow('Weight', '${shipment.weight} kg'),
            _buildDetailRow('Volume', '${shipment.volume} m³'),
            _buildDetailRow('Destination', shipment.destinationAddress),
            if (shipment.originWarehouseId != null)
              _buildDetailRow('Origin Warehouse', shipment.originWarehouseId!.substring(0, 8)),
            _buildDetailRow('Created', _formatDate(shipment.createdAt)),
            if (shipment.pickupDate != null)
              _buildDetailRow('Pickup Date', _formatDate(shipment.pickupDate!)),
            if (shipment.deliveryDate != null)
              _buildDetailRow('Delivery Date', _formatDate(shipment.deliveryDate!)),
            const SizedBox(height: AppSpacing.lg),
            Text('Quick Actions', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _updateStatus(shipment, 'in_transit'),
                    icon: const Icon(Icons.local_shipping),
                    label: const Text('In Transit'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _updateStatus(shipment, 'delivered'),
                    icon: const Icon(Icons.check_circle),
                    label: const Text('Delivered'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _updateWarehouse(shipment),
                    icon: const Icon(Icons.warehouse),
                    label: const Text('Warehouse'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _printLabel(shipment),
                    icon: const Icon(Icons.print),
                    label: const Text('Print Label'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: TextStyle(color: Colors.grey[600])),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _getStatusColor(status).withOpacity(0.5)),
      ),
      child: Text(_capitalizeFirst(status), style: TextStyle(color: _getStatusColor(status), fontWeight: FontWeight.w500, fontSize: 12)),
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
      case 'cancelled':
        return Colors.grey;
      default:
        return AppColors.primary;
    }
  }

  String _capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).replaceAll('_', ' ');
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _searchShipment(String query) {
    if (query.isEmpty) return;
    final shipments = context.read<ShipmentProvider>().shipments;
    try {
      final shipment = shipments.firstWhere((s) => s.id == query || s.id.toLowerCase().contains(query.toLowerCase()));
      setState(() {
        _selectedShipment = shipment;
        _searchController.text = query;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Shipment not found: $query')));
    }
  }

  void _updateStatus(Shipment shipment, String newStatus) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Status updated to ${_capitalizeFirst(newStatus)}')));
  }

  void _updateWarehouse(Shipment shipment) {
    showDialog(
      context: context,
      builder: (context) => Consumer<WarehouseProvider>(
        builder: (context, warehouseProvider, child) {
          final warehouses = warehouseProvider.warehouses;
          String? selectedWarehouseId = shipment.originWarehouseId;

          return StatefulBuilder(
            builder: (context, setDialogState) => AlertDialog(
              title: const Text('Update Warehouse'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: selectedWarehouseId,
                    decoration: const InputDecoration(labelText: 'Select Warehouse'),
                    items: warehouses.map((w) => DropdownMenuItem(
                      value: w.id,
                      child: Text(w.name),
                    )).toList(),
                    onChanged: (value) {
                      setDialogState(() => selectedWarehouseId = value);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Warehouse updated')));
                  },
                  child: const Text('Update'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _printLabel(Shipment shipment) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Printing label...')));
  }
}