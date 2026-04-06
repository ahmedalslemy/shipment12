import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:latlong2/latlong.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_spacing.dart';
import '../../providers/shipment_provider.dart';
import '../../providers/warehouse_provider.dart';
import '../../models/shipment.dart';
import '../../widgets/route_map_widget.dart';

/// Customer Track Shipment Screen
/// Real-time tracking of a specific shipment.
class CustomerTrackShipmentScreen extends StatefulWidget {
  final String shipmentId;

  const CustomerTrackShipmentScreen({super.key, required this.shipmentId});

  @override
  State<CustomerTrackShipmentScreen> createState() => _CustomerTrackShipmentScreenState();
}

class _CustomerTrackShipmentScreenState extends State<CustomerTrackShipmentScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ShipmentProvider>().init();
      context.read<WarehouseProvider>().init();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Track Shipment ${widget.shipmentId.substring(0, widget.shipmentId.length > 8 ? 8 : widget.shipmentId.length)}'),
      ),
      body: Consumer<ShipmentProvider>(
        builder: (context, shipmentProvider, child) {
          Shipment? shipment;
          try {
            shipment = shipmentProvider.shipments.firstWhere(
              (s) => s.id == widget.shipmentId,
            );
          } catch (e) {
            shipment = null;
          }

          if (shipmentProvider.isLoading) {
            return Center(child: CircularProgressIndicator());
          }

          if (shipment == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text('Shipment not found', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text('ID: ${widget.shipmentId}', style: TextStyle(color: Colors.grey[600])),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildShipmentHeader(shipment),
                const SizedBox(height: AppSpacing.lg),
                _buildStatusSection(shipment),
                const SizedBox(height: AppSpacing.lg),
                _buildRouteMapPlaceholder(),
                const SizedBox(height: AppSpacing.lg),
                _buildTimelineSection(shipment),
                const SizedBox(height: AppSpacing.lg),
                _buildEstimatedDeliverySection(shipment),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildShipmentHeader(Shipment shipment) {
    final displayId = shipment.id.length > 8 ? '${shipment.id.substring(0, 8)}...' : shipment.id;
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
          const Text(
            'Shipment Details',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ID: $displayId',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(AppSpacing.md),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.local_shipping, color: Colors.white, size: 20),
                    const SizedBox(width: 4),
                    Text(
                      _formatStatus(shipment.status),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatStatus(String status) {
    if (status.isEmpty) return 'Unknown';
    return status[0].toUpperCase() + status.substring(1).replaceAll('_', ' ');
  }

  Widget _buildStatusSection(Shipment shipment) {
    return Row(
      children: [
        Expanded(
          child: _buildStatusCard(
            icon: Icons.location_on,
            title: 'Current Location',
            value: shipment.originWarehouseId ?? 'Warehouse',
            color: AppColors.info,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _buildStatusCard(
            icon: Icons.home,
            title: 'Destination',
            value: _truncateAddress(shipment.destinationAddress),
            color: AppColors.success,
          ),
        ),
      ],
    );
  }

  String _truncateAddress(String address) {
    if (address.length > 20) {
      return '${address.substring(0, 20)}...';
    }
    return address;
  }

  Widget _buildStatusCard({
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
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textLight,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.text,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteMapPlaceholder() {
    return Consumer2<ShipmentProvider, WarehouseProvider>(
      builder: (context, shipmentProvider, warehouseProvider, child) {
        Shipment? shipment;
        try {
          shipment = shipmentProvider.shipments.firstWhere(
            (s) => s.id == widget.shipmentId,
          );
        } catch (e) {
          shipment = null;
        }

        if (shipment == null) {
          return _buildPlaceholderBox();
        }

        LatLng? origin;
        LatLng? destination;

        if (shipment.originWarehouseId != null) {
          try {
            final warehouse = warehouseProvider.warehouses.firstWhere(
              (w) => w.id == shipment!.originWarehouseId,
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

        if (origin == null && destination == null) {
          return _buildPlaceholderBox();
        }

        return RouteMapWidget(
          origin: origin,
          destination: destination,
          height: 250,
        );
      },
    );
  }

  Widget _buildPlaceholderBox() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(AppSpacing.lg),
      ),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.map, size: 48, color: Colors.grey),
            SizedBox(height: 8),
            Text('Route Map Placeholder'),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineSection(Shipment shipment) {
    final isPickedUp = shipment.status != 'pending';
    final isInTransit = shipment.status == 'in_transit' || shipment.status == 'delivered';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Shipment Timeline',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _buildTimelineItem(
          time: shipment.pickupDate != null ? '${shipment.pickupDate!.hour}:${shipment.pickupDate!.minute.toString().padLeft(2, '0')}' : '--:--',
          date: shipment.pickupDate != null ? '${shipment.pickupDate!.day}/${shipment.pickupDate!.month}/${shipment.pickupDate!.year}' : 'N/A',
          title: 'Shipment Picked Up',
          description: 'Package collected from warehouse',
          isCompleted: isPickedUp,
        ),
        const SizedBox(height: AppSpacing.md),
        _buildTimelineItem(
          time: isInTransit ? '--:--' : 'Est. --:--',
          date: isInTransit ? 'Today' : 'TBD',
          title: 'In Transit',
          description: 'On the way to destination',
          isCompleted: isInTransit,
        ),
        const SizedBox(height: AppSpacing.md),
        _buildTimelineItem(
          time: shipment.deliveryDate != null ? '${shipment.deliveryDate!.hour}:${shipment.deliveryDate!.minute.toString().padLeft(2, '0')}' : 'Est. --:--',
          date: shipment.deliveryDate != null ? '${shipment.deliveryDate!.day}/${shipment.deliveryDate!.month}/${shipment.deliveryDate!.year}' : 'TBD',
          title: 'Estimated Delivery',
          description: 'Arrival at destination',
          isCompleted: shipment.status == 'delivered',
        ),
      ],
    );
  }

  Widget _buildTimelineItem({
    required String time,
    required String date,
    required String title,
    required String description,
    required bool isCompleted,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSpacing.lg),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isCompleted ? AppColors.success : AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                isCompleted ? Icons.check : Icons.pending,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textLight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEstimatedDeliverySection(Shipment shipment) {
    String deliveryDate = 'TBD';
    String deliveryTime = '--:--';
    String status = 'Pending';

    if (shipment.deliveryDate != null) {
      deliveryDate = '${shipment.deliveryDate!.day}/${shipment.deliveryDate!.month}/${shipment.deliveryDate!.year}';
      deliveryTime = '${shipment.deliveryDate!.hour}:${shipment.deliveryDate!.minute.toString().padLeft(2, '0')}';
    }

    if (shipment.status == 'delivered') {
      status = 'Delivered';
    } else if (shipment.status == 'in_transit') {
      status = 'On Time';
    } else if (shipment.status == 'pending') {
      status = 'Pending';
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSpacing.lg),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.access_time, color: AppColors.info, size: 24),
              const SizedBox(width: AppSpacing.md),
              const Text(
                'Estimated Delivery',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    deliveryDate,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textLight,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    deliveryTime,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: (shipment.status == 'delivered' ? AppColors.success : shipment.status == 'in_transit' ? AppColors.warning : AppColors.info).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppSpacing.md),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      shipment.status == 'delivered' ? Icons.check_circle_outline : shipment.status == 'in_transit' ? Icons.local_shipping : Icons.pending,
                      color: shipment.status == 'delivered' ? AppColors.success : shipment.status == 'in_transit' ? AppColors.warning : AppColors.info,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      status,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: shipment.status == 'delivered' ? AppColors.success : shipment.status == 'in_transit' ? AppColors.warning : AppColors.info,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
