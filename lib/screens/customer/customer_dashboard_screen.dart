import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_spacing.dart';
import '../../constants/app_routes.dart';
import '../../providers/auth_provider.dart';
import '../../providers/shipment_provider.dart';
import '../../providers/invoice_provider.dart';
import '../../providers/theme_provider.dart';
import '../../models/shipment.dart';
import '../../services/location_service.dart' as location_service;
import '../../widgets/common/live_location_indicator.dart';
import '../../widgets/route_map_widget.dart';

/// Customer Dashboard Screen
/// Main dashboard for customers to view their shipments.
class CustomerDashboardScreen extends StatefulWidget {
  const CustomerDashboardScreen({super.key});

  @override
  State<CustomerDashboardScreen> createState() => _CustomerDashboardScreenState();
}

class _CustomerDashboardScreenState extends State<CustomerDashboardScreen> {
  int _selectedIndex = 0;
  
  // Location service for live shipment tracking
  final location_service.LocationService _locationService = location_service.LocationService();
  bool _isTrackingActive = false;
  String? _trackingStatus;
  String? _trackedShipmentId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeLocationTracking();
      Future.wait([
        context.read<ShipmentProvider>().init(),
        context.read<InvoiceProvider>().init(),
      ]);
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

  void _startShipmentTracking(String shipmentId) {
    // For customer dashboard, we'll track active shipments
    if (shipmentId.isNotEmpty && !_isTrackingActive) {
      // In a real implementation, we'd need to get the assignment/vehicle ID for this shipment
      // For now, we'll simulate tracking by checking if there are active shipments
      debugPrint('Starting tracking for shipment: $shipmentId');
      
      if (mounted) {
        setState(() {
          _isTrackingActive = true;
          _trackedShipmentId = shipmentId;
        });
      }
    }
  }

  void _stopShipmentTracking() {
    _locationService.stopTracking();
    if (mounted) {
      setState(() {
        _isTrackingActive = false;
        _trackedShipmentId = null;
      });
    }
  }

  final List<Widget> _bottomNavItems = const [
    NavigationDestination(icon: Icon(Icons.dashboard), label: 'Dashboard'),
    NavigationDestination(icon: Icon(Icons.local_shipping), label: 'My Shipments'),
    NavigationDestination(icon: Icon(Icons.receipt_long), label: 'Invoices'),
    NavigationDestination(icon: Icon(Icons.help_outline), label: 'Support'),
  ];

  void _navigateToScreen(int index) {
    switch (index) {
      case 0:
        // Already on dashboard
        break;
      case 1:
        Navigator.pushNamed(context, AppRoutes.myShipments);
        break;
      case 2:
        Navigator.pushNamed(context, AppRoutes.customerInvoices);
        break;
      case 3:
        _showSupportDialog(context);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final userName = authProvider.currentUser?.name ?? 'Customer';

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Shipments'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
            tooltip: 'Settings',
          ),
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () => _showNotificationsDialog(context),
              ),
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: const Text(
                    '2',
                    style: TextStyle(fontSize: 10, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _showSignOutDialog(context),
          ),
        ],
       ),
       floatingActionButton: FloatingActionButton.extended(
         onPressed: () => _showCreateShipmentDialog(context),
         icon: const Icon(Icons.add),
         label: const Text('New Shipment'),
         backgroundColor: AppColors.primary,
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
              _buildLiveTrackingSection(),
              const SizedBox(height: AppSpacing.md),
              _buildRecentShipmentsSection(),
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
    final authProvider = context.watch<AuthProvider>();
    final userName = authProvider.currentUser?.name ?? 'Customer';
    
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSpacing.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome back, $userName!',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Track your shipments and manage deliveries',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection() {
    return Consumer<ShipmentProvider>(
      builder: (context, shipmentProvider, child) {
        final shipments = shipmentProvider.shipments;
        final active = shipments.where((s) => s.status == 'in_transit').length;
        final delivered = shipments.where((s) => s.status == 'delivered').length;
        final pending = shipments.where((s) => s.status == 'pending').length;

        return Row(
          children: [
            Expanded(
              child: _buildStatCard(
                icon: Icons.local_shipping,
                title: 'Active',
                value: active.toString(),
                color: AppColors.info,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _buildStatCard(
                icon: Icons.check_circle,
                title: 'Delivered',
                value: delivered.toString(),
                color: AppColors.success,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _buildStatCard(
                icon: Icons.pending,
                title: 'Pending',
                value: pending.toString(),
                color: AppColors.warning,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSpacing.lg),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, size: 32, color: color),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.text,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentShipmentsSection() {
    return Consumer<ShipmentProvider>(
      builder: (context, shipmentProvider, child) {
        final shipments = List<Shipment>.from(shipmentProvider.shipments)
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        final recentShipments = shipments.take(5).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Recent Shipments',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (recentShipments.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Center(
                    child: Text('No shipments found', style: TextStyle(color: Colors.grey[600])),
                  ),
                ),
              )
            else
              ...recentShipments.map((shipment) => _buildShipmentCard(
                shipmentId: shipment.id.length > 8 ? '${shipment.id.substring(0, 8)}...' : shipment.id,
                status: _capitalizeFirst(shipment.status),
                origin: shipment.originWarehouseId ?? 'N/A',
                destination: shipment.destinationAddress,
                customer: shipment.customerId ?? 'N/A',
              )),
          ],
        );
      },
    );
  }

  String _capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).replaceAll('_', ' ');
  }

  Widget _buildShipmentCard({
    required String shipmentId,
    required String status,
    required String origin,
    required String destination,
    required String customer,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getStatusColor(status),
          child: Icon(Icons.local_shipping, color: Colors.white),
        ),
        title: Text('Shipment $shipmentId'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('Status: $status'),
            Text('Customer: $customer'),
            Text('Origin: $origin'),
            Text('Destination: $destination'),
          ],
        ),
        trailing: Chip(
          label: Text(status),
          backgroundColor: _getStatusColor(status),
        ),
        onTap: () {
          _showShipmentDetails(context, shipmentId, status, origin, destination, customer);
        },
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending':
        return AppColors.warning;
      case 'In Transit':
        return AppColors.info;
      case 'Delivered':
        return AppColors.success;
      default:
        return AppColors.primary;
    }
  }

  void _showSupportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Support'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Need help? Contact us:'),
            SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.email, color: AppColors.primary),
                SizedBox(width: 8),
                Text('support@shipment.com'),
              ],
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.phone, color: AppColors.primary),
                SizedBox(width: 8),
                Text('+1 (555) 123-4567'),
              ],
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

  Widget _buildLiveTrackingSection() {
    return Consumer<ShipmentProvider>(
      builder: (context, shipmentProvider, child) {
        final activeShipments = shipmentProvider.shipments.where((s) => s.status == 'in_transit').toList();
        
        // Start tracking if we have active shipments and aren't already tracking
        if (activeShipments.isNotEmpty && !_isTrackingActive) {
          _startShipmentTracking(activeShipments.first.id);
        }
        
        // Stop tracking if no active shipments
        if (activeShipments.isEmpty && _isTrackingActive) {
          _stopShipmentTracking();
        }

        final shipmentMarkers = activeShipments.map((s) {
          LatLng? location;
          if (s.destinationLat != null && s.destinationLng != null) {
            location = LatLng(s.destinationLat!, s.destinationLng!);
          }
          return VehicleMarker(
            id: s.id,
            driverName: s.id.substring(0, 8),
            location: location ?? const LatLng(40.0, -3.0),
            status: 'active',
          );
        }).toList();
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
           children: [
             Row(
               mainAxisAlignment: MainAxisAlignment.spaceBetween,
               children: [
                 Text('Live Shipment Tracking', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.text)),
                 Text(
                   '${activeShipments.length} in transit',
                   style: TextStyle(color: Colors.grey[600], fontSize: 12),
                 ),
               ],
             ),
             const SizedBox(height: AppSpacing.xs),
             if (activeShipments.isEmpty)
               Card(
                 child: Padding(
                   padding: const EdgeInsets.all(AppSpacing.md),
                   child: Row(
                     children: [
                       Icon(Icons.info_outline, color: Colors.grey[400]),
                       const SizedBox(width: AppSpacing.xs),
                       Text('No shipments in transit', style: TextStyle(color: Colors.grey[600])),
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
                     driverName: '${activeShipments.length} shipments',
                     statusText: 'Tracking shipments...',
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
                     vehicles: shipmentMarkers,
                     simulateMovement: false,
                     onVehicleTap: (vehicle) {
                       _showShipmentTrackingDetails(context, vehicle);
                     },
                   ),
                 ),
               ),
               const SizedBox(height: AppSpacing.sm),
               _buildShipmentStatusList(activeShipments),
             ],
           ],
        );
      },
    );
  }

  void _showShipmentTrackingDetails(BuildContext context, VehicleMarker vehicle) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Shipment: ${vehicle.driverName ?? vehicle.id.substring(0, 8)}'),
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
        ],
      ),
    );
  }

  Widget _buildShipmentStatusList(List<Shipment> shipments) {
    return Column(
      children: shipments.take(3).map((s) => Card(
        child: ListTile(
          dense: true,
          leading: const Icon(Icons.local_shipping, color: AppColors.info),
          title: Text(s.id.substring(0, 8)),
          subtitle: Text(s.destinationAddress),
          trailing: Chip(
            label: Text(
              s.status.replaceAll('_', ' ').split(' ').map((w) => w[0].toUpperCase() + w.substring(1)).join(' '),
              style: const TextStyle(fontSize: 10),
            ),
            backgroundColor: AppColors.info.withOpacity(0.2),
          ),
          onTap: () => Navigator.pushNamed(context, AppRoutes.trackShipment, arguments: s.id),
        ),
      )).toList(),
    );
  }

  void _showShipmentDetails(BuildContext context, String shipmentId, String status, String origin, String destination, String customer) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Shipment $shipmentId'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Status: $status'),
            const SizedBox(height: 8),
            Text('Origin: $origin'),
            const SizedBox(height: 8),
            Text('Destination: $destination'),
            const SizedBox(height: 8),
            Text('Customer: $customer'),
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

  void _showNotificationsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Notifications'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              leading: Icon(Icons.local_shipping, color: AppColors.primary),
              title: Text('Shipment Delivered'),
              subtitle: Text('Your package has been delivered'),
              contentPadding: EdgeInsets.zero,
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.info, color: AppColors.info),
              title: Text('Status Update'),
              subtitle: Text('Shipment #abc123 is in transit'),
              contentPadding: EdgeInsets.zero,
            ),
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

  void _showCreateShipmentDialog(BuildContext context) {
    final destinationController = TextEditingController();
    final itemController = TextEditingController();
    final weightController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Create New Shipment'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: destinationController,
                decoration: const InputDecoration(
                  labelText: 'Destination Address *',
                  prefixIcon: Icon(Icons.location_on),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: itemController,
                decoration: const InputDecoration(
                  labelText: 'Item Description *',
                  prefixIcon: Icon(Icons.inventory_2),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: weightController,
                decoration: const InputDecoration(
                  labelText: 'Weight (kg) *',
                  prefixIcon: Icon(Icons.scale),
                ),
                keyboardType: TextInputType.number,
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
            onPressed: () {
              if (destinationController.text.isEmpty || 
                  itemController.text.isEmpty ||
                  weightController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please fill all fields')),
                );
                return;
              }
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Shipment request submitted!')),
              );
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }
}

