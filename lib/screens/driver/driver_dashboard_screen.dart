import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../constants/app_routes.dart';
import '../../constants/app_spacing.dart';
import '../../providers/auth_provider.dart';
import '../../providers/assignment_provider.dart';
import '../../providers/driver_earning_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/vehicle_provider.dart';
import '../../models/assignment.dart';
import '../../services/location_service.dart' as location_service;
import '../../constants/app_colors.dart';
import '../../widgets/common/live_location_indicator.dart';
import '../../widgets/route_map_widget.dart';
import 'assignment_history_screen.dart';
import 'current_assignment_screen.dart';

/// Driver Dashboard Screen
/// Main dashboard for drivers showing current status and recent shipments.
class DriverDashboardScreen extends StatefulWidget {
  const DriverDashboardScreen({super.key});

  @override
  State<DriverDashboardScreen> createState() => _DriverDashboardScreenState();
}

class _DriverDashboardScreenState extends State<DriverDashboardScreen> {
  List<Assignment> _assignments = [];
  bool _isLoading = true;
  String? _error;
  int _selectedIndex = 0;
  
  // Location service for live tracking
  final location_service.LocationService _locationService = location_service.LocationService();
  bool _isTrackingActive = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeLocationTracking();
      _loadAssignments();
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

  void _startLiveTracking(String assignmentId) {
    _locationService.startAssignmentTracking(
      assignmentId,
      (LatLng position) {
        // Handle location updates if needed for dashboard
        debugPrint('Driver location update: $position');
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

  void _stopLiveTracking() {
    _locationService.stopTracking();
    if (mounted) {
      setState(() {
         _isTrackingActive = false;
       });
     }
  }

  Future<void> _loadAssignments() async {
    try {
      final assignmentProvider = context.read<AssignmentProvider>();
      final earningProvider = context.read<DriverEarningProvider>();
      await Future.wait([
        assignmentProvider.init(),
        earningProvider.init(),
      ]);
      setState(() {
        _assignments = assignmentProvider.assignments;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('DriverDashboardScreen load error: $e');
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  final List<Widget> _bottomNavItems = const [
    NavigationDestination(icon: Icon(Icons.dashboard), label: 'Dashboard'),
    NavigationDestination(icon: Icon(Icons.local_shipping), label: 'Current Assignment'),
    NavigationDestination(icon: Icon(Icons.history), label: 'History'),
    NavigationDestination(icon: Icon(Icons.attach_money), label: 'Earnings'),
  ];

  void _navigateToScreen(int index) {
    switch (index) {
      case 0:
        // Already on dashboard
        break;
      case 1:
        final activeAssignment = _assignments.where((a) => 
          a.status == 'accepted' || a.status == 'in_transit').firstOrNull;
        if (activeAssignment != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CurrentAssignmentScreen(shipmentId: activeAssignment.shipmentId),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No active assignment')),
          );
        }
        break;
      case 2:
        Navigator.pushNamed(context, AppRoutes.assignmentHistory);
        break;
      case 3:
        Navigator.pushNamed(context, AppRoutes.driverEarnings);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Driver Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
            tooltip: 'Settings',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAssignments,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _showSignOutDialog(context),
          ),
        ],
      ),
      body: _isLoading
          ? _buildLoadingIndicator()
          : _error != null
              ? _buildErrorState(_error!)
              : _assignments.isEmpty
                  ? _buildEmptyState()
                  : ListView(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      children: [
                        _buildQuickStatsRow(),
                        const SizedBox(height: AppSpacing.sm),
                        if (_isTrackingActive) ...[
                          _buildLiveMapPreview(),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                        _buildCurrentStatusCard(),
                        const SizedBox(height: AppSpacing.sm),
                        _buildRecentShipmentsSection(),
                      ],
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

  Widget _buildLoadingIndicator() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Loading dashboard...',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Error Loading Dashboard',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              error,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            ElevatedButton.icon(
              onPressed: _loadAssignments,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.directions_car,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'No Assignments',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'You are currently not assigned to any shipments.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStatsRow() {
    final totalAssignments = _assignments.length;
    final completedAssignments = _assignments.where((a) => a.status == 'completed').length;
    final pendingAssignments = _assignments.where((a) => a.status == 'pending').length;
    final activeAssignments = _assignments.where((a) => a.status == 'accepted' || a.status == 'in_transit').length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 600 ? 4 : 2;
        return GridView.count(
          crossAxisCount: crossAxisCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: AppSpacing.xs,
          crossAxisSpacing: AppSpacing.xs,
          childAspectRatio: 1.3,
          children: [
            _buildStatCard(
              'Total',
              totalAssignments.toString(),
              Icons.assignment,
              AppColors.primary,
            ),
            _buildStatCard(
              'Completed',
              completedAssignments.toString(),
              Icons.check_circle,
              AppColors.success,
            ),
            _buildStatCard(
              'Pending',
              pendingAssignments.toString(),
              Icons.pending,
              AppColors.warning,
            ),
            _buildStatCard(
              'Active',
              activeAssignments.toString(),
              Icons.local_shipping,
              AppColors.info,
            ),
          ],
        );
      },
    );
  }

  Widget _buildLiveMapPreview() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.map, color: AppColors.primary),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  'Live Location',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                LiveLocationIndicator(
                  isTracking: _isTrackingActive,
                  driverName: 'You',
                  statusText: _isTrackingActive ? 'Tracking active' : 'Not tracking',
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Container(
              height: 180,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSpacing.xs),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.xs),
                child: Consumer<VehicleProvider>(
                  builder: (context, vehicleProvider, child) {
                    final vehicles = vehicleProvider.vehicles;
                    final vehicleMarkers = vehicles.where((v) => v.currentLocation.isNotEmpty).map((v) {
                      final location = _parseCoordinates(v.currentLocation);
                      return VehicleMarker(
                        id: v.id,
                        driverName: v.licensePlate,
                        location: location ?? const LatLng(40.0, -3.0),
                        status: v.status == 'available' ? 'active' : 'idle',
                      );
                    }).toList();

                    return RouteMapWidget(
                      height: 180,
                      vehicles: vehicleMarkers.isNotEmpty ? vehicleMarkers : null,
                      simulateMovement: false,
                    );
                  },
                ),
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

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentStatusCard() {
    final hasActiveAssignment = _assignments.any((a) =>
      a.status == 'accepted' || a.status == 'in_transit');
    final activeAssignment = _assignments.where((a) =>
      a.status == 'accepted' || a.status == 'in_transit').firstOrNull;
    
    // Start live tracking if we have an active assignment and aren't already tracking
    if (hasActiveAssignment && activeAssignment != null && !_isTrackingActive) {
      _startLiveTracking(activeAssignment.id);
    }
    
    // Stop tracking if no active assignment
    if (!hasActiveAssignment && _isTrackingActive) {
      _stopLiveTracking();
    }

     return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Current Status', style: Theme.of(context).textTheme.titleMedium),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _loadAssignments,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: hasActiveAssignment ? Colors.green.shade50 : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    hasActiveAssignment ? Icons.check_circle : Icons.info_outline,
                    color: hasActiveAssignment ? Colors.green : Colors.grey,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasActiveAssignment ? 'On Assignment' : 'Available for assignment',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: hasActiveAssignment ? Colors.green : Colors.grey,
                        ),
                      ),
                      if (activeAssignment != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Shipment: ${activeAssignment.shipmentId.substring(0, 8)}...',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (hasActiveAssignment && activeAssignment != null) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => onNavigateToCurrentAssignment(context, activeAssignment!.shipmentId),
                  icon: const Icon(Icons.visibility),
                  label: const Text('View Assignment'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRecentShipmentsSection() {
    final recentAssignments = _assignments.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Recent Shipments', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        ...recentAssignments.map((assignment) => Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Icon(
              Icons.local_shipping,
              color: _getStatusColor(assignment.status),
            ),
            title: Text('Shipment #${assignment.shipmentId.substring(0, 8)}...'),
            subtitle: Text(
              '${_formatDate(assignment.assignmentDate)} • ${_formatStatus(assignment.status)}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            trailing: _buildStatusBadge(assignment.status),
            onTap: () => onNavigateToCurrentAssignment(context, assignment.shipmentId),
          ),
        )),
      ],
    );
  }

  String _formatStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Pending';
      case 'accepted':
        return 'Accepted';
      case 'completed':
        return 'Completed';
      case 'rejected':
        return 'Rejected';
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'accepted':
        return Colors.green;
      case 'completed':
        return Colors.blue;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    IconData icon;

    switch (status.toLowerCase()) {
      case 'active':
        color = Colors.green;
        icon = Icons.check_circle;
        break;
      case 'completed':
        color = Colors.blue;
        icon = Icons.check;
        break;
      case 'pending':
        color = Colors.orange;
        icon = Icons.pending;
        break;
      case 'cancelled':
        color = Colors.grey;
        icon = Icons.cancel;
        break;
      default:
        color = Colors.grey;
        icon = Icons.info;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            status.toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  /// Navigate to assignment history screen
  void onNavigateToHistory(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AssignmentHistoryScreen(),
      ),
    );
  }

  /// Navigate to current assignment details
  void onNavigateToCurrentAssignment(BuildContext context, String shipmentId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CurrentAssignmentScreen(shipmentId: shipmentId),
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
