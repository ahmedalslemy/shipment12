import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_spacing.dart';
import '../../providers/shipment_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/warehouse_provider.dart';
import '../../providers/vehicle_provider.dart';
import '../../providers/assignment_provider.dart';
import '../../providers/invoice_provider.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  String _selectedPeriod = 'month';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeProviders();
    });
  }

  Future<void> _initializeProviders() async {
    await Future.wait([
      context.read<ShipmentProvider>().init(),
      context.read<UserProvider>().init(),
      context.read<WarehouseProvider>().init(),
      context.read<VehicleProvider>().init(),
      context.read<AssignmentProvider>().init(),
      context.read<InvoiceProvider>().init(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports & Analytics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () => _exportReport(),
            tooltip: 'Export Report',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPeriodSelector(),
            const SizedBox(height: AppSpacing.lg),
            _buildRevenueSection(),
            const SizedBox(height: AppSpacing.lg),
            _buildShipmentAnalyticsSection(),
            const SizedBox(height: AppSpacing.lg),
            _buildDriverPerformanceSection(),
            const SizedBox(height: AppSpacing.lg),
            _buildWarehouseUtilizationSection(),
            const SizedBox(height: AppSpacing.lg),
            _buildVehicleUtilizationSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Row(
      children: [
        const Text('Time Period: ', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(width: 8),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'week', label: Text('Week')),
            ButtonSegment(value: 'month', label: Text('Month')),
            ButtonSegment(value: 'year', label: Text('Year')),
          ],
          selected: {_selectedPeriod},
          onSelectionChanged: (Set<String> selection) {
            setState(() {
              _selectedPeriod = selection.first;
            });
          },
        ),
      ],
    );
  }

  Widget _buildRevenueSection() {
    return Consumer<InvoiceProvider>(
      builder: (context, invoiceProvider, child) {
        final totalRevenue = invoiceProvider.invoices.fold(0.0, (sum, i) => sum + i.totalAmount);
        final paidRevenue = invoiceProvider.invoices.where((i) => i.status == 'paid').fold(0.0, (sum, i) => sum + i.totalAmount);
        final pendingRevenue = invoiceProvider.invoices.where((i) => i.status == 'pending').fold(0.0, (sum, i) => sum + i.totalAmount);
        final overdueRevenue = invoiceProvider.invoices.where((i) => i.isOverdue).fold(0.0, (sum, i) => sum + i.totalAmount);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Revenue Overview', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(child: _buildRevenueCard('Total Revenue', '\$${totalRevenue.toStringAsFixed(2)}', Icons.account_balance, AppColors.primary)),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: _buildRevenueCard('Collected', '\$${paidRevenue.toStringAsFixed(2)}', Icons.check_circle, AppColors.success)),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(child: _buildRevenueCard('Pending', '\$${pendingRevenue.toStringAsFixed(2)}', Icons.pending, AppColors.warning)),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: _buildRevenueCard('Overdue', '\$${overdueRevenue.toStringAsFixed(2)}', Icons.warning, AppColors.error)),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildRevenueCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
            ],
          ),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildShipmentAnalyticsSection() {
    return Consumer<ShipmentProvider>(
      builder: (context, shipmentProvider, child) {
        final shipments = shipmentProvider.shipments;
        final totalShipments = shipments.length;
        final delivered = shipments.where((s) => s.status == 'delivered').length;
        final inTransit = shipments.where((s) => s.status == 'in_transit').length;
        final pending = shipments.where((s) => s.status == 'pending').length;
        final cancelled = shipments.where((s) => s.status == 'cancelled').length;

        final deliveryRate = totalShipments > 0 ? (delivered / totalShipments * 100) : 0.0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Shipment Analytics', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2))],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem('Total', totalShipments.toString(), AppColors.primary),
                      _buildStatItem('Delivered', delivered.toString(), AppColors.success),
                      _buildStatItem('In Transit', inTransit.toString(), AppColors.info),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem('Pending', pending.toString(), AppColors.warning),
                      _buildStatItem('Cancelled', cancelled.toString(), AppColors.error),
                      _buildStatItem('Delivery Rate', '${deliveryRate.toStringAsFixed(1)}%', AppColors.primary),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildProgressBar('Shipment Status Distribution', [
                    _ProgressSegment('Delivered', deliveryRate, AppColors.success),
                    _ProgressSegment('In Transit', totalShipments > 0 ? (inTransit / totalShipments * 100) : 0, AppColors.info),
                    _ProgressSegment('Pending', totalShipments > 0 ? (pending / totalShipments * 100) : 0, AppColors.warning),
                  ]),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
      ],
    );
  }

  Widget _buildProgressBar(String title, List<_ProgressSegment> segments) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: 24,
            child: Row(
              children: segments.map((s) {
                return Expanded(
                  flex: s.percentage.toInt().clamp(1, 100),
                  child: Container(color: s.color, child: Center(child: Text('${s.percentage.toInt()}%', style: const TextStyle(fontSize: 10, color: Colors.white)))),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 16,
          children: segments.map((s) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 12, height: 12, decoration: BoxDecoration(color: s.color, borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 4),
              Text(s.label, style: const TextStyle(fontSize: 12)),
            ],
          )).toList(),
        ),
      ],
    );
  }

  Widget _buildDriverPerformanceSection() {
    return Consumer2<AssignmentProvider, UserProvider>(
      builder: (context, assignmentProvider, userProvider, child) {
        final drivers = userProvider.users.where((u) => u.role == 'driver').toList();
        final assignments = assignmentProvider.assignments;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Driver Performance', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem('Total Drivers', drivers.length.toString(), AppColors.primary),
                      _buildStatItem('Active Assignments', assignments.where((a) => a.status == 'accepted').length.toString(), AppColors.info),
                      _buildStatItem('Completed', assignments.where((a) => a.status == 'completed').length.toString(), AppColors.success),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Top Performers', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ...drivers.take(3).map((driver) {
                    final driverAssignments = assignments.where((a) => a.driverId == driver.id).length;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(backgroundColor: AppColors.info, child: Text((driver.name ?? 'D')[0])),
                      title: Text(driver.name ?? driver.email),
                      subtitle: Text('$driverAssignments assignments'),
                      trailing: Text('${driverAssignments * 10}%', style: const TextStyle(fontWeight: FontWeight.bold)),
                    );
                  }),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildWarehouseUtilizationSection() {
    return Consumer<WarehouseProvider>(
      builder: (context, warehouseProvider, child) {
        final warehouses = warehouseProvider.warehouses;
        final totalCapacity = warehouses.fold(0, (sum, w) => sum + w.capacity);
        final totalOccupancy = warehouses.fold(0, (sum, w) => sum + w.currentOccupancy);
        final avgUtilization = warehouses.isNotEmpty ? (totalOccupancy / totalCapacity * 100) : 0.0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Warehouse Utilization', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2))],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem('Warehouses', warehouses.length.toString(), AppColors.primary),
                      _buildStatItem('Total Capacity', totalCapacity.toString(), AppColors.info),
                      _buildStatItem('Avg Utilization', '${avgUtilization.toStringAsFixed(1)}%', avgUtilization > 90 ? AppColors.error : AppColors.success),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: avgUtilization / 100,
                      backgroundColor: Colors.grey[300],
                      valueColor: AlwaysStoppedAnimation(avgUtilization > 90 ? AppColors.error : AppColors.success),
                      minHeight: 16,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...warehouses.take(3).map((warehouse) {
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(warehouse.name),
                      subtitle: LinearProgressIndicator(
                        value: warehouse.occupancyPercentage / 100,
                        backgroundColor: Colors.grey[300],
                        valueColor: AlwaysStoppedAnimation(warehouse.occupancyPercentage > 90 ? AppColors.error : AppColors.success),
                      ),
                      trailing: Text('${warehouse.occupancyPercentage.toStringAsFixed(1)}%'),
                    );
                  }),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildVehicleUtilizationSection() {
    return Consumer<VehicleProvider>(
      builder: (context, vehicleProvider, child) {
        final vehicles = vehicleProvider.vehicles;
        final available = vehicles.where((v) => v.status == 'available').length;
        final inUse = vehicles.where((v) => v.status == 'en_route').length;
        final maintenance = vehicles.where((v) => v.status == 'maintenance').length;
        final utilization = vehicles.isNotEmpty ? (inUse / vehicles.length * 100) : 0.0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Vehicle Fleet', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2))],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem('Total Vehicles', vehicles.length.toString(), AppColors.primary),
                      _buildStatItem('Available', available.toString(), AppColors.success),
                      _buildStatItem('In Use', inUse.toString(), AppColors.info),
                      _buildStatItem('Maintenance', maintenance.toString(), AppColors.warning),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildProgressBar('Fleet Status', [
                    _ProgressSegment('Available', vehicles.isNotEmpty ? (available / vehicles.length * 100) : 0, AppColors.success),
                    _ProgressSegment('In Use', vehicles.isNotEmpty ? (inUse / vehicles.length * 100) : 0, AppColors.info),
                    _ProgressSegment('Maintenance', vehicles.isNotEmpty ? (maintenance / vehicles.length * 100) : 0, AppColors.warning),
                  ]),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  void _exportReport() {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Report export feature coming soon')));
  }
}

class _ProgressSegment {
  final String label;
  final double percentage;
  final Color color;

  _ProgressSegment(this.label, this.percentage, this.color);
}