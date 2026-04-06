// lib/services/location_service.dart

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/vehicle.dart';
import '../models/assignment.dart';
import '../services/supabase_service.dart';
import '../widgets/route_map_widget.dart';
import 'package:latlong2/latlong.dart';

/// Service for handling real-time location tracking for live driver tracking
class LocationService {
  LocationService._internal();
  
  static final LocationService _instance = LocationService._internal();
  
  factory LocationService() => _instance;
  
  StreamSubscription<Position>? _positionSubscription;
  
  // Current tracking state
  bool _isTracking = false;
  String? _trackingId; // assignmentId or vehicleId being tracked
  String? _trackingType; // 'assignment' or 'vehicle'
  
  // Callbacks for UI updates
  Function(LatLng)? _onLocationUpdate;
  Function(String)? _onStatusUpdate;
  
  /// Initialize location service
  Future<void> initialize() async {
    bool serviceEnabled;
    LocationPermission permission;
    
    // Test if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Request location services
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint('Location services are disabled');
        return;
      }
    }
    
    // Check and request location permissions
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.deniedForever) {
        debugPrint('Location permissions are permanently denied');
        return;
      }
    }
    
    if (permission == LocationPermission.denied) {
      debugPrint('Location permissions are denied');
      return;
    }
  }
  
  /// Start live location tracking for an assignment
  Future<void> startAssignmentTracking(String assignmentId, 
      Function(LatLng) onLocationUpdate,
      Function(String)? onStatusUpdate) async {
    if (_isTracking) {
      await stopTracking();
    }
    
    _trackingId = assignmentId;
    _trackingType = 'assignment';
    _onLocationUpdate = onLocationUpdate;
    _onStatusUpdate = onStatusUpdate;
    
    await _startLocationUpdates();
  }
  
  /// Start live location tracking for a vehicle
  Future<void> startVehicleTracking(String vehicleId, 
      Function(LatLng) onLocationUpdate,
      Function(String)? onStatusUpdate) async {
    if (_isTracking) {
      await stopTracking();
    }
    
    _trackingId = vehicleId;
    _trackingType = 'vehicle';
    _onLocationUpdate = onLocationUpdate;
    _onStatusUpdate = onStatusUpdate;
    
    await _startLocationUpdates();
  }
  
  /// Start the location update stream
  Future<void> _startLocationUpdates() async {
    // Listen to location changes with high accuracy and 5m filter
    _positionSubscription = Geolocator.getPositionStream(
        locationSettings: LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 5, // Update every 5 meters
        )
    ).handleError((error) {
          debugPrint('Location error: $error');
          if (_onStatusUpdate != null) {
            _onStatusUpdate!('Location error: $error');
          }
        })
        .listen((Position position) {
      // Convert to LatLng for map widget
      LatLng currentPosition = LatLng(position.latitude, position.longitude);
      
      // Notify UI of location update
      _onLocationUpdate?.call(currentPosition);
      
      // Update location in database for the tracked entity
      _updateLocationInDatabase(currentPosition);
      
      // Update status if needed
      if (_onStatusUpdate != null) {
        _onStatusUpdate!('Tracking: ${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}');
      }
    });
    
    _isTracking = true;
    debugPrint('Started location tracking for $_trackingType: $_trackingId');
  }
  
  /// Update the tracked entity's location in the database
  Future<void> _updateLocationInDatabase(LatLng position) async {
    try {
      if (_trackingId == null) return;
      
      final String locationString = '${position.latitude},${position.longitude}';
      
      if (_trackingType == 'assignment') {
        // Update assignment location 
        debugPrint('Updating assignment $_trackingId location: $locationString');
        // For assignments, we might update a related shipment or add location tracking
        // This is a simplified version - in production you'd want to update the specific assignment location
      } else if (_trackingType == 'vehicle') {
        // Update vehicle location
        await SupabaseService.adminClient.from('vehicles').update({
          'current_location': locationString,
        }).eq('id', _trackingId!);
        
        debugPrint('Updated vehicle $_trackingId location: $locationString');
      }
    } catch (e) {
      debugPrint('Failed to update location in database: $e');
    }
  }
  
  /// Stop live location tracking
  Future<void> stopTracking() async {
    await _positionSubscription?.cancel();
    
    _isTracking = false;
    _trackingId = null;
    _trackingType = null;
    _onLocationUpdate = null;
    _onStatusUpdate = null;
    
    debugPrint('Stopped location tracking');
  }
  
  /// Get current location (one-time)
  Future<LatLng?> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;
    
    // Test if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      debugPrint('Location services are disabled');
      return null;
    }
    
    // Check permission
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.deniedForever) {
        debugPrint('Location permissions are permanently denied');
        return null;
      }
    }
    
    if (permission == LocationPermission.denied) {
      debugPrint('Location permissions are denied');
      return null;
    }
    
    try {
      Position position = await Geolocator.getCurrentPosition();
      return LatLng(position.latitude, position.longitude);
    } catch (e) {
      debugPrint('Error getting current location: $e');
      return null;
    }
  }
  
  /// Dispose of resources
  void dispose() {
    _positionSubscription?.cancel();
  }
}