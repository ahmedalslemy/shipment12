import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_spacing.dart';
import '../../providers/auth_provider.dart';
import '../../providers/shipment_provider.dart';
import '../../providers/warehouse_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/vehicle_provider.dart';
import '../../services/location_service.dart' as location_service;
import '../../constants/app_colors.dart';
import '../../widgets/common/live_location_indicator.dart';
import '../../widgets/route_map_widget.dart';

import 'shipment_entry_screen.dart';
import 'warehouse_inventory_screen.dart';
import '../admin/vehicle_management_screen.dart';
import '../admin/user_management_screen.dart';

/// Staff Dashboard Screen
/// Main dashboard for staff to manage warehouse operations.
class StaffDashboardScreen extends StatefulWidget {
  const StaffDashboardScreen({super.key});

  @override
  State<StaffDashboardScreen> createState() => _StaffDashboardScreenState();
}

class _StaffDashboardScreenState extends State<StaffDashboardScreen> {
  int _selectedIndex = 0;
  
  // Location service for live fleet tracking
  final location_service.LocationService _locationService = location_service.LocationService();
  bool _isTrackingActive = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeProviders();
      _initializeLocationTracking();
    });
  }

  @override
  void dispose() {
    _locationService.dispose();
    super.dispose();
  }

  Future<void> _initializeLocationTracking() async {
    try {
      await _locationService.initialize();
    } catch (e) {
      debugPrint('Failed to initialize location service: $e');
    }
  }

  void _startFleetTracking(List<String> vehicleIds) {
    // For staff dashboard, we'll track the first vehicle as an example
    // In a real implementation, you might want to track multiple vehicles or show a fleet map
    if (vehicleIds.isNotEmpty && !_isTrackingActive) {
      _locationService.startVehicleTracking(
        vehicleIds.first,
        (LatLng position) {
          // Handle location updates if needed for dashboard
          debugPrint('Staff tracking vehicle update: $position');
        },
        (String status) {
          // Status updates handled by location service internally
        }
      );
      
      if (mounted) {
        setState(() {
          _isTrackingActive = true;
        });
      }
    }
  }

  void _stopFleetTracking() {
    _locationService.stopTracking();
    if (mounted) {
      setState(() {
        _isTrackingActive = false;
      });
    }
  }

  Future<void> _initializeProviders() async {
    await Future.wait([
      context.read<ShipmentProvider>().init(),
      context.read<WarehouseProvider>().init(),
      context.read<VehicleProvider>().init(),
    ]);
  }

  final List<Widget> _bottomNavItems = const [
    NavigationDestination(icon: Icon(Icons.dashboard), label: 'Dashboard'),
    NavigationDestination(icon: Icon(Icons.add_box), label: 'New Shipment'),
    NavigationDestination(icon: Icon(Icons.inventory), label: 'Inventory'),
    NavigationDestination(icon: Icon(Icons.qr_code), label: 'Packages'),
  ];

  void _navigateToScreen(int index) {
    switch (index) {
      case 0:
        // Already on dashboard
        break;
      case 1:
        Navigator.pushNamed(context, AppRoutes.shipmentEntry);
        break;
      case 2:
        Navigator.pushNamed(context, AppRoutes.warehouseInventory);
        break;
      case 3:
        Navigator.pushNamed(context, AppRoutes.staffPackageDetails);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Staff Dashboard'),
        actions: [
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
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
         children: [
           _buildWelcomeSection(),
           const SizedBox(height: AppSpacing.md),
           _buildStatsSection(),
           const SizedBox(height: AppSpacing.md),
           _buildFleetTrackingSection(),
           const SizedBox(height: AppSpacing.md),
           _buildQuickActionsSection(),
         ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
          _navigateToScreen(index);
        },
        destinations: _bottomNavItems,
      ),
    );
  }

   Widget _buildWelcomeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome back!',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Manage warehouse operations and inventory.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildStatsSection() {
    return Consumer2<ShipmentProvider, WarehouseProvider>(
      builder: (context, shipmentProvider, warehouseProvider, child) {
        final shipments = shipmentProvider.shipments;
        final activeOrders = shipments.where((s) => s.status == 'in_transit').length;
        final pendingPickups = shipments.where((s) => s.status == 'pending').length;
        
        int lowStockItems = 0;
        for (final w in warehouseProvider.warehouses) {
          if (w.capacity > 0 && (w.currentOccupancy / w.capacity) > 0.9) {
            lowStockItems++;
          }
        }

         return Column(
           crossAxisAlignment: CrossAxisAlignment.start,
           children: [
             Text('Overview', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
             const SizedBox(height: AppSpacing.sm),
             _buildStatCard(
               'Active Orders',
               activeOrders.toString(),
               Icons.local_shipping,
               Colors.blue,
             ),
             const SizedBox(height: AppSpacing.xs),
             _buildStatCard(
               'Pending Pickups',
               pendingPickups.toString(),
               Icons.pending,
               Colors.orange,
             ),
             const SizedBox(height: AppSpacing.xs),
             _buildStatCard(
               'Low Stock Warehouses',
               lowStockItems.toString(),
               Icons.warning_amber_rounded,
               Colors.red,
             ),
           ],
         );
      },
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

  Widget _buildFleetTrackingSection() {
    return Consumer2<WarehouseProvider, VehicleProvider>(
      builder: (context, warehouseProvider, vehicleProvider, child) {
        final vehicles = vehicleProvider.vehicles;
        final activeVehicles = vehicles.where((v) => v.status == 'available' || v.status == 'en_route').toList();
        
        // Start tracking vehicles if we have any and aren't already tracking
        if (activeVehicles.isNotEmpty && !_isTrackingActive) {
          _startFleetTracking(activeVehicles.map((v) => v.id).take(3).toList());
        }
        
        // Stop tracking if no active vehicles
        if (activeVehicles.isEmpty && _isTrackingActive) {
          _stopFleetTracking();
        }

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
                Text('Live Fleet Tracking', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                Text(
                  '${activeVehicles.length} active',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (activeVehicles.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.grey[400]),
                      const SizedBox(width: AppSpacing.xs),
                      Text('No active vehicles', style: TextStyle(color: Colors.grey[600])),
                    ],
                  ),
                ),
              )
            else ...[
              if (_isTrackingActive)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: LiveLocationIndicator(
                    isTracking: true,
                    driverName: '${activeVehicles.length} vehicles',
                    statusText: 'Tracking fleet...',
                  ),
                ),
              Container(
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppSpacing.xs),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.xs),
                  child: RouteMapWidget(
                    height: 200,
                    vehicles: vehicleMarkers,
                    simulateMovement: false,
                    onVehicleTap: (vehicle) {
                      _showVehicleDetails(context, vehicle);
                    },
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _buildVehicleStatusList(activeVehicles),
            ],
          ],
        );
      },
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
            Text('Location: ${vehicle.location.latitude.toStringAsFixed(4)}, ${vehicle.location.longitude.toStringAsFixed(4)}'),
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

  Widget _buildVehicleStatusList(List<dynamic> vehicles) {
    return Column(
      children: vehicles.take(3).map((v) => Card(
        child: ListTile(
          dense: true,
          leading: Icon(
            v.status == 'available' ? Icons.local_shipping : Icons.pause_circle,
            color: v.status == 'available' ? AppColors.success : AppColors.warning,
          ),
          title: Text(v.licensePlate),
          subtitle: Text('${v.make} ${v.model}'),
          trailing: Chip(
            label: Text(
              v.status == 'available' ? 'Active' : 'En Route',
              style: const TextStyle(fontSize: 10),
            ),
            backgroundColor: v.status == 'available' ? AppColors.success.withOpacity(0.2) : AppColors.warning.withOpacity(0.2),
          ),
        ),
      )).toList(),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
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
          const SizedBox(width: 12),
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

  Widget _buildQuickActionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quick Actions', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _buildActionCard(
          Icons.add_road,
          Colors.green,
          'Add Vehicle',
          'Register new fleet vehicle',
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const VehicleManagementScreen()),
          ),
        ),
        _buildActionCard(
          Icons.inventory,
          Colors.blue,
          'Update Inventory',
          'Sync warehouse stock levels',
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const WarehouseInventoryScreen()),
          ),
        ),
        _buildActionCard(
          Icons.people,
          Colors.orange,
          'Manage Users',
          'Add or remove staff members',
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const UserManagementScreen()),
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard(IconData icon, Color color, String title, String subtitle, VoidCallback onTap) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title),
        subtitle: Text(subtitle),
        onTap: onTap,
      ),
    );
  }

  /// Navigate to shipment entry screen
  void onNavigateToShipmentEntry(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ShipmentEntryScreen()),
    );
  }

  /// Navigate to warehouse inventory screen
  void onNavigateToInventory(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const WarehouseInventoryScreen()),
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
