import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_spacing.dart';
import '../../constants/app_routes.dart';
import '../../providers/auth_provider.dart';
import '../../providers/shipment_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/warehouse_provider.dart';
import '../../providers/assignment_provider.dart';
import '../../providers/vehicle_provider.dart';
import '../../providers/invoice_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/route_map_widget.dart';
import '../../widgets/common/live_location_indicator.dart';

/// Admin Dashboard Screen
/// Main admin panel with statistics, quick actions, and navigation to management screens.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeProviders();
    });
  }

  Future<void> _initializeProviders() async {
    final shipmentProvider = context.read<ShipmentProvider>();
    final userProvider = context.read<UserProvider>();
    final warehouseProvider = context.read<WarehouseProvider>();
    final assignmentProvider = context.read<AssignmentProvider>();
    final invoiceProvider = context.read<InvoiceProvider>();
    
    await Future.wait([
      shipmentProvider.init(),
      userProvider.init(),
      warehouseProvider.init(),
      assignmentProvider.init(),
      invoiceProvider.init(),
    ]);
  }

  final List<Widget> _bottomNavItems = const [
    NavigationDestination(icon: Icon(Icons.dashboard), label: 'Dashboard'),
    NavigationDestination(icon: Icon(Icons.people), label: 'Users'),
    NavigationDestination(icon: Icon(Icons.directions_car), label: 'Vehicles'),
    NavigationDestination(icon: Icon(Icons.storage), label: 'Warehouses'),
    NavigationDestination(icon: Icon(Icons.local_shipping), label: 'Shipments'),
    NavigationDestination(icon: Icon(Icons.assignment), label: 'Assignments'),
    NavigationDestination(icon: Icon(Icons.analytics), label: 'Reports'),
    NavigationDestination(icon: Icon(Icons.history), label: 'Audit'),
  ];

  void _navigateToScreen(BuildContext context, int index) {
    print('Navigating to index: $index');
    switch (index) {
      case 0:
        // Already on dashboard
        print('Already on dashboard');
        break;
      case 1:
        print('Navigating to User Management');
        Navigator.pushNamed(context, AppRoutes.userManagement);
        break;
      case 2:
        print('Navigating to Vehicle Management');
        Navigator.pushNamed(context, AppRoutes.vehicleManagement);
        break;
      case 3:
        print('Navigating to Warehouse Management');
        Navigator.pushNamed(context, AppRoutes.warehouseManagement);
        break;
      case 4:
        print('Navigating to Admin Shipments');
        Navigator.pushNamed(context, AppRoutes.adminShipments);
        break;
      case 5:
        print('Navigating to Admin Assignments');
        Navigator.pushNamed(context, AppRoutes.adminAssignments);
        break;
      case 6:
        print('Navigating to Admin Reports');
        Navigator.pushNamed(context, AppRoutes.adminReports);
        break;
      case 7:
        print('Navigating to Audit Logs');
        Navigator.pushNamed(context, AppRoutes.adminAuditLogs);
        break;
      default:
        print('Unknown index: $index');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final userName = authProvider.currentUser?.name ?? 'Admin';

    return Scaffold(
      appBar: AppBar(
        title: Text('Admin Dashboard - $userName'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _initializeProviders,
            tooltip: 'Refresh Data',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
            tooltip: 'Settings',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _showSignOutDialog(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatsSection(context),
            const SizedBox(height: AppSpacing.lg),
            _buildFleetTrackingSection(context),
            const SizedBox(height: AppSpacing.lg),
            _buildQuickActionsSection(context),
            const SizedBox(height: AppSpacing.lg),
            _buildRecentActivitySection(context),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
          _navigateToScreen(context, index);
        },
        destinations: _bottomNavItems,
      ),
    );
  }

  Widget _buildStatsSection(BuildContext context) {
    return Consumer4<ShipmentProvider, UserProvider, WarehouseProvider, AssignmentProvider>(
      builder: (context, shipmentProvider, userProvider, warehouseProvider, assignmentProvider, child) {
        final totalShipments = shipmentProvider.shipments.length;
        final activeDrivers = userProvider.getByRole('driver').length;
        final totalWarehouses = warehouseProvider.warehouses.length;
        final pendingAssignments = assignmentProvider.getByStatus('pending').length;

        // Calculate percentages for progress bars
        final shipmentStats = _calculateShipmentStats(shipmentProvider.shipments);
        final driverStats = _calculateDriverStats(userProvider.users);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Overview',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSpacing.md),
            // Enhanced Stats Cards with Progress Indicators
            _buildEnhancedStatCard(
              context,
              'Total Shipments',
              totalShipments.toString(),
              Icons.shopping_bag_outlined,
              AppColors.primary,
              shipmentStats['activePercentage'] ?? 0.0,
            ),
            const SizedBox(height: AppSpacing.sm),
            _buildEnhancedStatCard(
              context,
              'Active Drivers',
              activeDrivers.toString(),
              Icons.person_outline_rounded,
              AppColors.success,
              driverStats['activePercentage'] ?? 0.0,
            ),
            const SizedBox(height: AppSpacing.sm),
            _buildEnhancedStatCard(
              context,
              'Warehouses',
              totalWarehouses.toString(),
              Icons.storage_outlined,
              AppColors.warning,
              100.0, // Warehouses are fully active
            ),
            const SizedBox(height: AppSpacing.sm),
            _buildEnhancedStatCard(
              context,
              'Pending Assignments',
              pendingAssignments.toString(),
              Icons.pending_outlined,
              AppColors.error,
              _clamp(100.0 - (pendingAssignments * 10.0), 0.0, 100.0), // Dynamic based on pending
            ),
            const SizedBox(height: AppSpacing.lg),
            // Shipment Status Distribution Chart
            Text(
              'Shipment Status Distribution',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSpacing.sm),
            _buildShipmentStatusChart(context, shipmentStats),
            const SizedBox(height: AppSpacing.lg),
            // Driver Status Chart
            Text(
              'Driver Availability',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSpacing.sm),
            _buildDriverStatusChart(context, driverStats),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, size: 32, color: color),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quick Actions', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: AppSpacing.sm),
        _buildActionCard(
          context,
          Icons.person_add_alt_rounded,
          AppColors.primary,
          'Add User',
          'Register new team member',
          () => Navigator.pushNamed(context, AppRoutes.userManagement),
        ),
        _buildActionCard(
          context,
          Icons.add_road,
          AppColors.success,
          'Add Vehicle',
          'Register new fleet vehicle',
          () => Navigator.pushNamed(context, AppRoutes.vehicleManagement),
        ),
        _buildActionCard(
          context,
          Icons.warehouse,
          AppColors.warning,
          'Add Warehouse',
          'Set up new storage facility',
          () => Navigator.pushNamed(context, AppRoutes.warehouseManagement),
        ),
        _buildActionCard(
          context,
          Icons.local_shipping,
          AppColors.info,
          'Create Shipment',
          'Initiate new delivery',
          () => Navigator.pushNamed(context, AppRoutes.adminShipments),
        ),
      ],
    );
  }

  Widget _buildActionCard(
    BuildContext context,
    IconData icon,
    Color color,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title),
        subtitle: Text(subtitle),
        onTap: onTap,
      ),
    );
  }

  Widget _buildRecentActivitySection(BuildContext context) {
    return Consumer3<ShipmentProvider, AssignmentProvider, VehicleProvider>(
      builder: (context, shipmentProvider, assignmentProvider, vehicleProvider, child) {
        final recentShipments = List.from(shipmentProvider.shipments)
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        final recentAssignments = List.from(assignmentProvider.assignments)
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        final activities = <Widget>[];

        // Add recent shipments (up to 3)
        for (final s in recentShipments.take(3)) {
          activities.add(_buildActivityItem(
            context,
            'Shipment ${s.id.substring(0, s.id.length > 8 ? 8 : s.id.length)} - ${s.status}',
            _formatTimeAgo(s.createdAt),
            Icons.local_shipping,
            AppColors.info,
          ));
        }

        // Add recent assignments (up to 2)
        for (final a in recentAssignments.take(2)) {
          activities.add(_buildActivityItem(
            context,
            'Assignment for shipment ${a.shipmentId.substring(0, a.shipmentId.length > 8 ? 8 : a.shipmentId.length)}',
            _formatTimeAgo(a.createdAt),
            Icons.person,
            AppColors.success,
          ));
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Recent Activity', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: AppSpacing.sm),
            if (activities.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Text('No recent activity', style: TextStyle(color: Colors.grey[600])),
                ),
              )
            else
              ...activities,
          ],
        );
      },
    );
  }

  String _formatTimeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inSeconds < 60) return '${diff.inSeconds}s ago';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }

  Widget _buildActivityItem(
    BuildContext context,
    String title,
    String time,
    IconData icon,
    Color color,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.bodyMedium),
                  Text(time, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  LatLng? _parseCoordinates(String? locationString) {
    if (locationString == null || locationString.isEmpty) return null;
    try {
      final parts = locationString.split(',');
      if (parts.length == 2) {
        final lat = double.tryParse(parts[0].trim());
        final lng = double.tryParse(parts[1].trim());
        if (lat != null && lng != null) {
          return LatLng(lat, lng);
        }
      }
    } catch (e) {
      debugPrint('Failed to parse coordinates: $locationString');
    }
    return null;
  }

  Widget _buildFleetTrackingSection(BuildContext context) {
    return Consumer2<VehicleProvider, ShipmentProvider>(
      builder: (context, vehicleProvider, shipmentProvider, child) {
        final vehicles = vehicleProvider.vehicles;
        final activeVehicles = vehicles.where((v) => v.status == 'available' || v.status == 'en_route').toList();
        final inTransitShipments = shipmentProvider.shipments.where((s) => s.status == 'in_transit').length;

        final vehicleMarkers = activeVehicles.map((v) {
          final location = _parseCoordinates(v.currentLocation);
          return VehicleMarker(
            id: v.id,
            driverName: v.licensePlate,
            location: location ?? const LatLng(40.0, -3.0),
            status: v.status == 'available' ? 'active' : 'idle',
          );
        }).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Fleet Tracking',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    _buildStatusBadge('${activeVehicles.length} Active', AppColors.success),
                    const SizedBox(width: AppSpacing.xs),
                    _buildStatusBadge('$inTransitShipments In Transit', AppColors.info),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (activeVehicles.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.directions_car_outlined, size: 48, color: Colors.grey[400]),
                        const SizedBox(height: AppSpacing.sm),
                        Text('No active vehicles', style: TextStyle(color: Colors.grey[600])),
                      ],
                    ),
                  ),
                ),
              )
            else ...[
              Container(
                height: 250,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppSpacing.sm),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.sm),
                  child: RouteMapWidget(
                    height: 250,
                    vehicles: vehicleMarkers,
                    simulateMovement: false,
                    onVehicleTap: (vehicle) => _showVehicleDetails(context, vehicle),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _buildVehicleList(activeVehicles),
            ],
          ],
        );
      },
    );
  }

  Widget _buildStatusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w500),
      ),
    );
  }

  void _showVehicleDetails(BuildContext context, VehicleMarker vehicle) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Vehicle: ${vehicle.driverName ?? vehicle.id.substring(0, 8)}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Status: ${vehicle.status.toUpperCase()}'),
            const SizedBox(height: AppSpacing.xs),
            Text('Location: ${vehicle.location.latitude.toStringAsFixed(4)}, ${vehicle.location.longitude.toStringAsFixed(4)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.vehicleManagement);
            },
            child: const Text('View Details'),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleList(List<dynamic> vehicles) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Active Vehicles',
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey[700]),
        ),
        const SizedBox(height: AppSpacing.xs),
        ...vehicles.take(5).map((v) => Card(
          child: ListTile(
            dense: true,
            leading: Icon(
              v.status == 'available' ? Icons.local_shipping : Icons.directions_car,
              color: v.status == 'available' ? AppColors.success : AppColors.warning,
            ),
            title: Text(v.licensePlate),
            subtitle: Text('${v.make} ${v.model}'),
            trailing: Chip(
              label: Text(
                v.status == 'available' ? 'Available' : 'En Route',
                style: const TextStyle(fontSize: 10),
              ),
              backgroundColor: (v.status == 'available' ? AppColors.success : AppColors.warning).withOpacity(0.2),
            ),
            onTap: () => Navigator.pushNamed(context, AppRoutes.vehicleManagement),
          ),
        )),
      ],
    );
  }

  // Helper methods for stats calculation
  Map<String, double> _calculateShipmentStats(List<dynamic> shipments) {
    if (shipments.isEmpty) return {'activePercentage': 0.0};
    
    final delivered = shipments.where((s) => s.status == 'delivered').length;
    final inTransit = shipments.where((s) => s.status == 'in_transit').length;
    final pending = shipments.where((s) => s.status == 'pending').length;
    
    // Consider delivered and in-transit as active
    final active = delivered + inTransit;
    final percentage = (active / shipments.length) * 100;
    
    return {'activePercentage': percentage};
  }

  Map<String, double> _calculateDriverStats(List<dynamic> users) {
    if (users.isEmpty) return {'activePercentage': 0.0};
    
    final drivers = users.where((u) => u.role == 'driver').toList();
    if (drivers.isEmpty) return {'activePercentage': 0.0};
    
    // For simplicity, consider all drivers as active
    // In a real app, you might check last activity or assignment status
    final activePercentage = 80.0; // Mock data
    
    return {'activePercentage': activePercentage};
  }

  Widget _buildEnhancedStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
    double progressPercentage,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 28, color: color),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 24,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 8,
            child: LinearProgressIndicator(
              value: progressPercentage / 100,
              backgroundColor: color.withOpacity(0.2),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }

  double _clamp(double value, double min, double max) {
    return value.clamp(min, max);
  }

  Widget _buildShipmentStatusChart(BuildContext context, Map<String, double> stats) {
    return Container(
      height: 120,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Status Distribution',
            style: TextStyle(
              color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.6) ?? Colors.grey,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: stats['activePercentage']?.toInt() ?? 0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.7),
                      borderRadius: BorderRadius.horizontal(
                        left: Radius.circular(8),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 100 - (stats['activePercentage']?.toInt() ?? 0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[300]!,
                      borderRadius: BorderRadius.horizontal(
                        right: Radius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDriverStatusChart(BuildContext context, Map<String, double> stats) {
    return Container(
      height: 120,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Availability',
            style: TextStyle(
              color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.6) ?? Colors.grey,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: stats['activePercentage']?.toInt() ?? 0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.info.withOpacity(0.7),
                      borderRadius: BorderRadius.horizontal(
                        left: Radius.circular(8),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 100 - (stats['activePercentage']?.toInt() ?? 0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[300]!,
                      borderRadius: BorderRadius.horizontal(
                        right: Radius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showSignOutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              await authProvider.signOut();
              if (context.mounted) {
                Navigator.of(context).pushReplacementNamed(AppRoutes.login);
              }
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}
