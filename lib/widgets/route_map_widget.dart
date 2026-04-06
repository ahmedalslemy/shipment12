import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'dart:math';

class VehicleMarker {
  final String id;
  final String? driverName;
  final LatLng location;
  final String status; // 'active', 'idle', 'offline'
  final VoidCallback? onTap;

  VehicleMarker({
    required this.id,
    this.driverName,
    required this.location,
    this.status = 'active',
    this.onTap,
  });

  Color get markerColor {
    switch (status) {
      case 'active':
        return Colors.blue;
      case 'idle':
        return Colors.orange;
      case 'offline':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }

  IconData get markerIcon {
    switch (status) {
      case 'active':
        return Icons.local_shipping;
      case 'idle':
        return Icons.pause_circle;
      case 'offline':
        return Icons.cancel;
      default:
        return Icons.local_shipping;
    }
  }
}

class RouteMapWidget extends StatefulWidget {
  final LatLng? origin;
  final LatLng? destination;
  final LatLng? currentLocation;
  final bool showRoute;
  final double height;
  final Function(LatLng)? onLocationUpdate;
  final bool simulateMovement;
  final List<VehicleMarker>? vehicles;
  final Function(VehicleMarker)? onVehicleTap;

  const RouteMapWidget({
    super.key,
    this.origin,
    this.destination,
    this.currentLocation,
    this.showRoute = true,
    this.height = 200,
    this.onLocationUpdate,
    this.simulateMovement = false,
    this.vehicles,
    this.onVehicleTap,
  });

  @override
  State<RouteMapWidget> createState() => _RouteMapWidgetState();
}

class _RouteMapWidgetState extends State<RouteMapWidget> {
  final MapController _mapController = MapController();
  LatLng? _lastKnownLocation;

  @override
  void initState() {
    super.initState();
    // Initialize last known location
    _lastKnownLocation = widget.currentLocation;
  }

  @override
  void didUpdateWidget(RouteMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.origin != widget.origin ||
        oldWidget.destination != widget.destination ||
        oldWidget.currentLocation != widget.currentLocation) {
      _fitBounds();
      
      // Reset simulation when locations change
      if (widget.simulateMovement) {
        _lastKnownLocation = null;
        _startLocationSimulation();
      }
    }
  }

  void _startLocationSimulation() {
    // Only simulate if enabled (for demo purposes)
    if (!widget.simulateMovement) return;
    
    // Simulate location updates every 2 seconds for demo
    // Remove this in production and use real location updates
    if (widget.currentLocation != null) {
      _lastKnownLocation = widget.currentLocation;
    }
    
    // For demonstration, we'll simulate movement along the route
    // In a real app, this would be replaced with actual location updates
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted && widget.simulateMovement && widget.currentLocation != null && widget.origin != null && widget.destination != null) {
        // Simulate moving from origin to destination
        final progress = (_lastKnownLocation == null) ? 0.0 : 0.1; // Move 10% each update
        if (progress < 1.0) {
          final newLat = widget.origin!.latitude + (widget.destination!.latitude - widget.origin!.latitude) * progress;
          final newLng = widget.origin!.longitude + (widget.destination!.longitude - widget.origin!.longitude) * progress;
          final newLocation = LatLng(newLat, newLng);
          
          // Update the current location (this would come from real location updates in production)
          // For demo purposes, we're simulating it here
          if (widget.onLocationUpdate != null) {
            widget.onLocationUpdate!(newLocation);
          }
          
          // Continue simulation
          _startLocationSimulation();
        }
      }
    });
  }

  void _fitBounds() {
    final points = <LatLng>[];
    if (widget.origin != null) points.add(widget.origin!);
    if (widget.destination != null) points.add(widget.destination!);
    if (widget.currentLocation != null) points.add(widget.currentLocation!);

    if (points.length > 1) {
      final bounds = LatLngBounds.fromPoints(points);
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: bounds,
          padding: const EdgeInsets.all(50),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final markers = <Marker>[];

    // Add vehicle markers if provided
    if (widget.vehicles != null && widget.vehicles!.isNotEmpty) {
      for (final vehicle in widget.vehicles!) {
        markers.add(
          Marker(
            point: vehicle.location,
            width: 40,
            height: 40,
            child: GestureDetector(
              onTap: () {
                if (vehicle.onTap != null) {
                  vehicle.onTap!();
                } else if (widget.onVehicleTap != null) {
                  widget.onVehicleTap!(vehicle);
                }
              },
              child: Icon(
                vehicle.markerIcon,
                color: vehicle.markerColor,
                size: 36,
              ),
            ),
          ),
        );
      }
    } else {
      // Original marker logic for single vehicle/shipment
      if (widget.origin != null) {
        markers.add(
          Marker(
            point: widget.origin!,
            width: 40,
            height: 40,
            child: const Icon(
              Icons.warehouse,
              color: Colors.blue,
              size: 40,
            ),
          ),
        );
      }

      if (widget.destination != null) {
        markers.add(
          Marker(
            point: widget.destination!,
            width: 40,
            height: 40,
            child: const Icon(
              Icons.home,
              color: Colors.green,
              size: 40,
            ),
          ),
        );
      }

      if (widget.currentLocation != null) {
        markers.add(
          Marker(
            point: widget.currentLocation!,
            width: 40,
            height: 40,
            child: const Icon(
              Icons.local_shipping,
              color: Colors.orange,
              size: 40,
            ),
          ),
        );
      }
    }

    final routePoints = <LatLng>[];
    if (widget.showRoute && widget.origin != null && widget.destination != null) {
      routePoints.add(widget.origin!);
      routePoints.add(widget.destination!);
    }

    LatLng center = const LatLng(40.0, -3.0);
    if (widget.origin != null) {
      center = widget.origin!;
    } else if (widget.destination != null) {
      center = widget.destination!;
    } else if (widget.currentLocation != null) {
      center = widget.currentLocation!;
    }

    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      clipBehavior: Clip.antiAlias,
      child: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: center,
          initialZoom: 10,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.shipment12',
          ),
          if (routePoints.length > 1)
            PolylineLayer(
              polylines: [
                Polyline(
                  points: routePoints,
                  color: Colors.blue,
                  strokeWidth: 3,
                ),
              ],
            ),
          MarkerLayer(markers: markers),
        ],
      ),
    );
  }
}

class LocationService {
  static LatLng? parseCoordinates(String? locationString) {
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

  static String formatCoordinates(LatLng location) {
    return '${location.latitude.toStringAsFixed(6)},${location.longitude.toStringAsFixed(6)}';
  }
}
