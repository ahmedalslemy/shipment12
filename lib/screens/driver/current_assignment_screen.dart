import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../../models/assignment.dart';
import '../../../services/assignment_service.dart';
import '../../../services/location_service.dart' as location_service;
import '../../../constants/app_colors.dart';
import '../../../providers/warehouse_provider.dart';
import '../../../providers/shipment_provider.dart';
import '../../../widgets/route_map_widget.dart';
import '../../../widgets/common/live_location_indicator.dart';

/// Current Assignment Screen
/// Displays details of the current active assignment for a driver.
class CurrentAssignmentScreen extends StatefulWidget {
  const CurrentAssignmentScreen({super.key, required this.shipmentId});

  final String shipmentId;

  @override
  State<CurrentAssignmentScreen> createState() => _CurrentAssignmentScreenState();
}

class _CurrentAssignmentScreenState extends State<CurrentAssignmentScreen> {
  final AssignmentService _assignmentService = AssignmentService();
  final location_service.LocationService _locationService = location_service.LocationService();
  Assignment? _assignment;
  bool _isLoading = true;
  bool _isTracking = false;
  LatLng? _currentLocation;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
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
      await _loadAssignment();
    } catch (e) {
      debugPrint('Failed to initialize location service: $e');
      // Continue with loading assignment even if location service fails
      await _loadAssignment();
    }
  }

  Future<void> _loadAssignment() async {
    try {
      final assignment = await _assignmentService.getAssignmentByShipmentId(widget.shipmentId);
      if (!mounted) return;
      
      setState(() {
        _assignment = assignment;
        _isLoading = false;
      });
      
      // Start location tracking for this assignment if we have one
      if (assignment != null && !_isTracking) {
        await _startAssignmentLocationTracking(assignment.id);
      }
    } catch (e) {
      if (!mounted) return;
      
      debugPrint('CurrentAssignmentScreen load error: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  Future<void> _startAssignmentLocationTracking(String assignmentId) async {
    try {
      await _locationService.startAssignmentTracking(
        assignmentId,
        (LatLng position) {
          if (mounted) {
            setState(() {
              _currentLocation = position;
            });
          }
        },
        (String status) {
          debugPrint('Location tracking status: $status');
        }
      );
      
      if (!mounted) return;
      setState(() {
        _isTracking = true;
      });
    } catch (e) {
      debugPrint('Failed to start assignment location tracking: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Current Assignment'),
      ),
      body: _isLoading
          ? _buildLoadingIndicator()
          : _assignment == null
              ? _buildEmptyState()
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildShipmentHeader(),
                    const SizedBox(height: 16),
                    _buildStatusCard(),
                    const SizedBox(height: 16),
                    _buildDriverInfoCard(),
                    const SizedBox(height: 16),
                    _buildVehicleInfoCard(),
                    const SizedBox(height: 16),
                    _buildRouteCard(),
                    const SizedBox(height: 16),
                    _buildActionsCard(),
                  ],
                ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(),
          ),
          const SizedBox(height: 16),
          const Text('Loading assignment...', style: TextStyle(fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.local_shipping_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No Assignment Found',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'No active assignment found for this shipment.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildShipmentHeader() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Shipment ID', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.local_shipping, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(child: Text('Shipment #${widget.shipmentId}')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Status', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.check_circle, color: Colors.green),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _assignment?.status ?? 'Active',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.green,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDriverInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Driver Information', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.person, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(child: Text(_assignment?.driverId ?? 'Driver ID')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Vehicle Information', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.directions_car, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(child: Text(_assignment?.shipmentId ?? 'Vehicle Model')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRouteCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Route', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            // Live Location Indicator
            if (_isTracking && _currentLocation != null)
              LiveLocationIndicator(
                isTracking: true,
                driverName: _assignment?.driverId ?? 'Driver',
                statusText: 'Updating location...',
              )
            else if (_isTracking)
              const LiveLocationIndicator(
                isTracking: true,
                driverName: 'Driver',
                statusText: 'Acquiring location...',
              )
            else
              const LiveLocationIndicator(
                isTracking: false,
                driverName: 'Driver',
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.location_on, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(child: Text(_assignment?.shipmentId ?? 'Origin Location')),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.chevron_right, color: Colors.grey),
                const SizedBox(width: 12),
                Expanded(child: Text(_assignment?.shipmentId ?? 'Destination Location')),
              ],
            ),
            const SizedBox(height: 8),
            // Current location display
            if (_currentLocation != null)
              Text(
                'Current: ${_currentLocation!.latitude.toStringAsFixed(4)}, ${_currentLocation!.longitude.toStringAsFixed(4)}',
                style: TextStyle(fontSize: 12, color: AppColors.info),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Actions', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.update),
                    label: const Text('Update Status'),
                    onPressed: () => _showUpdateStatusDialog(context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.map),
                    label: const Text('View Route'),
                    onPressed: () => _showRouteMapDialog(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showUpdateStatusDialog(BuildContext context) {
    String newStatus = _assignment?.status ?? 'pending';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Update Status'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Select a new status for this assignment.'),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: newStatus,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'pending', child: Text('Pending')),
                  DropdownMenuItem(value: 'accepted', child: Text('Accepted')),
                  DropdownMenuItem(value: 'completed', child: Text('Completed')),
                  DropdownMenuItem(value: 'rejected', child: Text('Rejected')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setDialogState(() {
                      newStatus = value;
                    });
                  }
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
              onPressed: () async {
                if (_assignment == null) return;
                try {
                  await _assignmentService.updateAssignment(
                    _assignment!.id,
                    Assignment(
                      id: _assignment!.id,
                      shipmentId: _assignment!.shipmentId,
                      driverId: _assignment!.driverId,
                      assignmentDate: _assignment!.assignmentDate,
                      status: newStatus,
                      createdAt: _assignment!.createdAt,
                    ),
                  );
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Status updated to $newStatus')),
                    );
                    _loadAssignment();
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to update status: $e')),
                    );
                  }
                }
              },
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  void _showRouteMapDialog(BuildContext context) {
    if (_assignment == null) return;

    showDialog(
      context: context,
      builder: (dialogContext) => Consumer2<WarehouseProvider, ShipmentProvider>(
        builder: (context, warehouseProvider, shipmentProvider, child) {
          LatLng? origin;
          LatLng? destination;

          try {
            final shipment = shipmentProvider.shipments.firstWhere(
              (s) => s.id == _assignment!.shipmentId,
            );

            if (shipment.originWarehouseId != null) {
              try {
                final warehouse = warehouseProvider.warehouses.firstWhere(
                  (w) => w.id == shipment.originWarehouseId,
                );
                if (warehouse.hasCoordinates) {
                  origin = LatLng(warehouse.latitude!, warehouse.longitude!);
                }
              } catch (e) {
                // Warehouse not found
              }
            }

            if (shipment.hasDestinationCoordinates) {
              destination = LatLng(shipment.destinationLat!, shipment.destinationLng!);
            }
          } catch (e) {
            // Shipment not found
          }

          return Dialog(
            child: Container(
              padding: const EdgeInsets.all(16),
              constraints: const BoxConstraints(maxWidth: 400, maxHeight: 500),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Route Map',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(dialogContext),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (origin == null && destination == null)
                    const Expanded(
                      child: Center(
                        child: Text('No coordinates available'),
                      ),
                    )
                    else
                     Expanded(
                       child: RouteMapWidget(
                         origin: origin,
                         destination: destination,
                         currentLocation: _currentLocation,
                         showRoute: true,
                         height: 350,
                         simulateMovement: false, // Use real location updates
                       ),
                     ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
